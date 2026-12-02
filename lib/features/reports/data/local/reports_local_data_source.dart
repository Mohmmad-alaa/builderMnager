import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/entities/report_photo.dart';
import '../../domain/entities/report_worker.dart';
import '../../domain/entities/trade.dart';
import '../models/daily_report_model.dart';

/// التقارير في SQLite — مصدر الحقيقة للقراءة والكتابة.
///
/// كل تعديل يكتب هنا أولاً بحالة `pending`، ثم يرفعه [SyncService]
/// ويحوّله إلى `synced`. الحذف يتحول إلى `deleted` حتى يُنفَّذ على الخادم.
class ReportsLocalDataSource {
  ReportsLocalDataSource(this._database);

  final Future<AppDatabase> _database;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  static const String syncedState = 'synced';
  static const String pendingState = 'pending';
  static const String deletedState = 'deleted';

  // ---------------------------------------------------------------- قراءة

  Future<List<DailyReport>> fetchMonth({
    required String floorId,
    required MonthRange month,
  }) async {
    final db = (await _database).db;
    final rows = await db.query(
      'reports',
      where:
          'floor_id = ? AND report_date >= ? AND report_date <= ? '
          'AND sync_state != ?',
      whereArgs: [floorId, month.start.isoDate, month.end.isoDate, deletedState],
      orderBy: 'report_date DESC',
    );

    return _hydrate(db, rows);
  }

  Future<DailyReport?> fetchOne({
    required String floorId,
    required DateTime date,
  }) async {
    final db = (await _database).db;
    final rows = await db.query(
      'reports',
      where: 'floor_id = ? AND report_date = ? AND sync_state != ?',
      whereArgs: [floorId, date.dateOnly.isoDate, deletedState],
      limit: 1,
    );

    final reports = await _hydrate(db, rows);
    return reports.isEmpty ? null : reports.first;
  }

  /// عدد العناصر التي تنتظر المزامنة (تعديلات + عمليات حذف).
  Future<int> pendingCount() async {
    final db = (await _database).db;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM reports WHERE sync_state IN (?, ?)',
      [pendingState, deletedState],
    );
    return (rows.first['total']! as num).toInt();
  }

  /// يبثّ العدد الحالي ثم كل تغيير لاحق — لمؤشر «غير مزامن».
  Stream<int> watchPendingCount() async* {
    yield await pendingCount();
    await for (final _ in _changes.stream) {
      yield await pendingCount();
    }
  }

  // ---------------------------------------------------------------- كتابة

  /// يحفظ التقرير محلياً بحالة `pending` ويعيده كما سيظهر في الواجهة.
  Future<DailyReport> save(ReportInput input) async {
    final db = (await _database).db;
    final id = input.id ?? const Uuid().v4();
    final date = input.date.dateOnly;
    final now = DateTime.now();

    await db.transaction((txn) async {
      // قد يوجد صف لنفس اليوم بمعرّف مختلف (جاء من الخادم) — نستبدله.
      await txn.delete(
        'reports',
        where: 'floor_id = ? AND report_date = ? AND id != ?',
        whereArgs: [input.floorId, date.isoDate, id],
      );

      await txn.insert(
        'reports',
        {
          'id': id,
          'floor_id': input.floorId,
          'report_date': date.isoDate,
          'work_done': input.workDone,
          'progress_percent': input.progressPercent,
          'workers_count': input.workersTotal,
          'notes': input.notes,
          'updated_at': now.toIso8601String(),
          'sync_state': pendingState,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await txn.delete('report_workers', where: 'report_id = ?', whereArgs: [id]);
      for (final entry in input.workers.entries) {
        if (entry.value <= 0) continue;
        await txn.insert('report_workers', {
          'report_id': id,
          'trade': entry.key.dbValue,
          'count': entry.value,
        });
      }

      await txn.delete('report_photos', where: 'report_id = ?', whereArgs: [id]);
      for (var index = 0; index < input.photoPaths.length; index++) {
        await txn.insert('report_photos', {
          'report_id': id,
          'url': input.photoPaths[index],
          'position': index,
        });
      }
    });

    _notify();

    return DailyReport(
      id: id,
      floorId: input.floorId,
      reportDate: date,
      workDone: input.workDone,
      progressPercent: input.progressPercent,
      workersCount: input.workersTotal,
      notes: input.notes,
      workers: [
        for (final entry in input.workers.entries)
          if (entry.value > 0) ReportWorker(trade: entry.key, count: entry.value),
      ],
      photos: [
        for (final path in input.photoPaths) ReportPhoto(path: path),
      ],
      updatedAt: now,
    );
  }

  /// يعلّم التقرير كمحذوف؛ يُنفَّذ الحذف على الخادم في المزامنة القادمة.
  Future<void> markDeleted(String reportId) async {
    final db = (await _database).db;
    await db.update(
      'reports',
      {'sync_state': deletedState},
      where: 'id = ?',
      whereArgs: [reportId],
    );
    _notify();
  }

  Future<void> markSynced(String reportId) async {
    final db = (await _database).db;
    await db.update(
      'reports',
      {'sync_state': syncedState},
      where: 'id = ?',
      whereArgs: [reportId],
    );
    _notify();
  }

  Future<void> hardDelete(String reportId) async {
    final db = (await _database).db;
    await db.transaction((txn) async {
      await txn.delete('report_workers', where: 'report_id = ?', whereArgs: [reportId]);
      await txn.delete('report_photos', where: 'report_id = ?', whereArgs: [reportId]);
      await txn.delete('reports', where: 'id = ?', whereArgs: [reportId]);
    });
    _notify();
  }

  // ------------------------------------------------------------- للمزامنة

  Future<List<ReportInput>> fetchPendingInputs() async {
    final db = (await _database).db;
    final rows = await db.query(
      'reports',
      where: 'sync_state = ?',
      whereArgs: [pendingState],
      orderBy: 'report_date ASC',
    );

    final reports = await _hydrate(db, rows);

    return [
      for (final report in reports)
        ReportInput(
          id: report.id,
          floorId: report.floorId,
          date: report.reportDate,
          workDone: report.workDone,
          progressPercent: report.progressPercent,
          workers: report.workersByTrade,
          notes: report.notes,
          photoPaths: [for (final photo in report.photos) photo.path],
        ),
    ];
  }

  Future<List<String>> fetchDeletedIds() async {
    final db = (await _database).db;
    final rows = await db.query(
      'reports',
      columns: ['id'],
      where: 'sync_state = ?',
      whereArgs: [deletedState],
    );
    return [for (final row in rows) row['id']! as String];
  }

  /// يستبدل النسخة المزامنة بالكامل بما جاء من الخادم،
  /// ويترك الصفوف المحلية المعلّقة كما هي (هي الأحدث).
  Future<void> replaceAllSynced(List<DailyReportModel> reports) async {
    final db = (await _database).db;

    await db.transaction((txn) async {
      final blockingRows = await txn.query(
        'reports',
        columns: ['floor_id', 'report_date'],
        where: 'sync_state != ?',
        whereArgs: [syncedState],
      );
      final blockedKeys = {
        for (final row in blockingRows)
          '${row['floor_id']}|${row['report_date']}',
      };

      await txn.rawDelete(
        "DELETE FROM report_workers WHERE report_id IN (SELECT id FROM reports WHERE sync_state = 'synced')",
      );
      await txn.rawDelete(
        "DELETE FROM report_photos WHERE report_id IN (SELECT id FROM reports WHERE sync_state = 'synced')",
      );
      await txn.delete('reports', where: 'sync_state = ?', whereArgs: [syncedState]);

      for (final report in reports) {
        final key = '${report.floorId}|${report.reportDate.isoDate}';
        if (blockedKeys.contains(key)) continue;

        await txn.insert(
          'reports',
          {
            'id': report.id,
            'floor_id': report.floorId,
            'report_date': report.reportDate.isoDate,
            'work_done': report.workDone,
            'progress_percent': report.progressPercent,
            'workers_count': report.workersCount,
            'notes': report.notes,
            'updated_at': report.updatedAt?.toIso8601String(),
            'sync_state': syncedState,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (final worker in report.workers) {
          if (worker.count <= 0) continue;
          await txn.insert('report_workers', {
            'report_id': report.id,
            'trade': worker.trade.dbValue,
            'count': worker.count,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }

        for (var index = 0; index < report.photos.length; index++) {
          await txn.insert('report_photos', {
            'report_id': report.id,
            'url': report.photos[index].path,
            'position': index,
          });
        }
      }
    });

    _notify();
  }

  Future<void> dispose() => _changes.close();

  // ------------------------------------------------------------- مساعدات

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<List<DailyReport>> _hydrate(
    DatabaseExecutor db,
    List<Map<String, Object?>> rows,
  ) async {
    if (rows.isEmpty) return const [];

    final ids = [for (final row in rows) row['id']! as String];
    final placeholders = List.filled(ids.length, '?').join(',');

    final workerRows = await db.rawQuery(
      'SELECT * FROM report_workers WHERE report_id IN ($placeholders)',
      ids,
    );
    final photoRows = await db.rawQuery(
      'SELECT * FROM report_photos WHERE report_id IN ($placeholders) '
      'ORDER BY position ASC',
      ids,
    );

    final workersByReport = <String, List<ReportWorker>>{};
    for (final row in workerRows) {
      final reportId = row['report_id']! as String;
      workersByReport.putIfAbsent(reportId, () => []).add(
        ReportWorker(
          trade: Trade.fromDb(row['trade']! as String),
          count: (row['count']! as num).toInt(),
        ),
      );
    }

    final photosByReport = <String, List<ReportPhoto>>{};
    for (final row in photoRows) {
      final reportId = row['report_id']! as String;
      photosByReport.putIfAbsent(reportId, () => []).add(
        ReportPhoto(path: row['url']! as String),
      );
    }

    return [
      for (final row in rows)
        DailyReport(
          id: row['id']! as String,
          floorId: row['floor_id']! as String,
          reportDate: DateTime.parse(row['report_date']! as String),
          workDone: (row['work_done'] as String?) ?? '',
          progressPercent: (row['progress_percent']! as num).toInt(),
          workersCount: (row['workers_count']! as num).toInt(),
          notes: row['notes'] as String?,
          updatedAt: row['updated_at'] == null
              ? null
              : DateTime.parse(row['updated_at']! as String),
          workers: workersByReport[row['id']] ?? const [],
          photos: photosByReport[row['id']] ?? const [],
        ),
    ];
  }
}

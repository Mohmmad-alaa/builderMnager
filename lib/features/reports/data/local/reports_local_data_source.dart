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

/// التقارير في SQLite — القراءة والكتابة مباشرة، بلا خادم ولا مزامنة.
class ReportsLocalDataSource {
  ReportsLocalDataSource(this._database);

  final Future<AppDatabase> _database;

  Future<List<DailyReport>> fetchMonth({
    required String floorId,
    required MonthRange month,
  }) async {
    final db = (await _database).db;
    final rows = await db.query(
      'reports',
      where: 'floor_id = ? AND report_date >= ? AND report_date <= ?',
      whereArgs: [floorId, month.start.isoDate, month.end.isoDate],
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
      where: 'floor_id = ? AND report_date = ?',
      whereArgs: [floorId, date.dateOnly.isoDate],
      limit: 1,
    );

    final reports = await _hydrate(db, rows);
    return reports.isEmpty ? null : reports.first;
  }

  /// يحفظ التقرير (إضافة أو تعديل) ويعيده كما سيظهر في الواجهة.
  Future<DailyReport> save(ReportInput input) async {
    final db = (await _database).db;
    final id = input.id ?? const Uuid().v4();
    final date = input.date.dateOnly;
    final now = DateTime.now();

    await db.transaction((txn) async {
      // قد يوجد صف لنفس اليوم بمعرّف مختلف — نستبدله احتراماً لقيد التفرّد.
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
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await txn.delete(
        'report_workers',
        where: 'report_id = ?',
        whereArgs: [id],
      );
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
          if (entry.value > 0)
            ReportWorker(trade: entry.key, count: entry.value),
      ],
      photos: [for (final path in input.photoPaths) ReportPhoto(path: path)],
      updatedAt: now,
    );
  }

  Future<void> delete(String reportId) async {
    final db = (await _database).db;
    await db.transaction((txn) async {
      await txn.delete(
        'report_workers',
        where: 'report_id = ?',
        whereArgs: [reportId],
      );
      await txn.delete(
        'report_photos',
        where: 'report_id = ?',
        whereArgs: [reportId],
      );
      await txn.delete('reports', where: 'id = ?', whereArgs: [reportId]);
    });
  }

  // ------------------------------------------------------------- مساعدات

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

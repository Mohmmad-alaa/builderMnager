import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/floor.dart';
import '../../domain/entities/floor_monthly_summary.dart';
import '../models/floor_model.dart';

/// نسخة محلية من الطوابق + حساب الملخص الشهري من التقارير المحلية.
///
/// الحساب هنا مطابق تماماً لحساب الـ View `floor_monthly_summary`
/// في قاعدة البيانات (عدد أيام، مجموع عمال، متوسط إنجاز مُقرَّب).
class FloorsLocalDataSource {
  FloorsLocalDataSource(this._database);

  final Future<AppDatabase> _database;

  Future<void> replaceAll(List<FloorModel> floors) async {
    final db = (await _database).db;

    await db.transaction((txn) async {
      await txn.delete('floors');
      final batch = txn.batch();
      for (final floor in floors) {
        batch.insert(
          'floors',
          _toRow(floor),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Floor>> fetchByBuilding(String buildingId) async {
    final db = (await _database).db;
    final rows = await db.query(
      'floors',
      where: 'building_id = ?',
      whereArgs: [buildingId],
      orderBy: 'number ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  }) async {
    final db = (await _database).db;

    final rows = await db.rawQuery(
      '''
      SELECT r.floor_id            AS floor_id,
             f.number              AS floor_number,
             COUNT(*)              AS work_days,
             COALESCE(SUM(r.workers_count), 0) AS total_workers,
             AVG(r.progress_percent)           AS avg_progress
      FROM reports r
      JOIN floors f ON f.id = r.floor_id
      WHERE f.building_id = ?
        AND r.report_date >= ?
        AND r.report_date <= ?
        AND r.sync_state != 'deleted'
      GROUP BY r.floor_id, f.number
      ''',
      [buildingId, month.start.isoDate, month.end.isoDate],
    );

    return {
      for (final row in rows)
        row['floor_id']! as String: FloorMonthlySummary(
          floorId: row['floor_id']! as String,
          floorNumber: (row['floor_number']! as num).toInt(),
          workDays: (row['work_days']! as num).toInt(),
          totalWorkers: (row['total_workers']! as num).toInt(),
          // التقريب في Dart ليطابق `round(avg(...))` في الـ View.
          avgProgress: (row['avg_progress']! as num).toDouble().round(),
        ),
    };
  }

  Map<String, Object?> _toRow(FloorModel floor) => {
    'id': floor.id,
    'building_id': floor.buildingId,
    'number': floor.number,
  };

  FloorModel _fromRow(Map<String, Object?> row) => FloorModel(
    id: row['id']! as String,
    buildingId: row['building_id']! as String,
    number: (row['number']! as num).toInt(),
  );
}

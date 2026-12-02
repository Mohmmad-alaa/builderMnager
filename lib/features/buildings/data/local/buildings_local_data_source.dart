import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/building.dart';
import '../models/building_model.dart';

/// نسخة محلية من العمارات، تُملأ عند كل مزامنة وتُقرأ عند انقطاع الشبكة.
class BuildingsLocalDataSource {
  BuildingsLocalDataSource(this._database);

  final Future<AppDatabase> _database;

  Future<void> replaceAll(List<BuildingModel> buildings) async {
    final db = (await _database).db;

    await db.transaction((txn) async {
      await txn.delete('buildings');
      final batch = txn.batch();
      for (final building in buildings) {
        batch.insert(
          'buildings',
          _toRow(building),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> upsert(BuildingModel building) async {
    final db = (await _database).db;
    await db.insert(
      'buildings',
      _toRow(building),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Building>> fetchAll() async {
    final db = (await _database).db;
    final rows = await db.query('buildings', orderBy: 'created_at DESC');
    return rows.map(_fromRow).toList();
  }

  Map<String, Object?> _toRow(BuildingModel building) => {
    'id': building.id,
    'name': building.name,
    'floors_count': building.floorsCount,
    'created_at': building.createdAt.toIso8601String(),
  };

  BuildingModel _fromRow(Map<String, Object?> row) => BuildingModel(
    id: row['id']! as String,
    name: row['name']! as String,
    floorsCount: (row['floors_count']! as num).toInt(),
    createdAt: DateTime.parse(row['created_at']! as String),
  );
}

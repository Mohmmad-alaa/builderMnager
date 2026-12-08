import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/building.dart';
import '../models/building_model.dart';

/// العمارات في SQLite.
///
/// إنشاء العمارة يُنشئ طوابقها في نفس المعاملة (بديل الـ Trigger
/// الذي كان على الخادم): من 0 (الأرضي) إلى floors_count - 1.
class BuildingsLocalDataSource {
  BuildingsLocalDataSource(this._database);

  final Future<AppDatabase> _database;

  Future<List<Building>> fetchAll() async {
    final db = (await _database).db;
    final rows = await db.query('buildings', orderBy: 'created_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<BuildingModel> create({
    required String name,
    required int floorsCount,
  }) async {
    final db = (await _database).db;
    const uuid = Uuid();

    final building = BuildingModel(
      id: uuid.v4(),
      name: name.trim(),
      floorsCount: floorsCount,
      createdAt: DateTime.now(),
    );

    await db.transaction((txn) async {
      await txn.insert('buildings', _toRow(building));

      final batch = txn.batch();
      for (var number = 0; number < floorsCount; number++) {
        batch.insert('floors', {
          'id': uuid.v4(),
          'building_id': building.id,
          'number': number,
        });
      }
      await batch.commit(noResult: true);
    });

    return building;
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

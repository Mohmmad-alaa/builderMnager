import '../entities/building.dart';

abstract interface class BuildingsRepository {
  Future<List<Building>> fetchBuildings();

  /// يُنشئ العمارة، وقاعدة البيانات تُنشئ طوابقها تلقائياً (Trigger).
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
  });
}

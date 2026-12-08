import '../entities/building.dart';

abstract interface class BuildingsRepository {
  Future<List<Building>> fetchBuildings();

  /// يُنشئ العمارة ومستوياتها في معاملة واحدة:
  /// أقبية بأرقام سالبة، ثم الأرضي (0)، ثم الطوابق فوق الأرض.
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
    int basementsCount,
  });
}

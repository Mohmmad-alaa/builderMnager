import '../../../../core/error/guard.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';
import '../local/buildings_local_data_source.dart';

class BuildingsRepositoryImpl implements BuildingsRepository {
  BuildingsRepositoryImpl(this._local);

  final BuildingsLocalDataSource _local;

  @override
  Future<List<Building>> fetchBuildings() => guardAsync(_local.fetchAll);

  @override
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
    int basementsCount = 0,
  }) => guardAsync(
    () => _local.create(
      name: name,
      floorsCount: floorsCount,
      basementsCount: basementsCount,
    ),
  );
}

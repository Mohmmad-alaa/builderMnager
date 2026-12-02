import '../../../../core/error/app_failure.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';
import '../datasources/buildings_remote_data_source.dart';
import '../local/buildings_local_data_source.dart';

/// قراءة: من الخادم أولاً مع تحديث النسخة المحلية،
/// وعند انقطاع الشبكة نقرأ من النسخة المحلية.
///
/// إضافة عمارة تتطلب اتصالاً، لأن إنشاء الطوابق يتم بـ Trigger على الخادم.
class BuildingsRepositoryImpl implements BuildingsRepository {
  BuildingsRepositoryImpl(this._remote, this._local);

  final BuildingsRemoteDataSource _remote;
  final BuildingsLocalDataSource _local;

  @override
  Future<List<Building>> fetchBuildings() => guardAsync(() async {
    try {
      final buildings = await _remote.fetchAll();
      await _local.replaceAll(buildings);
      return buildings;
    } on AppFailure catch (error) {
      if (error.kind != FailureKind.network) rethrow;

      final cached = await _local.fetchAll();
      if (cached.isEmpty) rethrow;
      return cached;
    }
  });

  @override
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
  }) => guardAsync(() async {
    final building = await _remote.create(
      name: name,
      floorsCount: floorsCount,
    );
    await _local.upsert(building);
    return building;
  });
}

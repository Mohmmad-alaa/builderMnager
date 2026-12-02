import '../../../../core/error/app_failure.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/floor.dart';
import '../../domain/entities/floor_monthly_summary.dart';
import '../../domain/repositories/floors_repository.dart';
import '../datasources/floors_remote_data_source.dart';
import '../local/floors_local_data_source.dart';

/// الطوابق: من الخادم أولاً مع سقوط للنسخة المحلية عند انقطاع الشبكة.
/// الملخص الشهري يُحسب دائماً من التقارير المحلية، فيعمل بلا إنترنت
/// ويعطي نفس أرقام الـ View على الخادم.
class FloorsRepositoryImpl implements FloorsRepository {
  FloorsRepositoryImpl(this._remote, this._local);

  final FloorsRemoteDataSource _remote;
  final FloorsLocalDataSource _local;

  @override
  Future<List<Floor>> fetchFloors(String buildingId) => guardAsync(() async {
    try {
      return await _remote.fetchFloors(buildingId);
    } on AppFailure catch (error) {
      if (error.kind != FailureKind.network) rethrow;

      final cached = await _local.fetchByBuilding(buildingId);
      if (cached.isEmpty) rethrow;
      return cached;
    }
  });

  @override
  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  }) => guardAsync(
    () => _local.fetchMonthlySummaries(buildingId: buildingId, month: month),
  );
}

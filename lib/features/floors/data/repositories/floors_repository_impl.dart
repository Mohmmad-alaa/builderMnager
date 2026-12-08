import '../../../../core/error/guard.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/floor.dart';
import '../../domain/entities/floor_monthly_summary.dart';
import '../../domain/repositories/floors_repository.dart';
import '../local/floors_local_data_source.dart';

/// الطوابق والملخص الشهري — كلها من قاعدة البيانات المحلية.
class FloorsRepositoryImpl implements FloorsRepository {
  FloorsRepositoryImpl(this._local);

  final FloorsLocalDataSource _local;

  @override
  Future<List<Floor>> fetchFloors(String buildingId) =>
      guardAsync(() => _local.fetchByBuilding(buildingId));

  @override
  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  }) => guardAsync(
    () => _local.fetchMonthlySummaries(buildingId: buildingId, month: month),
  );
}

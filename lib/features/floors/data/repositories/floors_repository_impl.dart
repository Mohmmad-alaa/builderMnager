import '../../../../core/error/guard.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/floor.dart';
import '../../domain/entities/floor_monthly_summary.dart';
import '../../domain/repositories/floors_repository.dart';
import '../datasources/floors_remote_data_source.dart';

class FloorsRepositoryImpl implements FloorsRepository {
  FloorsRepositoryImpl(this._remote);

  final FloorsRemoteDataSource _remote;

  @override
  Future<List<Floor>> fetchFloors(String buildingId) =>
      guardAsync(() => _remote.fetchFloors(buildingId));

  @override
  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  }) => guardAsync(() async {
    final rows = await _remote.fetchMonthlySummary(
      buildingId: buildingId,
      month: month,
    );
    return {for (final row in rows) row.floorId: row};
  });
}

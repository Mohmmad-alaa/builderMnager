import '../../../../core/error/guard.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/repositories/reports_repository.dart';
import '../local/reports_local_data_source.dart';

/// التقارير: قراءة وكتابة مباشرة في SQLite.
class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._local);

  final ReportsLocalDataSource _local;

  @override
  Future<List<DailyReport>> fetchMonthReports({
    required String floorId,
    required MonthRange month,
  }) => guardAsync(() => _local.fetchMonth(floorId: floorId, month: month));

  @override
  Future<DailyReport?> fetchReport({
    required String floorId,
    required DateTime date,
  }) => guardAsync(() => _local.fetchOne(floorId: floorId, date: date));

  @override
  Future<DailyReport> saveReport(ReportInput input) =>
      guardAsync(() => _local.save(input));

  @override
  Future<void> deleteReport(String reportId) =>
      guardAsync(() => _local.delete(reportId));
}

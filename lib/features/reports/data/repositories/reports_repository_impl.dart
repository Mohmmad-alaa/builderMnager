import '../../../../core/error/guard.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/repositories/reports_repository.dart';
import '../local/reports_local_data_source.dart';

/// التقارير: كل قراءة وكتابة تمرّ من SQLite، والمزامنة تجري في الخلفية.
///
/// لا ننتظر الشبكة عند الحفظ: التقرير يُكتب محلياً فوراً بحالة `pending`
/// ويظهر للمستخدم، ثم يُرفع عند أول فرصة.
class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._local, this._scheduler);

  final ReportsLocalDataSource _local;
  final SyncScheduler _scheduler;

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
  Future<DailyReport> saveReport(ReportInput input) => guardAsync(() async {
    final saved = await _local.save(input);
    _scheduler.schedule();
    return saved;
  });

  @override
  Future<void> deleteReport(String reportId) => guardAsync(() async {
    await _local.markDeleted(reportId);
    _scheduler.schedule();
  });

  @override
  Stream<int> watchPendingSyncCount() => _local.watchPendingCount();
}

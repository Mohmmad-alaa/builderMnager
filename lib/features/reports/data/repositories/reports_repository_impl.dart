import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';

/// تنفيذ بعيد فقط. المرحلة الخامسة تُضيف طبقة محلية أمام هذا المصدر
/// (قراءة من الجهاز، ثم مزامنة في الخلفية) دون تغيير هذا العقد.
class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._remote);

  final ReportsRemoteDataSource _remote;

  @override
  Future<List<DailyReport>> fetchMonthReports({
    required String floorId,
    required MonthRange month,
  }) => guardAsync(() => _remote.fetchMonth(floorId: floorId, month: month));

  @override
  Future<DailyReport?> fetchReport({
    required String floorId,
    required DateTime date,
  }) => guardAsync(() => _remote.fetchOne(floorId: floorId, date: date));

  @override
  Future<DailyReport> saveReport(ReportInput input) => guardAsync(() async {
    // ثلاث خطوات متتابعة: التقرير، ثم العمال، ثم الصور.
    // لا توجد معاملة (transaction) عبر PostgREST؛ فشل خطوة لاحقة
    // يترك التقرير محفوظاً بعمال/صور ناقصة، ويُصلح بإعادة الحفظ.
    final reportId = await _remote.upsertReport(input);
    await _remote.replaceWorkers(reportId, input.workers);
    await _remote.replacePhotos(reportId, input.photoPaths);

    final saved = await _remote.fetchOne(
      floorId: input.floorId,
      date: input.date,
    );
    if (saved == null) {
      throw const AppFailure(AppStrings.notFound, kind: FailureKind.notFound);
    }
    return saved;
  });

  @override
  Future<void> deleteReport(String reportId) =>
      guardAsync(() => _remote.deleteReport(reportId));

  /// لا يوجد تخزين محلي بعد، فلا شيء غير مزامن.
  /// المرحلة الخامسة تستبدلها بعدّاد من قاعدة البيانات المحلية.
  @override
  Stream<int> watchPendingSyncCount() => Stream<int>.value(0);
}

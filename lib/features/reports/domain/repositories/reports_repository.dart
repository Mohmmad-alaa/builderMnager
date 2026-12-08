import '../../../../core/utils/month_range.dart';
import '../entities/daily_report.dart';
import '../entities/report_input.dart';

abstract interface class ReportsRepository {
  /// تقارير الشهر لطابق واحد، الأحدث أولاً.
  Future<List<DailyReport>> fetchMonthReports({
    required String floorId,
    required MonthRange month,
  });

  /// تقرير يوم محدد، أو null إن لم يوجد.
  Future<DailyReport?> fetchReport({
    required String floorId,
    required DateTime date,
  });

  /// إضافة أو تعديل تقرير. يعيد الحالة النهائية كما حُفظت.
  Future<DailyReport> saveReport(ReportInput input);

  Future<void> deleteReport(String reportId);
}

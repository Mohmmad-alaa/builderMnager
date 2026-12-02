import 'report_photo.dart';
import 'report_worker.dart';
import 'trade.dart';

/// تقرير يومي لطابق واحد في يوم واحد.
class DailyReport {
  const DailyReport({
    required this.id,
    required this.floorId,
    required this.reportDate,
    required this.workDone,
    required this.progressPercent,
    required this.workersCount,
    this.notes,
    this.workers = const [],
    this.photos = const [],
    this.updatedAt,
  });

  final String id;
  final String floorId;

  /// اليوم (بدون وقت).
  final DateTime reportDate;

  final String workDone;

  /// 0–100.
  final int progressPercent;

  /// إجمالي العمال — يحسبه الـ Trigger من [workers].
  final int workersCount;

  final String? notes;
  final List<ReportWorker> workers;
  final List<ReportPhoto> photos;

  /// آخر تعديل — تُستخدم في المزامنة.
  final DateTime? updatedAt;

  /// تحويل قائمة العمال إلى خريطة جاهزة لملء الحقول في شاشة التقرير.
  Map<Trade, int> get workersByTrade => {
    for (final worker in workers) worker.trade: worker.count,
  };
}

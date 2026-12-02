import 'trade.dart';

/// البيانات التي تُحفظ من شاشة التقرير اليومي (إضافة أو تعديل).
class ReportInput {
  const ReportInput({
    this.id,
    required this.floorId,
    required this.date,
    required this.workDone,
    required this.progressPercent,
    this.workers = const {},
    this.notes,
    this.photoPaths = const [],
  });

  /// null = تقرير جديد.
  final String? id;

  final String floorId;
  final DateTime date;
  final String workDone;
  final int progressPercent;

  /// عدد العمال لكل مهنة؛ المهن التي عددها 0 لا تُحفظ.
  final Map<Trade, int> workers;

  final String? notes;
  final List<String> photoPaths;

  bool get isNew => id == null;

  /// إجمالي العمال — القيمة المتوقعة لحقل `workers_count`.
  int get workersTotal =>
      workers.values.fold(0, (total, count) => total + count);
}

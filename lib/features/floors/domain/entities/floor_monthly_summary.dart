/// ملخص شهر واحد لطابق واحد — مطابق للـ View `floor_monthly_summary`.
class FloorMonthlySummary {
  const FloorMonthlySummary({
    required this.floorId,
    required this.floorNumber,
    required this.workDays,
    required this.totalWorkers,
    required this.avgProgress,
  });

  /// ملخص صفري للطابق الذي لا تقارير له في الشهر.
  const FloorMonthlySummary.empty(this.floorId, this.floorNumber)
    : workDays = 0,
      totalWorkers = 0,
      avgProgress = 0;

  final String floorId;
  final int floorNumber;

  /// عدد الأيام التي لها تقرير.
  final int workDays;

  /// مجموع العمال في الشهر.
  final int totalWorkers;

  /// متوسط نسبة الإنجاز (0–100).
  final int avgProgress;

  bool get hasWork => workDays > 0;
}

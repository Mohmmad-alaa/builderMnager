import '../../domain/entities/floor_monthly_summary.dart';

class FloorMonthlySummaryModel extends FloorMonthlySummary {
  const FloorMonthlySummaryModel({
    required super.floorId,
    required super.floorNumber,
    required super.workDays,
    required super.totalWorkers,
    required super.avgProgress,
  });

  factory FloorMonthlySummaryModel.fromJson(Map<String, dynamic> json) =>
      FloorMonthlySummaryModel(
        floorId: json['floor_id'] as String,
        floorNumber: (json['floor_number'] as num).toInt(),
        workDays: (json['work_days'] as num).toInt(),
        totalWorkers: (json['total_workers'] as num).toInt(),
        avgProgress: (json['avg_progress'] as num).toInt(),
      );
}

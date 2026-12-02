import '../../../../core/utils/date_x.dart';
import '../../domain/entities/daily_report.dart';
import 'report_photo_model.dart';
import 'report_worker_model.dart';

class DailyReportModel extends DailyReport {
  const DailyReportModel({
    required super.id,
    required super.floorId,
    required super.reportDate,
    required super.workDone,
    required super.progressPercent,
    required super.workersCount,
    super.notes,
    super.workers,
    super.photos,
    super.updatedAt,
  });

  factory DailyReportModel.fromJson(Map<String, dynamic> json) {
    final workers =
        (json['report_workers'] as List<dynamic>? ?? const [])
            .map(
              (row) =>
                  ReportWorkerModel.fromJson(row as Map<String, dynamic>),
            )
            .toList()
          // ترتيب ثابت حسب ترتيب المهن، حتى لا تتغيّر الواجهة عشوائياً.
          ..sort((a, b) => a.trade.index.compareTo(b.trade.index));

    final photos = (json['report_photos'] as List<dynamic>? ?? const [])
        .map((row) => ReportPhotoModel.fromJson(row as Map<String, dynamic>))
        .toList();

    return DailyReportModel(
      id: json['id'] as String,
      floorId: json['floor_id'] as String,
      reportDate: DateTime.parse(json['report_date'] as String).dateOnly,
      workDone: (json['work_done'] as String?) ?? '',
      progressPercent: (json['progress_percent'] as num).toInt(),
      workersCount: (json['workers_count'] as num).toInt(),
      notes: json['notes'] as String?,
      workers: workers,
      photos: photos,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }
}

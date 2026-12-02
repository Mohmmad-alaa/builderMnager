import '../../domain/entities/report_worker.dart';
import '../../domain/entities/trade.dart';

class ReportWorkerModel extends ReportWorker {
  const ReportWorkerModel({required super.trade, required super.count});

  factory ReportWorkerModel.fromJson(Map<String, dynamic> json) =>
      ReportWorkerModel(
        trade: Trade.fromDb(json['trade'] as String),
        count: (json['count'] as num).toInt(),
      );

  Map<String, dynamic> toJson(String reportId) => {
    'report_id': reportId,
    'trade': trade.dbValue,
    'count': count,
  };
}

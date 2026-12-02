import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/month_range.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/entities/trade.dart';
import '../models/daily_report_model.dart';

/// قراءة/كتابة التقارير اليومية وعمالها وصورها في Supabase.
class ReportsRemoteDataSource {
  ReportsRemoteDataSource(this._client);

  final SupabaseClient _client;

  static const String _reports = 'daily_reports';
  static const String _workers = 'report_workers';
  static const String _photos = 'report_photos';

  /// جلب التقرير مع عماله وصوره في طلب واحد (embedded resources).
  static const String _select =
      'id, floor_id, report_date, work_done, progress_percent, workers_count, '
      'notes, updated_at, report_workers(trade, count), report_photos(id, url)';

  Future<List<DailyReportModel>> fetchMonth({
    required String floorId,
    required MonthRange month,
  }) async {
    final rows = await _client
        .from(_reports)
        .select(_select)
        .eq('floor_id', floorId)
        .gte('report_date', month.start.isoDate)
        .lte('report_date', month.end.isoDate)
        .order('report_date', ascending: false);

    return rows.map(DailyReportModel.fromJson).toList();
  }

  Future<DailyReportModel?> fetchOne({
    required String floorId,
    required DateTime date,
  }) async {
    final row = await _client
        .from(_reports)
        .select(_select)
        .eq('floor_id', floorId)
        .eq('report_date', date.isoDate)
        .maybeSingle();

    return row == null ? null : DailyReportModel.fromJson(row);
  }

  /// كل تقارير المستخدم مع عمالها وصورها — للمزامنة.
  Future<List<DailyReportModel>> fetchAll() async {
    final rows = await _client
        .from(_reports)
        .select(_select)
        .order('report_date', ascending: false);

    return rows.map(DailyReportModel.fromJson).toList();
  }

  /// إضافة أو تعديل اعتماداً على قيد التفرّد (floor_id, report_date).
  ///
  /// نُرسل المعرّف المولّد محلياً حتى يبقى نفس المعرّف في الجهاز والخادم،
  /// فلا نحتاج إلى إعادة ربط العمال والصور بعد الرفع.
  Future<String> upsertReport(ReportInput input) async {
    final row = await _client
        .from(_reports)
        .upsert({
          if (input.id != null) 'id': input.id,
          'floor_id': input.floorId,
          'report_date': input.date.isoDate,
          'work_done': input.workDone,
          'progress_percent': input.progressPercent,
          'notes': input.notes,
        }, onConflict: 'floor_id,report_date')
        .select('id')
        .single();

    return row['id'] as String;
  }

  /// يستبدل عمال التقرير بالكامل، ويترك الـ Trigger يحدّث workers_count.
  Future<void> replaceWorkers(String reportId, Map<Trade, int> workers) async {
    await _client.from(_workers).delete().eq('report_id', reportId);

    final rows = [
      for (final entry in workers.entries)
        if (entry.value > 0)
          {
            'report_id': reportId,
            'trade': entry.key.dbValue,
            'count': entry.value,
          },
    ];

    if (rows.isEmpty) return;
    await _client.from(_workers).insert(rows);
  }

  Future<void> replacePhotos(String reportId, List<String> paths) async {
    await _client.from(_photos).delete().eq('report_id', reportId);

    final rows = [
      for (final path in paths)
        if (path.trim().isNotEmpty) {'report_id': reportId, 'url': path},
    ];

    if (rows.isEmpty) return;
    await _client.from(_photos).insert(rows);
  }

  Future<void> deleteReport(String reportId) async {
    await _client.from(_reports).delete().eq('id', reportId);
  }
}

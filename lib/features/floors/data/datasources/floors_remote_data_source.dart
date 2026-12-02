import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/month_range.dart';
import '../models/floor_model.dart';
import '../models/floor_monthly_summary_model.dart';

class FloorsRemoteDataSource {
  FloorsRemoteDataSource(this._client);

  final SupabaseClient _client;

  static const String _floorsTable = 'floors';
  static const String _summaryView = 'floor_monthly_summary';

  Future<List<FloorModel>> fetchFloors(String buildingId) async {
    final rows = await _client
        .from(_floorsTable)
        .select()
        .eq('building_id', buildingId)
        .order('number', ascending: true);

    return rows.map(FloorModel.fromJson).toList();
  }

  /// كل طوابق المستخدم في طلب واحد — للمزامنة.
  /// سياسة RLS تحدّ النتائج تلقائياً بعمارات المستخدم.
  Future<List<FloorModel>> fetchAll() async {
    final rows = await _client
        .from(_floorsTable)
        .select()
        .order('number', ascending: true);

    return rows.map(FloorModel.fromJson).toList();
  }

  Future<List<FloorMonthlySummaryModel>> fetchMonthlySummary({
    required String buildingId,
    required MonthRange month,
  }) async {
    final rows = await _client
        .from(_summaryView)
        .select()
        .eq('building_id', buildingId)
        .eq('month_start', month.start.isoDate);

    return rows.map(FloorMonthlySummaryModel.fromJson).toList();
  }
}

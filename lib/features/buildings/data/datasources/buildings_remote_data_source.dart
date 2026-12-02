import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/building_model.dart';

/// قراءة/كتابة العمارات في Supabase.
class BuildingsRemoteDataSource {
  BuildingsRemoteDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'buildings';

  Future<List<BuildingModel>> fetchAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);

    return rows.map(BuildingModel.fromJson).toList();
  }

  Future<BuildingModel> create({
    required String name,
    required int floorsCount,
  }) async {
    final row = await _client
        .from(_table)
        .insert({'name': name.trim(), 'floors_count': floorsCount})
        .select()
        .single();

    return BuildingModel.fromJson(row);
  }
}

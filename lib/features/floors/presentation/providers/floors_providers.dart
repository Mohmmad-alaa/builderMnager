import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/retry_policy.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../../core/utils/month_range.dart';
import '../../data/datasources/floors_remote_data_source.dart';
import '../../data/repositories/floors_repository_impl.dart';
import '../../domain/entities/floor.dart';
import '../../domain/entities/floor_monthly_summary.dart';
import '../../domain/repositories/floors_repository.dart';

final floorsRemoteDataSourceProvider = Provider<FloorsRemoteDataSource>(
  (ref) => FloorsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final floorsRepositoryProvider = Provider<FloorsRepository>(
  (ref) => FloorsRepositoryImpl(ref.watch(floorsRemoteDataSourceProvider)),
);

/// طوابق عمارة واحدة.
final buildingFloorsProvider = FutureProvider.family<List<Floor>, String>(
  (ref, buildingId) =>
      ref.watch(floorsRepositoryProvider).fetchFloors(buildingId),
  isAutoDispose: true,
  retry: noAutoRetry,
);

/// ملخصات الشهر لكل طوابق العمارة، مفهرسة بـ floorId.
final floorSummariesProvider =
    FutureProvider.family<
      Map<String, FloorMonthlySummary>,
      ({String buildingId, MonthRange month})
    >(
      (ref, args) => ref
          .watch(floorsRepositoryProvider)
          .fetchMonthlySummaries(
            buildingId: args.buildingId,
            month: args.month,
          ),
      isAutoDispose: true,
      retry: noAutoRetry,
    );

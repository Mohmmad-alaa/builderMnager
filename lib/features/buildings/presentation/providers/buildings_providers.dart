import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/retry_policy.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/buildings_remote_data_source.dart';
import '../../data/repositories/buildings_repository_impl.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';

final buildingsRemoteDataSourceProvider = Provider<BuildingsRemoteDataSource>(
  (ref) => BuildingsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final buildingsRepositoryProvider = Provider<BuildingsRepository>(
  (ref) => BuildingsRepositoryImpl(ref.watch(buildingsRemoteDataSourceProvider)),
);

/// قائمة العمارات — تُبطَّل بـ `ref.invalidate` بعد إضافة عمارة.
final buildingsProvider = FutureProvider<List<Building>>(
  (ref) => ref.watch(buildingsRepositoryProvider).fetchBuildings(),
  isAutoDispose: true,
  retry: noAutoRetry,
);

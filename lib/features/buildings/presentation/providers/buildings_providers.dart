import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/retry_policy.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../data/datasources/buildings_remote_data_source.dart';
import '../../data/local/buildings_local_data_source.dart';
import '../../data/repositories/buildings_repository_impl.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';

final buildingsRemoteDataSourceProvider = Provider<BuildingsRemoteDataSource>(
  (ref) => BuildingsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final buildingsLocalDataSourceProvider = Provider<BuildingsLocalDataSource>(
  (ref) => BuildingsLocalDataSource(ref.watch(appDatabaseProvider)),
);

final buildingsRepositoryProvider = Provider<BuildingsRepository>(
  (ref) => BuildingsRepositoryImpl(
    ref.watch(buildingsRemoteDataSourceProvider),
    ref.watch(buildingsLocalDataSourceProvider),
  ),
);

/// قائمة العمارات — تُبطَّل بعد إضافة عمارة وبعد كل مزامنة ناجحة.
final buildingsProvider = FutureProvider<List<Building>>((ref) {
  ref.watch(syncControllerProvider.select((state) => state.lastCompletedAt));
  return ref.watch(buildingsRepositoryProvider).fetchBuildings();
}, isAutoDispose: true, retry: noAutoRetry);

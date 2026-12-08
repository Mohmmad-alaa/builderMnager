import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/retry_policy.dart';
import '../../data/local/buildings_local_data_source.dart';
import '../../data/repositories/buildings_repository_impl.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';

final buildingsLocalDataSourceProvider = Provider<BuildingsLocalDataSource>(
  (ref) => BuildingsLocalDataSource(ref.watch(appDatabaseProvider)),
);

final buildingsRepositoryProvider = Provider<BuildingsRepository>(
  (ref) => BuildingsRepositoryImpl(ref.watch(buildingsLocalDataSourceProvider)),
);

/// قائمة العمارات — تُبطَّل بـ `ref.invalidate` بعد إضافة عمارة.
final buildingsProvider = FutureProvider<List<Building>>(
  (ref) => ref.watch(buildingsRepositoryProvider).fetchBuildings(),
  isAutoDispose: true,
  retry: noAutoRetry,
);

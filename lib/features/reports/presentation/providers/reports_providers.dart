import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/retry_policy.dart';
import '../../../../core/utils/month_range.dart';
import '../../data/local/reports_local_data_source.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/repositories/reports_repository.dart';

final reportsLocalDataSourceProvider = Provider<ReportsLocalDataSource>(
  (ref) => ReportsLocalDataSource(ref.watch(appDatabaseProvider)),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(reportsLocalDataSourceProvider)),
);

/// تقارير الشهر لطابق واحد.
final floorMonthReportsProvider =
    FutureProvider.family<
      List<DailyReport>,
      ({String floorId, MonthRange month})
    >(
      (ref, args) => ref
          .watch(reportsRepositoryProvider)
          .fetchMonthReports(floorId: args.floorId, month: args.month),
      isAutoDispose: true,
      retry: noAutoRetry,
    );

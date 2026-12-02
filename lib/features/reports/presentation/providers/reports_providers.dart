import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/retry_policy.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../../core/utils/month_range.dart';
import '../../data/datasources/reports_remote_data_source.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/repositories/reports_repository.dart';

final reportsRemoteDataSourceProvider = Provider<ReportsRemoteDataSource>(
  (ref) => ReportsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(reportsRemoteDataSourceProvider)),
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

/// تقرير يوم واحد (null = لا يوجد تقرير).
final dayReportProvider =
    FutureProvider.family<
      DailyReport?,
      ({String floorId, DateTime date})
    >(
      (ref, args) => ref
          .watch(reportsRepositoryProvider)
          .fetchReport(floorId: args.floorId, date: args.date),
      isAutoDispose: true,
      retry: noAutoRetry,
    );

/// مؤشر التقارير غير المزامنة — صفر حتى تُضاف الطبقة المحلية.
final pendingSyncCountProvider = StreamProvider<int>(
  (ref) => ref.watch(reportsRepositoryProvider).watchPendingSyncCount(),
  retry: noAutoRetry,
);

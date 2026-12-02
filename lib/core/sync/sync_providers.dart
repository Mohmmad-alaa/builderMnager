import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/buildings/presentation/providers/buildings_providers.dart';
import '../../features/floors/presentation/providers/floors_providers.dart';
import '../../features/reports/presentation/providers/reports_providers.dart';
import '../error/app_failure.dart';
import 'sync_service.dart';

/// حالة المزامنة كما تعرضها الواجهة.
class SyncState {
  const SyncState({
    this.isRunning = false,
    this.lastCompletedAt,
    this.error,
  });

  final bool isRunning;

  /// يتغيّر بعد كل مزامنة ناجحة — الـ Providers تراقبه لإعادة الجلب.
  final DateTime? lastCompletedAt;

  final String? error;

  bool get hasError => error != null;
}

class SyncController extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState();

  Future<void> run() async {
    if (state.isRunning) return;

    state = SyncState(isRunning: true, lastCompletedAt: state.lastCompletedAt);

    try {
      await ref.read(syncServiceProvider).sync();
      state = SyncState(lastCompletedAt: DateTime.now());
    } catch (error) {
      state = SyncState(
        lastCompletedAt: state.lastCompletedAt,
        error: messageOf(error),
      );
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    buildingsRemote: ref.watch(buildingsRemoteDataSourceProvider),
    floorsRemote: ref.watch(floorsRemoteDataSourceProvider),
    reportsRemote: ref.watch(reportsRemoteDataSourceProvider),
    buildingsLocal: ref.watch(buildingsLocalDataSourceProvider),
    floorsLocal: ref.watch(floorsLocalDataSourceProvider),
    reportsLocal: ref.watch(reportsLocalDataSourceProvider),
  ),
);

/// يستخدمه المستودع لجدولة مزامنة بعد الكتابة المحلية دون انتظارها.
final syncSchedulerProvider = Provider<SyncScheduler>(
  (ref) => SyncScheduler(() => ref.read(syncControllerProvider.notifier).run()),
);

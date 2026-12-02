import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/buildings/data/datasources/buildings_remote_data_source.dart';
import '../../features/buildings/data/local/buildings_local_data_source.dart';
import '../../features/floors/data/datasources/floors_remote_data_source.dart';
import '../../features/floors/data/local/floors_local_data_source.dart';
import '../../features/reports/data/datasources/reports_remote_data_source.dart';
import '../../features/reports/data/local/reports_local_data_source.dart';

/// محرّك المزامنة: يرفع التعديلات المحلية ثم ينزل نسخة جديدة من الخادم.
///
/// الترتيب مقصود: **الرفع أولاً** حتى لا يمسح التنزيل تعديلات لم تُرفع بعد.
class SyncService {
  SyncService({
    required this.buildingsRemote,
    required this.floorsRemote,
    required this.reportsRemote,
    required this.buildingsLocal,
    required this.floorsLocal,
    required this.reportsLocal,
    Connectivity? connectivity,
  }) : _connectivity = connectivity ?? Connectivity();

  final BuildingsRemoteDataSource buildingsRemote;
  final FloorsRemoteDataSource floorsRemote;
  final ReportsRemoteDataSource reportsRemote;
  final BuildingsLocalDataSource buildingsLocal;
  final FloorsLocalDataSource floorsLocal;
  final ReportsLocalDataSource reportsLocal;
  final Connectivity _connectivity;

  bool _isRunning = false;

  Future<void> sync() async {
    if (_isRunning) return;
    _isRunning = true;

    try {
      if (!await _isOnline()) return;

      await _pushReports();
      await _pushDeletions();
      await _pullEverything();
    } finally {
      _isRunning = false;
    }
  }

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  /// يرفع كل تقرير معلّق. فشل تقرير واحد لا يوقف البقية،
  /// ويبقى في الطابور للمحاولة القادمة.
  Future<void> _pushReports() async {
    final pending = await reportsLocal.fetchPendingInputs();

    for (final input in pending) {
      try {
        final reportId = await reportsRemote.upsertReport(input);
        await reportsRemote.replaceWorkers(reportId, input.workers);
        await reportsRemote.replacePhotos(reportId, input.photoPaths);
        await reportsLocal.markSynced(input.id!);
      } catch (_) {
        // يبقى محلياً بحالة pending.
      }
    }
  }

  Future<void> _pushDeletions() async {
    final deletedIds = await reportsLocal.fetchDeletedIds();

    for (final reportId in deletedIds) {
      try {
        await reportsRemote.deleteReport(reportId);
        await reportsLocal.hardDelete(reportId);
      } catch (_) {
        // يبقى بحالة deleted للمحاولة القادمة.
      }
    }
  }

  Future<void> _pullEverything() async {
    final buildings = await buildingsRemote.fetchAll();
    await buildingsLocal.replaceAll(buildings);

    final floors = await floorsRemote.fetchAll();
    await floorsLocal.replaceAll(floors);

    final reports = await reportsRemote.fetchAll();
    await reportsLocal.replaceAllSynced(reports);
  }
}

/// يجدول مزامنة في الخلفية بعد أي كتابة محلية دون أن تنتظرها الواجهة.
class SyncScheduler {
  SyncScheduler(this._run);

  final Future<void> Function() _run;

  void schedule() => unawaited(_run());
}

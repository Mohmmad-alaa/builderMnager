import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../config/app_config.dart';
import 'sync_providers.dart';

/// يشغّل المزامنة عند بدء التطبيق وعند عودة الاتصال بالشبكة.
///
/// لا يفعل شيئاً إذا لم يكن الاتصال بـ Supabase مضبوطاً (حالة الاختبارات).
class SyncScope extends ConsumerStatefulWidget {
  const SyncScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SyncScope> createState() => _SyncScopeState();
}

class _SyncScopeState extends ConsumerState<SyncScope> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void initState() {
    super.initState();
    if (!AppConfig.isConfigured) return;

    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((result) => result != ConnectivityResult.none);
      if (online) _runSync();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _runSync());
  }

  void _runSync() {
    if (!mounted) return;
    // لا مزامنة قبل تسجيل الدخول.
    if (ref.read(currentUserProvider) == null) return;
    ref.read(syncControllerProvider.notifier).run();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

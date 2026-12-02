import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/app_failure.dart';
import 'app_error_view.dart';
import 'app_loading.dart';

/// يعرض بيانات [value] مع حالات التحميل والخطأ في مكان واحد،
/// حتى لا تتكرّر نفس الشروط في كل شاشة.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loadingLabel,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (data) => builder(context, data),
      loading: () => loadingLabel == null
          ? const AppLoading()
          : AppLoading(label: loadingLabel!),
      error: (error, stackTrace) => AppErrorView(
        message: messageOf(error),
        onRetry: onRetry,
      ),
    );
  }
}

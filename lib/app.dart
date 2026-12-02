import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/constants/app_strings.dart';
import 'core/sync/sync_scope.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_error_view.dart';
import 'core/widgets/app_loading.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/buildings/presentation/screens/buildings_list_screen.dart';

/// جذر التطبيق: عربي بالكامل واتجاه RTL.
class BuildReportsApp extends StatelessWidget {
  const BuildReportsApp({super.key, this.startupError});

  /// خطأ التهيئة الأولي (إن وُجد) — يُعرض للمستخدم بدل شاشة بيضاء.
  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return SyncScope(
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,

        // العربية فقط. اختيار اللغة العربية يجعل الاتجاه RTL تلقائياً
        // في كل الشاشات والحوارات والقوائم.
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        theme: AppTheme.light(),
        home: _AuthGate(startupError: startupError),
      ),
    );
  }
}

/// بوّابة الجلسة: تسجيل دخول، أو قائمة العمارات، أو رسالة إعداد ناقص.
class _AuthGate extends ConsumerWidget {
  const _AuthGate({this.startupError});

  final String? startupError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (startupError != null) {
      return _ConfigErrorScreen(message: startupError!);
    }

    if (!AppConfig.isConfigured) {
      return const _ConfigErrorScreen(message: AppStrings.missingConfig);
    }

    final user = ref.watch(currentUserProvider);
    if (user != null) return const BuildingsListScreen();

    // قبل وصول أول حدث من تدفّق الجلسة نعرض تحميلاً قصيراً.
    final authState = ref.watch(authStateProvider);
    if (authState.isLoading) {
      return const Scaffold(body: AppLoading());
    }

    return const LoginScreen();
  }
}

class _ConfigErrorScreen extends StatelessWidget {
  const _ConfigErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appTitle)),
      body: AppErrorView(message: message),
    );
  }
}

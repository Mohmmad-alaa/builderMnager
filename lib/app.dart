import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/buildings/presentation/screens/buildings_list_screen.dart';

/// جذر التطبيق: عربي بالكامل واتجاه RTL.
class BuildReportsApp extends StatelessWidget {
  const BuildReportsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      home: const BuildingsListScreen(),
    );
  }
}

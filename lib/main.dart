import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/database/database_factory_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // اختيار تنفيذ SQLite حسب المنصة (أندرويد أو ويندوز).
  configureDatabaseFactory();

  // تهيئة صيغ التاريخ العربية (تُستخدم في الملخصات والتقارير).
  Intl.defaultLocale = 'ar';
  await initializeDateFormatting('ar');

  // الاتصال بـ Supabase. إن لم تُمرَّر البيانات يعمل التطبيق
  // في وضع محدود ويظهر تنبيه بدل الانهيار.
  String? startupError;
  if (AppConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseKey,
      );
    } catch (error) {
      startupError = 'تعذّر الاتصال بخادم البيانات: $error';
    }
  }

  runApp(
    ProviderScope(
      child: BuildReportsApp(startupError: startupError),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/database/database_factory_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // اختيار تنفيذ SQLite حسب المنصة (أندرويد أو ويندوز).
  configureDatabaseFactory();

  // تهيئة صيغ التاريخ العربية (تُستخدم في الملخصات والتقارير).
  Intl.defaultLocale = 'ar';
  await initializeDateFormatting('ar');

  runApp(const ProviderScope(child: BuildReportsApp()));
}

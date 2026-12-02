import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

/// قاعدة البيانات المحلية — تُفتح مرة واحدة ويُعاد استخدام نفس الوعد.
final appDatabaseProvider = Provider<Future<AppDatabase>>(
  (ref) => AppDatabase.open(),
);

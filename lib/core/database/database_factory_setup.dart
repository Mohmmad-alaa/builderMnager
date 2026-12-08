import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// يختار تنفيذ SQLite المناسب للمنصة.
///
/// `sqflite` الأصلية تعمل على أندرويد وiOS فقط، وعلى سطح المكتب
/// (ويندوز/لينكس) نستخدم `sqflite_common_ffi` بنفس الواجهة تماماً،
/// فباقي الكود لا يتغيّر.
void configureDatabaseFactory() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// قاعدة البيانات المحلية (SQLite) — مصدر الحقيقة الوحيد في التطبيق.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int schemaVersion = 2;
  static const String fileName = 'build_reports.db';

  /// `factory` و`path` اختياريان للاختبارات (sqflite_common_ffi).
  static Future<AppDatabase> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? await _defaultPath(dbFactory);

    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          for (final statement in _schema) {
            await db.execute(statement);
          }
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // الإصدار 2: دعم الأقبية (طوابق بأرقام سالبة).
          if (oldVersion < 2) {
            await db.execute(
              'ALTER TABLE buildings ADD COLUMN basements_count '
              'INTEGER NOT NULL DEFAULT 0',
            );
          }
        },
      ),
    );

    return AppDatabase._(db);
  }

  /// مسار الملف الدائم.
  ///
  /// على أندرويد/iOS تُستخدم حاوية التطبيق المعتادة، وعلى سطح المكتب
  /// نضع الملف في مجلد دعم التطبيق (`%APPDATA%` على ويندوز) لأن
  /// `getDatabasesPath()` هناك يعيد مساراً نسبياً لمجلد التشغيل
  /// قد يُمسح مع البناء.
  static Future<String> _defaultPath(DatabaseFactory factory) async {
    if (Platform.isAndroid || Platform.isIOS) {
      return p.join(await factory.getDatabasesPath(), fileName);
    }

    final support = await getApplicationSupportDirectory();
    final directory = Directory(p.join(support.path, 'databases'));
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    return p.join(directory.path, fileName);
  }

  static const List<String> _schema = [
    '''
    CREATE TABLE buildings (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      floors_count INTEGER NOT NULL,
      basements_count INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE floors (
      id TEXT PRIMARY KEY,
      building_id TEXT NOT NULL,
      number INTEGER NOT NULL
    )
    ''',
    'CREATE INDEX floors_building_idx ON floors (building_id, number)',
    '''
    CREATE TABLE reports (
      id TEXT PRIMARY KEY,
      floor_id TEXT NOT NULL,
      report_date TEXT NOT NULL,
      work_done TEXT NOT NULL DEFAULT '',
      progress_percent INTEGER NOT NULL DEFAULT 0,
      workers_count INTEGER NOT NULL DEFAULT 0,
      notes TEXT,
      updated_at TEXT
    )
    ''',
    'CREATE UNIQUE INDEX reports_floor_date_idx ON reports (floor_id, report_date)',
    'CREATE INDEX reports_floor_month_idx ON reports (floor_id, report_date DESC)',
    '''
    CREATE TABLE report_workers (
      report_id TEXT NOT NULL,
      trade TEXT NOT NULL,
      count INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (report_id, trade)
    )
    ''',
    '''
    CREATE TABLE report_photos (
      report_id TEXT NOT NULL,
      url TEXT NOT NULL,
      position INTEGER NOT NULL DEFAULT 0
    )
    ''',
    'CREATE INDEX report_photos_report_idx ON report_photos (report_id)',
  ];
}

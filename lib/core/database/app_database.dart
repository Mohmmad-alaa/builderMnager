import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// قاعدة البيانات المحلية (SQLite) — مصدر الحقيقة داخل التطبيق.
///
/// كل قراءة تمرّ من هنا، وكل كتابة تُحفظ هنا أولاً ثم تُزامن.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int schemaVersion = 1;
  static const String fileName = 'build_reports.db';

  /// `factory` و`path` اختياريان للاختبارات (sqflite_common_ffi).
  static Future<AppDatabase> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);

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
      ),
    );

    return AppDatabase._(db);
  }

  static const List<String> _schema = [
    '''
    CREATE TABLE buildings (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      floors_count INTEGER NOT NULL,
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
      updated_at TEXT,
      -- synced: مطابق للخادم | pending: تعديل محلي لم يُرفع | deleted: حُذف محلياً
      sync_state TEXT NOT NULL DEFAULT 'synced'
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

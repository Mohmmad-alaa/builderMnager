import 'package:build_reports/core/database/app_database.dart';
import 'package:build_reports/core/utils/month_range.dart';
import 'package:build_reports/features/floors/data/local/floors_local_data_source.dart';
import 'package:build_reports/features/floors/data/models/floor_model.dart';
import 'package:build_reports/features/reports/data/local/reports_local_data_source.dart';
import 'package:build_reports/features/reports/data/models/daily_report_model.dart';
import 'package:build_reports/features/reports/domain/entities/report_input.dart';
import 'package:build_reports/features/reports/domain/entities/trade.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late ReportsLocalDataSource reports;
  late FloorsLocalDataSource floors;

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    reports = ReportsLocalDataSource(Future.value(database));
    floors = FloorsLocalDataSource(Future.value(database));

    await floors.replaceAll(const [
      FloorModel(id: 'f0', buildingId: 'b1', number: 0),
      FloorModel(id: 'f1', buildingId: 'b1', number: 1),
    ]);
  });

  tearDown(() async {
    await database.db.close();
  });

  ReportInput input({
    String? id,
    String floorId = 'f0',
    DateTime? date,
    int progress = 40,
    Map<Trade, int> workers = const {Trade.builder: 3, Trade.assistant: 2},
    List<String> photos = const [],
  }) => ReportInput(
    id: id,
    floorId: floorId,
    date: date ?? DateTime(2026, 11, 12),
    workDone: 'صبّة سقف',
    progressPercent: progress,
    workers: workers,
    notes: 'ملاحظة',
    photoPaths: photos,
  );

  group('الحفظ المحلي', () {
    test('يُحفظ التقرير بحالة pending ويظهر في قراءة الشهر', () async {
      final saved = await reports.save(input(photos: ['/p/1.jpg']));

      expect(await reports.pendingCount(), 1);

      final month = await reports.fetchMonth(
        floorId: 'f0',
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(month, hasLength(1));
      expect(month.single.id, saved.id);
      expect(month.single.workDone, 'صبّة سقف');
      // مجموع العمال يُحسب محلياً كما يحسبه الـ Trigger على الخادم.
      expect(month.single.workersCount, 5);
      expect(month.single.workersByTrade[Trade.builder], 3);
      expect(month.single.photos.single.path, '/p/1.jpg');
    });

    test('التعديل يستبدل العمال والصور ولا يكرّر التقرير', () async {
      final first = await reports.save(input(photos: ['/p/1.jpg']));
      await reports.save(
        input(
          id: first.id,
          progress: 80,
          workers: {Trade.electrician: 4},
          photos: ['/p/2.jpg', '/p/3.jpg'],
        ),
      );

      final month = await reports.fetchMonth(
        floorId: 'f0',
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(month, hasLength(1));
      expect(month.single.progressPercent, 80);
      expect(month.single.workersCount, 4);
      expect(month.single.workersByTrade.containsKey(Trade.builder), isFalse);
      expect(month.single.photos, hasLength(2));
    });

    test('الحذف يخفي التقرير ويبقى في الطابور حتى يُرفع', () async {
      final saved = await reports.save(input());

      await reports.markDeleted(saved.id);

      expect(
        await reports.fetchMonth(
          floorId: 'f0',
          month: MonthRange(DateTime(2026, 11)),
        ),
        isEmpty,
      );
      expect(await reports.pendingCount(), 1);
      expect(await reports.fetchDeletedIds(), [saved.id]);
    });

    test('بعد markSynced يخرج من قائمة الانتظار', () async {
      final saved = await reports.save(input());

      await reports.markSynced(saved.id);

      expect(await reports.pendingCount(), 0);
      expect(await reports.fetchPendingInputs(), isEmpty);
      // ويبقى ظاهراً للقراءة.
      expect(
        await reports.fetchMonth(
          floorId: 'f0',
          month: MonthRange(DateTime(2026, 11)),
        ),
        hasLength(1),
      );
    });

    test('التقارير خارج الشهر المطلوب لا تُقرأ', () async {
      await reports.save(input(date: DateTime(2026, 10, 31)));
      await reports.save(input(date: DateTime(2026, 11, 1)));

      final november = await reports.fetchMonth(
        floorId: 'f0',
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(november, hasLength(1));
      expect(november.single.reportDate, DateTime(2026, 11, 1));
    });
  });

  group('الملخص الشهري', () {
    test('يحسب الأيام ومجموع العمال ومتوسط الإنجاز', () async {
      await reports.save(input(date: DateTime(2026, 11, 1), progress: 40));
      await reports.save(input(date: DateTime(2026, 11, 2), progress: 61));
      await reports.save(
        input(
          floorId: 'f1',
          date: DateTime(2026, 11, 3),
          progress: 10,
          workers: {Trade.carpenter: 1},
        ),
      );

      final summaries = await floors.fetchMonthlySummaries(
        buildingId: 'b1',
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(summaries['f0']!.workDays, 2);
      expect(summaries['f0']!.totalWorkers, 10);
      expect(summaries['f0']!.avgProgress, 51); // (40+61)/2 = 50.5 → 51
      expect(summaries['f1']!.workDays, 1);
      expect(summaries['f1']!.totalWorkers, 1);
    });

    test('التقرير المحذوف لا يدخل في الملخص', () async {
      final saved = await reports.save(input(progress: 90));
      await reports.markDeleted(saved.id);

      final summaries = await floors.fetchMonthlySummaries(
        buildingId: 'b1',
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(summaries.containsKey('f0'), isFalse);
    });
  });

  group('التنزيل من الخادم', () {
    test('replaceAllSynced يستبدل المزامن ويحتفظ بالمعلّق', () async {
      // صف معلّق محلياً لنفس اليوم، وصف آخر مزامن سابقاً.
      await reports.save(input(date: DateTime(2026, 11, 5), progress: 15));
      await reports.save(input(date: DateTime(2026, 11, 6), progress: 20));
      await reports.markSynced(
        (await reports.fetchOne(
          floorId: 'f0',
          date: DateTime(2026, 11, 6),
        ))!.id,
      );

      await reports.replaceAllSynced([
        // نسخة الخادم ليوم 5 أقدم من تعديلنا المحلي → يجب ألا تمسحه.
        DailyReportModel(
          id: 'server-5',
          floorId: 'f0',
          reportDate: DateTime(2026, 11, 5),
          workDone: 'نسخة الخادم',
          progressPercent: 99,
          workersCount: 9,
          updatedAt: DateTime(2026, 11, 5),
        ),
        // يوم جديد لم نعرفه محلياً.
        DailyReportModel(
          id: 'server-7',
          floorId: 'f0',
          reportDate: DateTime(2026, 11, 7),
          workDone: 'عمل جديد',
          progressPercent: 30,
          workersCount: 2,
          updatedAt: DateTime(2026, 11, 7),
        ),
      ]);

      final month = await reports.fetchMonth(
        floorId: 'f0',
        month: MonthRange(DateTime(2026, 11)),
      );
      final byDate = {
        for (final report in month) report.reportDate: report,
      };

      // المحلي المعلّق بقي كما هو.
      expect(byDate[DateTime(2026, 11, 5)]!.progressPercent, 15);
      // الصف المزامن القديم اختفى وحلّ محله الجديد.
      expect(byDate[DateTime(2026, 11, 6)], isNull);
      expect(byDate[DateTime(2026, 11, 7)]!.workDone, 'عمل جديد');
      expect(month, hasLength(2));
    });
  });

  test('مؤشر غير المزامن يبدأ بالعدد الحالي ويحدّثه بعد الحفظ', () async {
    expect(await reports.watchPendingCount().first, 0);

    final saved = await reports.save(input());
    expect(await reports.watchPendingCount().first, 1);

    await reports.markSynced(saved.id);
    expect(await reports.watchPendingCount().first, 0);
  });
}

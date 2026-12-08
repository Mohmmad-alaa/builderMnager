import 'package:build_reports/core/constants/app_strings.dart';
import 'package:build_reports/core/database/app_database.dart';
import 'package:build_reports/core/utils/month_range.dart';
import 'package:build_reports/features/buildings/data/local/buildings_local_data_source.dart';
import 'package:build_reports/features/floors/data/local/floors_local_data_source.dart';
import 'package:build_reports/features/reports/data/local/reports_local_data_source.dart';
import 'package:build_reports/features/reports/domain/entities/report_input.dart';
import 'package:build_reports/features/reports/domain/entities/trade.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late BuildingsLocalDataSource buildings;
  late FloorsLocalDataSource floors;
  late ReportsLocalDataSource reports;
  late String floor0;
  late String floor1;

  setUp(() async {
    database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    buildings = BuildingsLocalDataSource(Future.value(database));
    floors = FloorsLocalDataSource(Future.value(database));
    reports = ReportsLocalDataSource(Future.value(database));

    // عمارة بطابقين: الأرضي والأول (المعرّفات تُولَّد تلقائياً).
    final building = await buildings.create(name: 'عمارة الشمال', floorsCount: 2);
    final createdFloors = await floors.fetchByBuilding(building.id);
    floor0 = createdFloors[0].id;
    floor1 = createdFloors[1].id;
  });

  tearDown(() async {
    await database.db.close();
  });

  Future<String> firstBuildingId() async =>
      (await buildings.fetchAll()).single.id;

  ReportInput input({
    String? id,
    String? floorId,
    DateTime? date,
    int progress = 40,
    Map<Trade, int> workers = const {Trade.builder: 3, Trade.assistant: 2},
    List<String> photos = const [],
  }) => ReportInput(
    id: id,
    floorId: floorId ?? floor0,
    date: date ?? DateTime(2026, 11, 12),
    workDone: 'صبّة سقف',
    progressPercent: progress,
    workers: workers,
    notes: 'ملاحظة',
    photoPaths: photos,
  );

  group('إنشاء العمارة', () {
    test('يُنشئ الطوابق تلقائياً من 0 إلى العدد - 1', () async {
      final list = await buildings.fetchAll();

      expect(list, hasLength(1));
      expect(list.single.name, 'عمارة الشمال');
      expect(list.single.floorsCount, 2);

      final created = await floors.fetchByBuilding(list.single.id);
      expect(created.map((floor) => floor.number), [0, 1]);
    });

    test('عمارة ثانية تُضاف ولا تستبدل الأولى', () async {
      await buildings.create(name: 'عمارة الجنوب', floorsCount: 3);

      final list = await buildings.fetchAll();
      expect(list, hasLength(2));
      expect(list.map((building) => building.name), contains('عمارة الجنوب'));
    });
  });

  group('حفظ التقرير', () {
    test('يظهر في قراءة الشهر مع مجموع العمال والصور', () async {
      final saved = await reports.save(input(photos: ['/p/1.jpg']));

      final month = await reports.fetchMonth(
        floorId: floor0,
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(month, hasLength(1));
      expect(month.single.id, saved.id);
      expect(month.single.workDone, 'صبّة سقف');
      // مجموع العمال يُحسب من المهن.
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
        floorId: floor0,
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(month, hasLength(1));
      expect(month.single.progressPercent, 80);
      expect(month.single.workersCount, 4);
      expect(month.single.workersByTrade.containsKey(Trade.builder), isFalse);
      expect(month.single.photos, hasLength(2));
    });

    test('حفظ نفس اليوم بمعرّف جديد يستبدل القديم (قيد التفرّد)', () async {
      await reports.save(input(progress: 10));
      await reports.save(input(progress: 70));

      final month = await reports.fetchMonth(
        floorId: floor0,
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(month, hasLength(1));
      expect(month.single.progressPercent, 70);
    });

    test('التقارير خارج الشهر المطلوب لا تُقرأ', () async {
      await reports.save(input(date: DateTime(2026, 10, 31)));
      await reports.save(input(date: DateTime(2026, 11, 1)));

      final november = await reports.fetchMonth(
        floorId: floor0,
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(november, hasLength(1));
      expect(november.single.reportDate, DateTime(2026, 11, 1));
    });

    test('الحذف يزيل التقرير وعماله وصوره', () async {
      final saved = await reports.save(
        input(photos: ['/p/1.jpg'], workers: {Trade.builder: 2}),
      );

      await reports.delete(saved.id);

      expect(
        await reports.fetchMonth(
          floorId: floor0,
          month: MonthRange(DateTime(2026, 11)),
        ),
        isEmpty,
      );
      expect(await reports.fetchOne(floorId: floor0, date: DateTime(2026, 11, 12)), isNull);

      final orphans = await database.db.query(
        'report_workers',
        where: 'report_id = ?',
        whereArgs: [saved.id],
      );
      expect(orphans, isEmpty);
    });
  });

  group('الملخص الشهري', () {
    test('يحسب الأيام ومجموع العمال ومتوسط الإنجاز', () async {
      await reports.save(input(date: DateTime(2026, 11, 1), progress: 40));
      await reports.save(input(date: DateTime(2026, 11, 2), progress: 61));
      await reports.save(
        input(
          floorId: floor1,
          date: DateTime(2026, 11, 3),
          progress: 10,
          workers: {Trade.carpenter: 1},
        ),
      );

      final summaries = await floors.fetchMonthlySummaries(
        buildingId: await firstBuildingId(),
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(summaries[floor0]!.workDays, 2);
      expect(summaries[floor0]!.totalWorkers, 10);
      expect(summaries[floor0]!.avgProgress, 51); // (40+61)/2 = 50.5 → 51
      expect(summaries[floor1]!.workDays, 1);
      expect(summaries[floor1]!.totalWorkers, 1);
    });

    test('التقرير المحذوف لا يدخل في الملخص', () async {
      final saved = await reports.save(input(progress: 90));
      await reports.delete(saved.id);

      final summaries = await floors.fetchMonthlySummaries(
        buildingId: await firstBuildingId(),
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(summaries.containsKey(floor0), isFalse);
    });
  });

  group('الأقبية', () {
    test('إنشاء عمارة بأقبية: مستويات سالبة ثم الأرضي ثم الطوابق', () async {
      final building = await buildings.create(
        name: 'عمارة بأقبية',
        floorsCount: 3,
        basementsCount: 2,
      );

      expect(building.basementsCount, 2);
      expect(building.totalLevels, 5);

      final levels = await floors.fetchByBuilding(building.id);
      expect(levels.map((floor) => floor.number), [-2, -1, 0, 1, 2]);
    });

    test('تسمية المستويات: قبو سالب وأرضي وطابق', () {
      expect(AppStrings.floorLabel(-1), 'القبو الأول');
      expect(AppStrings.floorLabel(-2), 'القبو الثاني');
      expect(AppStrings.floorLabel(-11), 'القبو 11');
      expect(AppStrings.floorLabel(0), AppStrings.groundFloor);
      expect(AppStrings.floorLabel(3), 'الطابق 3');
    });

    test('تقرير في القبو يدخل في الملخص الشهري', () async {
      final building = await buildings.create(
        name: 'عمارة بأقبية',
        floorsCount: 2,
        basementsCount: 1,
      );
      final levels = await floors.fetchByBuilding(building.id);
      final basement = levels.firstWhere((floor) => floor.number == -1);

      await reports.save(
        input(
          floorId: basement.id,
          progress: 30,
          workers: {Trade.builder: 2},
        ),
      );

      final summaries = await floors.fetchMonthlySummaries(
        buildingId: building.id,
        month: MonthRange(DateTime(2026, 11)),
      );

      expect(summaries[basement.id]!.floorNumber, -1);
      expect(summaries[basement.id]!.avgProgress, 30);
      expect(summaries[basement.id]!.totalWorkers, 2);
    });
  });
}

import 'package:build_reports/core/constants/app_strings.dart';
import 'package:build_reports/core/utils/month_range.dart';
import 'package:build_reports/features/buildings/domain/entities/building.dart';
import 'package:build_reports/features/buildings/domain/repositories/buildings_repository.dart';
import 'package:build_reports/features/buildings/presentation/providers/buildings_providers.dart';
import 'package:build_reports/features/buildings/presentation/widgets/building_massing_view.dart';
import 'package:build_reports/features/floors/domain/entities/floor.dart';
import 'package:build_reports/features/floors/domain/entities/floor_monthly_summary.dart';
import 'package:build_reports/features/floors/domain/repositories/floors_repository.dart';
import 'package:build_reports/features/floors/presentation/providers/floors_providers.dart';
import 'package:build_reports/features/floors/presentation/widgets/isometric_building.dart';
import 'package:build_reports/features/home/presentation/screens/home_screen.dart';
import 'package:build_reports/features/reports/domain/entities/daily_report.dart';
import 'package:build_reports/features/reports/domain/entities/report_input.dart';
import 'package:build_reports/features/reports/domain/repositories/reports_repository.dart';
import 'package:build_reports/features/reports/presentation/providers/reports_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _building = Building(
  id: 'b1',
  name: 'عمارة الشمال',
  floorsCount: 2,
  createdAt: DateTime(2026, 11, 1),
);

class _FakeBuildingsRepository implements BuildingsRepository {
  _FakeBuildingsRepository(this.buildings);

  final List<Building> buildings;

  @override
  Future<List<Building>> fetchBuildings() async => buildings;

  @override
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
    int basementsCount = 0,
  }) async => throw UnimplementedError();
}

class _FakeFloorsRepository implements FloorsRepository {
  _FakeFloorsRepository({this.floors = _defaultFloors});

  static const List<Floor> _defaultFloors = [
    Floor(id: 'f0', buildingId: 'b1', number: 0),
    Floor(id: 'f1', buildingId: 'b1', number: 1),
  ];

  final List<Floor> floors;

  @override
  Future<List<Floor>> fetchFloors(String buildingId) async => floors;

  @override
  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  }) async => const {
    'f0': FloorMonthlySummary(
      floorId: 'f0',
      floorNumber: 0,
      workDays: 3,
      totalWorkers: 5,
      avgProgress: 60,
    ),
  };
}

class _FakeReportsRepository implements ReportsRepository {
  @override
  Future<void> deleteReport(String reportId) async {}

  @override
  Future<List<DailyReport>> fetchMonthReports({
    required String floorId,
    required MonthRange month,
  }) async => const [];

  @override
  Future<DailyReport?> fetchReport({
    required String floorId,
    required DateTime date,
  }) async => null;

  @override
  Future<DailyReport> saveReport(ReportInput input) async =>
      throw UnimplementedError();
}

Widget _wrap(
  Widget child, {
  List<Building> buildings = const [],
  List<Floor>? floors,
}) {
  return ProviderScope(
    overrides: [
      reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
      floorsRepositoryProvider.overrideWithValue(
        _FakeFloorsRepository(
          floors: floors ?? _FakeFloorsRepository._defaultFloors,
        ),
      ),
      buildingsRepositoryProvider.overrideWithValue(
        _FakeBuildingsRepository(buildings),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

  testWidgets('الشريط الجانبي: حالة فارغة مع زر إضافة', (tester) async {
    await tester.pumpWidget(_wrap(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.buildingsTitle), findsOneWidget);
    expect(find.text(AppStrings.buildingsEmpty), findsOneWidget);
    expect(find.text(AppStrings.addBuilding), findsOneWidget);
  });

  testWidgets('العمارة الأولى تُختار تلقائياً ويظهر مجسّمها', (tester) async {
    await tester.pumpWidget(_wrap(const HomeScreen(), buildings: [_building]));
    await tester.pumpAndSettle();

    // الاسم في الشريط الجانبي وفي عنوان المجسّم.
    expect(find.text('عمارة الشمال'), findsWidgets);
    expect(find.byType(IsometricBuilding), findsOneWidget);
  });

  testWidgets('المجسّم: يعرض رقم كل طابق ونسبة إنجازه', (tester) async {
    await tester.pumpWidget(_wrap(BuildingMassingView(building: _building)));
    await tester.pumpAndSettle();

    // الطابق الأرضي له ملخص 60%، والطابق الأول بلا عمل.
    expect(find.text('أرضي'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text(AppStrings.noWork), findsWidgets);
  });

  testWidgets('المجسّم: يرسم الأقبية أسفل منسوب الأرض', (tester) async {
    await tester.pumpWidget(
      _wrap(
        BuildingMassingView(building: _building),
        floors: const [
          Floor(id: 'b1', buildingId: 'b1', number: -1),
          Floor(id: 'f0', buildingId: 'b1', number: 0),
          Floor(id: 'f1', buildingId: 'b1', number: 1),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // قبو + أرضي (60%) + أول.
    expect(find.byType(IsometricBuilding), findsOneWidget);
    expect(find.text('ق1'), findsOneWidget);
    expect(find.text('أرضي'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
  });
}

import 'package:build_reports/app.dart';
import 'package:build_reports/core/constants/app_strings.dart';
import 'package:build_reports/features/buildings/domain/entities/building.dart';
import 'package:build_reports/features/buildings/domain/repositories/buildings_repository.dart';
import 'package:build_reports/features/buildings/presentation/providers/buildings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// مستودع وهمي: يسمح باختبار هيكل التطبيق بلا قاعدة بيانات حقيقية
/// (قاعدة SQLite تحتاج حلقة أحداث حقيقية لا تتوفّر داخل اختبارات الودجات).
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

void main() {
  Widget appWith(List<Building> buildings) => ProviderScope(
    overrides: [
      buildingsRepositoryProvider.overrideWithValue(
        _FakeBuildingsRepository(buildings),
      ),
    ],
    child: const BuildReportsApp(),
  );

  testWidgets('التطبيق يبدأ بالعربية واتجاه RTL', (tester) async {
    await tester.pumpWidget(appWith(const []));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.buildingsTitle), findsOneWidget);

    final direction = Directionality.of(
      tester.element(find.text(AppStrings.buildingsTitle)),
    );
    expect(direction, TextDirection.rtl);
  });

  testWidgets('قائمة فارغة تعرض حالة «لا توجد عمارات» وزر إضافة', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(const []));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.buildingsEmpty), findsOneWidget);
    expect(find.text(AppStrings.addBuilding), findsOneWidget);
  });

  testWidgets('قائمة العمارات تعرض الاسم وعدد الطوابق بصيغة عربية', (
    tester,
  ) async {
    await tester.pumpWidget(
      appWith([
        Building(
          id: 'b1',
          name: 'عمارة الشمال',
          floorsCount: 3,
          createdAt: DateTime(2026, 11, 1),
        ),
      ]),
    );
    await tester.pumpAndSettle();

    // الاسم يظهر في الشريط الجانبي وفي عنوان المجسّم معاً.
    expect(find.text('عمارة الشمال'), findsWidgets);
    expect(find.textContaining('3 طوابق'), findsWidgets);
  });
}

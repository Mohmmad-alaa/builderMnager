import 'package:build_reports/core/error/app_failure.dart';
import 'package:build_reports/features/buildings/domain/entities/building.dart';
import 'package:build_reports/features/buildings/domain/repositories/buildings_repository.dart';
import 'package:build_reports/features/buildings/presentation/providers/buildings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// مستودع وهمي: يتحقق أن الـ Providers تقرأ من العقد لا من Supabase مباشرة.
class _FakeBuildingsRepository implements BuildingsRepository {
  _FakeBuildingsRepository({this.fail = false});

  final bool fail;

  @override
  Future<List<Building>> fetchBuildings() async {
    if (fail) {
      throw const AppFailure('تعذّر التحميل');
    }
    return [
      Building(
        id: 'b1',
        name: 'عمارة الشمال',
        floorsCount: 4,
        createdAt: DateTime(2026, 11, 1),
      ),
    ];
  }

  @override
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
    int basementsCount = 0,
  }) async => throw UnimplementedError();
}

void main() {
  test('buildingsProvider يعيد العمارات من المستودع', () async {
    final container = ProviderContainer(
      overrides: [
        buildingsRepositoryProvider.overrideWithValue(_FakeBuildingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    // نُبقي الـ provider حياً (autoDispose) حتى يكتمل الطلب.
    final subscription = container.listen(buildingsProvider, (previous, next) {});
    addTearDown(subscription.close);

    final buildings = await container.read(buildingsProvider.future);

    expect(buildings, hasLength(1));
    expect(buildings.single.name, 'عمارة الشمال');
    expect(buildings.single.floorsCount, 4);
  });

  test('الخطأ يصل للواجهة كـ AppFailure برسالة عربية', () async {
    final container = ProviderContainer(
      overrides: [
        buildingsRepositoryProvider.overrideWithValue(
          _FakeBuildingsRepository(fail: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(buildingsProvider, (previous, next) {});
    addTearDown(subscription.close);

    await expectLater(
      container.read(buildingsProvider.future),
      throwsA(isA<AppFailure>()),
    );
  });
}

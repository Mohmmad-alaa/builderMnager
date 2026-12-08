import 'package:build_reports/core/constants/app_strings.dart';
import 'package:build_reports/core/utils/month_range.dart';
import 'package:build_reports/features/floors/domain/entities/floor.dart';
import 'package:build_reports/features/reports/domain/entities/daily_report.dart';
import 'package:build_reports/features/reports/domain/entities/report_input.dart';
import 'package:build_reports/features/reports/domain/repositories/reports_repository.dart';
import 'package:build_reports/features/reports/presentation/providers/reports_providers.dart';
import 'package:build_reports/features/reports/presentation/screens/daily_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// يسجّل عدد مرات الحفظ ويعيد تقريراً وهمياً.
class _RecordingReportsRepository implements ReportsRepository {
  int saveCalls = 0;

  @override
  Future<DailyReport> saveReport(ReportInput input) async {
    saveCalls++;
    return DailyReport(
      id: 'r1',
      floorId: input.floorId,
      reportDate: input.date,
      workDone: input.workDone,
      progressPercent: input.progressPercent,
      workersCount: input.workersTotal,
    );
  }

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
}

const _floor = Floor(id: 'f0', buildingId: 'b1', number: 0);

Widget _host(_RecordingReportsRepository repository) {
  return ProviderScope(
    overrides: [reportsRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => DailyReportScreen(
                    floor: _floor,
                    date: DateTime(2026, 11, 12),
                  ),
                ),
              ),
              child: const Text('فتح'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

  testWidgets('نموذج التقرير مرئي وليس مسحوقاً بشريط الحفظ', (tester) async {
    final repository = _RecordingReportsRepository();

    await tester.pumpWidget(_host(repository));
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();

    // حماية من خطأ تخطيط: Center في شريط الحفظ كان يمدّده لكامل الشاشة
    // فيصبح ارتفاع النموذج صفراً.
    expect(tester.getSize(find.byType(ListView)).height, greaterThan(200));
    expect(find.text(AppStrings.workDone), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
  });

  testWidgets('الحفظ بلا «أعمال منفذة» يُظهر تنبيهاً ولا يحفظ', (tester) async {
    final repository = _RecordingReportsRepository();

    await tester.pumpWidget(_host(repository));
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.fillRequiredFields), findsOneWidget);
    expect(repository.saveCalls, 0);
  });

  testWidgets('بعد كتابة الأعمال يُحفظ التقرير ويُغلق', (tester) async {
    final repository = _RecordingReportsRepository();

    await tester.pumpWidget(_host(repository));
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'صبّة سقف الطابق الأرضي',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, 1);
    // عاد إلى الشاشة السابقة.
    expect(find.byType(DailyReportScreen), findsNothing);
    expect(find.text('فتح'), findsOneWidget);
  });
}

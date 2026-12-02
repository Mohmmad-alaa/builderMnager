import 'package:build_reports/core/utils/month_range.dart';
import 'package:build_reports/features/reports/data/models/daily_report_model.dart';
import 'package:build_reports/features/reports/domain/entities/trade.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

  group('MonthRange', () {
    test('يحسب أول وآخر يوم في الشهر', () {
      final month = MonthRange(DateTime(2026, 11, 29, 15, 30));

      expect(month.start, DateTime(2026, 11));
      expect(month.end, DateTime(2026, 11, 30));
      expect(month.days.length, 30);
      expect(month.days.first, DateTime(2026, 11, 1));
      expect(month.days.last, DateTime(2026, 11, 30));
    });

    test('يتعامل مع فبراير في سنة كبيسة', () {
      expect(MonthRange(DateTime(2028, 2, 10)).days.length, 29);
      expect(MonthRange(DateTime(2026, 2, 10)).days.length, 28);
    });

    test('ينتقل بين الشهور عبر حدود السنة', () {
      final december = MonthRange(DateTime(2026, 12, 5));

      expect(december.next.start, DateTime(2027, 1));
      expect(december.previous.start, DateTime(2026, 11));
    });

    test('التسمية العربية والمساواة', () {
      final month = MonthRange(DateTime(2026, 11, 1));

      expect(month.label, 'نوفمبر 2026');
      expect(month, MonthRange(DateTime(2026, 11, 20)));
      expect(month.contains(DateTime(2026, 11, 30)), isTrue);
      expect(month.contains(DateTime(2026, 12, 1)), isFalse);
    });
  });

  group('DailyReportModel', () {
    test('يقرأ التقرير مع العمال والصور', () {
      final report = DailyReportModel.fromJson({
        'id': 'r1',
        'floor_id': 'f1',
        'report_date': '2026-11-12',
        'work_done': 'صبّة سقف',
        'progress_percent': 60,
        'workers_count': 5,
        'notes': 'تمهيد جاهز',
        'updated_at': '2026-11-12T18:00:00+00:00',
        'report_workers': [
          {'trade': 'assistant', 'count': 2},
          {'trade': 'builder', 'count': 3},
        ],
        'report_photos': [
          {'id': 'p1', 'url': '/local/photo1.jpg'},
        ],
      });

      expect(report.reportDate, DateTime(2026, 11, 12));
      expect(report.progressPercent, 60);
      expect(report.workersCount, 5);
      expect(report.workersByTrade[Trade.builder], 3);
      expect(report.workersByTrade[Trade.assistant], 2);
      // الترتيب ثابت حسب ترتيب enum لا حسب ترتيب وصول الصفوف.
      expect(report.workers.first.trade, Trade.builder);
      expect(report.photos.single.path, '/local/photo1.jpg');
    });

    test('يتحمّل غياب العمال والصور والملاحظات', () {
      final report = DailyReportModel.fromJson({
        'id': 'r2',
        'floor_id': 'f1',
        'report_date': '2026-11-13',
        'work_done': '',
        'progress_percent': 0,
        'workers_count': 0,
      });

      expect(report.workers, isEmpty);
      expect(report.photos, isEmpty);
      expect(report.notes, isNull);
      expect(report.updatedAt, isNull);
    });

    test('المهنة غير المعروفة تصبح «أخرى»', () {
      expect(Trade.fromDb('plumber'), Trade.other);
      expect(Trade.fromDb('builder'), Trade.builder);
    });
  });
}

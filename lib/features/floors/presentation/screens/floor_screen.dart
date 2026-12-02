import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/month_range.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../reports/domain/entities/daily_report.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../../reports/presentation/screens/daily_report_screen.dart';
import '../../domain/entities/floor.dart';
import '../providers/floors_providers.dart';
import '../widgets/day_report_tile.dart';
import '../widgets/month_summary_card.dart';

/// شاشة الطابق: ملخص الشهر + كل أيام الشهر.
class FloorScreen extends ConsumerWidget {
  const FloorScreen({
    super.key,
    required this.floor,
    required this.buildingName,
    required this.month,
  });

  final Floor floor;
  final String buildingName;
  final MonthRange month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reportsAsync = ref.watch(
      floorMonthReportsProvider((floorId: floor.id, month: month)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              floor.number == 0
                  ? AppStrings.groundFloor
                  : AppStrings.floorNumber(floor.number),
            ),
            Text(
              buildingName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: AsyncView<List<DailyReport>>(
        value: reportsAsync,
        onRetry: () => ref.invalidate(
          floorMonthReportsProvider((floorId: floor.id, month: month)),
        ),
        builder: (context, reports) {
          final byDate = <DateTime, DailyReport>{
            for (final report in reports) report.reportDate.dateOnly: report,
          };
          final days = month.days.reversed.toList();
          final totals = _MonthTotals.from(reports);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: MonthSummaryCard(
                  month: month,
                  avgProgress: totals.avgProgress,
                  workDays: totals.workDays,
                  totalWorkers: totals.totalWorkers,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Row(
                  children: [
                    Text(
                      AppStrings.dailyReports,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${reports.length})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: days.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final report = byDate[day.dateOnly];

                    return DayReportTile(
                      day: day,
                      report: report,
                      onTap: () => _openReport(
                        context,
                        ref,
                        day: day,
                        existing: report,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openReport(
    BuildContext context,
    WidgetRef ref, {
    required DateTime day,
    DailyReport? existing,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DailyReportScreen(
          floor: floor,
          date: day,
          existing: existing,
        ),
      ),
    );

    if (changed != true) return;

    // نُحدّث القائمة وملخصات المجسّم معاً بعد أي حفظ أو حذف.
    ref.invalidate(
      floorMonthReportsProvider((floorId: floor.id, month: month)),
    );
    ref.invalidate(
      floorSummariesProvider((buildingId: floor.buildingId, month: month)),
    );
  }
}

/// إجماليات الشهر محسوبة من التقارير المحمّلة نفسها،
/// بنفس حساب الـ View (متوسط مُقرَّب).
class _MonthTotals {
  const _MonthTotals({
    required this.avgProgress,
    required this.workDays,
    required this.totalWorkers,
  });

  factory _MonthTotals.from(List<DailyReport> reports) {
    if (reports.isEmpty) {
      return const _MonthTotals(
        avgProgress: 0,
        workDays: 0,
        totalWorkers: 0,
      );
    }

    final progressSum = reports.fold<int>(
      0,
      (total, report) => total + report.progressPercent,
    );
    final workersSum = reports.fold<int>(
      0,
      (total, report) => total + report.workersCount,
    );

    return _MonthTotals(
      avgProgress: (progressSum / reports.length).round(),
      workDays: reports.length,
      totalWorkers: workersSum,
    );
  }

  final int avgProgress;
  final int workDays;
  final int totalWorkers;
}

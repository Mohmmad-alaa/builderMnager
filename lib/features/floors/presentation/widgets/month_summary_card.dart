import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/month_range.dart';

/// بطاقة ملخص الشهر لطابق: متوسط الإنجاز، أيام العمل، مجموع العمال.
class MonthSummaryCard extends StatelessWidget {
  const MonthSummaryCard({
    super.key,
    required this.month,
    required this.avgProgress,
    required this.workDays,
    required this.totalWorkers,
  });

  final MonthRange month;
  final int avgProgress;
  final int workDays;
  final int totalWorkers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(AppStrings.monthlySummary, style: theme.textTheme.titleMedium),
                const Spacer(),
                Text(
                  month.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: '$avgProgress%',
                    label: AppStrings.progress,
                    valueColor: AppColors.progressColor(avgProgress),
                    emphasize: true,
                  ),
                ),
                const _VerticalDivider(),
                Expanded(
                  child: _Stat(
                    value: '$workDays',
                    label: AppStrings.workDays,
                  ),
                ),
                const _VerticalDivider(),
                Expanded(
                  child: _Stat(
                    value: '$totalWorkers',
                    label: AppStrings.totalWorkers,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.valueColor,
    this.emphasize = false,
  });

  final String value;
  final String label;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          value,
          style:
              (emphasize
                      ? theme.textTheme.headlineSmall
                      : theme.textTheme.titleLarge)
                  ?.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w800,
                  ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppColors.border,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../../floors/domain/entities/floor_monthly_summary.dart';

/// طابق واحد في مجسّم العمارة: لونه من نسبة الإنجاز الشهرية،
/// وعليه ملخص الشهر، وهو قابل للضغط.
class FloorMassingTile extends StatelessWidget {
  const FloorMassingTile({
    super.key,
    required this.floor,
    required this.summary,
    required this.onTap,
  });

  final Floor floor;
  final FloorMonthlySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = summary.avgProgress;
    final isBasement = floor.number < 0;

    // الأقبية أغمق قليلاً لتبدو تحت منسوب الأرض.
    final base = AppColors.progressColor(percent);
    final background = isBasement
        ? Color.alphaBlend(Colors.black.withValues(alpha: 0.16), base)
        : base;
    final foreground = AppColors.onProgressColor(percent);
    final subtle = foreground.withValues(alpha: 0.78);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${floor.number}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.floorLabel(floor.number),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.hasWork
                          ? '${AppStrings.daysLabel(summary.workDays)}'
                                ' · ${AppStrings.workersLabel(summary.totalWorkers)}'
                          : AppStrings.noWork,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                summary.hasWork ? '$percent%' : '—',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: subtle),
            ],
          ),
        ),
      ),
    );
  }
}

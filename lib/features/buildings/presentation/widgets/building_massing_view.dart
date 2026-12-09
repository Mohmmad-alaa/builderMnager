import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/month_range.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/month_selector.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../../floors/domain/entities/floor_monthly_summary.dart';
import '../../../floors/presentation/providers/floors_providers.dart';
import '../../../floors/presentation/screens/floor_screen.dart';
import '../../../floors/presentation/widgets/floor_massing_tile.dart';
import '../../domain/entities/building.dart';
import '../providers/building_month_provider.dart';

/// مجسّم العمارة كجزء قابل للتضمين في المساحة الرئيسية (بلا Scaffold).
class BuildingMassingView extends ConsumerWidget {
  const BuildingMassingView({super.key, required this.building});

  final Building building;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(buildingMonthProvider);
    final floorsAsync = ref.watch(buildingFloorsProvider(building.id));
    final summariesAsync = ref.watch(
      floorSummariesProvider((buildingId: building.id, month: month)),
    );

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(building.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            [
              AppStrings.floorsLabel(building.floorsCount),
              if (building.basementsCount > 0)
                '${building.basementsCount} تحت الأرض',
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          MonthSelector(
              month: month,
              onPrevious: () =>
                  ref.read(buildingMonthProvider.notifier).previous(),
              onNext: () => ref.read(buildingMonthProvider.notifier).next(),
            ),
          const SizedBox(height: 10),
          const _ProgressLegend(),
          if (summariesAsync.isLoading) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (summariesAsync.hasError) ...[
            const SizedBox(height: 10),
            _InlineError(
              message: messageOf(summariesAsync.error!),
              onRetry: () => ref.invalidate(
                floorSummariesProvider((buildingId: building.id, month: month)),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: AsyncView<List<Floor>>(
              value: floorsAsync,
              onRetry: () =>
                  ref.invalidate(buildingFloorsProvider(building.id)),
              builder: (context, floors) {
                if (floors.isEmpty) {
                  return const AppEmptyView(
                    icon: Icons.layers_clear_outlined,
                    title: AppStrings.noFloors,
                  );
                }

                // عند فشل الملخصات نعرض الطوابق رمادية بدل حجب الشاشة.
                final summaries =
                    summariesAsync.value ??
                    const <String, FloorMonthlySummary>{};

                return _FloorsStack(
                  floors: floors,
                  summaries: summaries,
                  month: month,
                  buildingName: building.name,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// الطوابق مرصوصة من الأعلى (آخر طابق) إلى الأسفل (الأرضي).
class _FloorsStack extends StatelessWidget {
  const _FloorsStack({
    required this.floors,
    required this.summaries,
    required this.month,
    required this.buildingName,
  });

  final List<Floor> floors;
  final Map<String, FloorMonthlySummary> summaries;
  final MonthRange month;
  final String buildingName;

  @override
  Widget build(BuildContext context) {
    const spacing = 6.0;
    const minTileHeight = 74.0;
    const groundLineHeight = 20.0;

    final ordered = floors.reversed.toList();
    final hasBasements = ordered.any((floor) => floor.number < 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gaps = ordered.length - 1 + (hasBasements ? 1 : 0);
        final available =
            constraints.maxHeight - spacing * gaps - (hasBasements ? groundLineHeight : 0);
        final tileHeight = math.max(minTileHeight, available / ordered.length);

        return SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var index = 0; index < ordered.length; index++) ...[
                  if (index > 0) const SizedBox(height: spacing),
                  SizedBox(
                    height: tileHeight,
                    child: FloorMassingTile(
                      floor: ordered[index],
                      summary:
                          summaries[ordered[index].id] ??
                          FloorMonthlySummary.empty(
                            ordered[index].id,
                            ordered[index].number,
                          ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FloorScreen(
                            floor: ordered[index],
                            buildingName: buildingName,
                            month: month,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // خط منسوب الأرض: يفصل ما فوق الأرض عن الأقبية.
                  if (ordered[index].number == 0 &&
                      index < ordered.length - 1 &&
                      ordered[index + 1].number < 0) ...[
                    const SizedBox(height: spacing),
                    const SizedBox(
                      height: groundLineHeight,
                      child: _GroundLine(),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// فاصل «منسوب الأرض» بين الطابق الأرضي وأول قبو.
class _GroundLine extends StatelessWidget {
  const _GroundLine();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55);

    return Row(
      children: [
        Expanded(child: Container(height: 1.5, color: color)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Icon(Icons.vertical_align_center_rounded, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                AppStrings.groundLine,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
        Expanded(child: Container(height: 1.5, color: color)),
      ],
    );
  }
}

/// مفتاح الألوان: من الرمادي (لا يوجد عمل) إلى الأخضر الغامق (إنجاز عالٍ).
class _ProgressLegend extends StatelessWidget {
  const _ProgressLegend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      children: [
        Text(AppStrings.noWork, style: style),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  AppColors.progressNone,
                  AppColors.progressLight,
                  AppColors.progressDark,
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(AppStrings.highProgress, style: style),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.danger,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }
}

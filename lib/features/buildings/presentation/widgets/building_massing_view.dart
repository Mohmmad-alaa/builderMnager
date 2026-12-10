import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/month_selector.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../../floors/domain/entities/floor_monthly_summary.dart';
import '../../../floors/presentation/providers/floors_providers.dart';
import '../../../floors/presentation/screens/floor_screen.dart';
import '../../../floors/presentation/widgets/isometric_building.dart';
import '../../domain/entities/building.dart';
import '../providers/building_month_provider.dart';

/// مجسّم العمارة كجزء قابل للتضمين في المساحة الرئيسية (بلا Scaffold).
class BuildingMassingView extends ConsumerWidget {
  const BuildingMassingView({super.key, required this.building});

  final Building building;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final month = ref.watch(buildingMonthProvider);
    final floorsAsync = ref.watch(buildingFloorsProvider(building.id));
    final summariesAsync = ref.watch(
      floorSummariesProvider((buildingId: building.id, month: month)),
    );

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

                return IsometricBuilding(
                  floors: floors,
                  summaries: summaries,
                  onFloorTap: (floor) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FloorScreen(
                        floor: floor,
                        buildingName: building.name,
                        month: month,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const _ApartmentsNote(),
        ],
      ),
    );
  }
}

/// ملاحظة توضّح أن الطابق قد يضم أكثر من شقة، فالنسبة متوسط.
class _ApartmentsNote extends StatelessWidget {
  const _ApartmentsNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(Icons.info_outline_rounded, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            AppStrings.floorMayHaveApartments,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: color,
            ),
          ),
        ),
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

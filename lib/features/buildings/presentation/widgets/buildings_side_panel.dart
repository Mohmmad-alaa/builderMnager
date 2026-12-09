import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/async_view.dart';
import '../../domain/entities/building.dart';
import '../providers/buildings_providers.dart';

/// الشريط الجانبي: قائمة العمارات + زر إضافة.
class BuildingsSidePanel extends ConsumerWidget {
  const BuildingsSidePanel({
    super.key,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
  });

  final String? selectedId;
  final ValueChanged<Building> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final buildings = ref.watch(buildingsProvider);

    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.buildingsTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: onAdd,
                  tooltip: AppStrings.addBuilding,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: AsyncView<List<Building>>(
              value: buildings,
              onRetry: () => ref.invalidate(buildingsProvider),
              builder: (context, list) {
                if (list.isEmpty) {
                  return const AppEmptyView(
                    icon: Icons.apartment_outlined,
                    title: AppStrings.noBuildingsInPanel,
                    hint: AppStrings.buildingsEmptyHint,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final building = list[index];
                    return _BuildingTile(
                      building: building,
                      selected: building.id == selectedId,
                      onTap: () => onSelect(building),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildingTile extends StatelessWidget {
  const _BuildingTile({
    required this.building,
    required this.selected,
    required this.onTap,
  });

  final Building building;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final background = selected
        ? theme.colorScheme.primaryContainer
        : Colors.transparent;
    final foreground = selected
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                building.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  AppStrings.floorsLabel(building.floorsCount),
                  if (building.basementsCount > 0)
                    '${building.basementsCount} تحت الأرض',
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: selected
                      ? theme.colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.75,
                        )
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../buildings/domain/entities/building.dart';
import '../../../buildings/presentation/providers/buildings_providers.dart';
import '../../../buildings/presentation/screens/add_building_screen.dart';
import '../../../buildings/presentation/widgets/building_massing_view.dart';
import '../../../buildings/presentation/widgets/buildings_side_panel.dart';

/// الشاشة الرئيسية: قائمة العمارات جانبياً + مجسّم العمارة المختارة.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final buildingsAsync = ref.watch(buildingsProvider);
    final buildings = buildingsAsync.value ?? const <Building>[];

    // الاختيار يتبع القائمة: إن حُذفت العمارة أو لم يُختر شيء نأخذ الأولى.
    Building? selected;
    for (final building in buildings) {
      if (building.id == _selectedId) {
        selected = building;
        break;
      }
    }
    selected ??= buildings.isEmpty ? null : buildings.first;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = constraints.maxWidth >= 900
                ? 320.0
                : (constraints.maxWidth >= 640 ? 260.0 : 210.0);

            return Row(
              children: [
                SizedBox(
                  width: panelWidth,
                  child: BuildingsSidePanel(
                    selectedId: selected?.id,
                    onSelect: (building) =>
                        setState(() => _selectedId = building.id),
                    onAdd: _openAddBuilding,
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(
                  child: _MainArea(
                    buildingsAsync: buildingsAsync,
                    selected: selected,
                    onAdd: _openAddBuilding,
                    onRetry: () => ref.invalidate(buildingsProvider),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openAddBuilding() async {
    final created = await Navigator.of(context).push<Building>(
      MaterialPageRoute<Building>(builder: (_) => const AddBuildingScreen()),
    );

    if (created != null && mounted) {
      setState(() => _selectedId = created.id);
    }
  }
}

class _MainArea extends StatelessWidget {
  const _MainArea({
    required this.buildingsAsync,
    required this.selected,
    required this.onAdd,
    required this.onRetry,
  });

  final AsyncValue<List<Building>> buildingsAsync;
  final Building? selected;
  final VoidCallback onAdd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (buildingsAsync.isLoading && !buildingsAsync.hasValue) {
      return const AppLoading();
    }

    if (buildingsAsync.hasError && !buildingsAsync.hasValue) {
      return AppErrorView(
        message: messageOf(buildingsAsync.error!),
        onRetry: onRetry,
      );
    }

    if (selected == null) {
      return AppEmptyView(
        icon: Icons.apartment_outlined,
        title: AppStrings.buildingsEmpty,
        hint: AppStrings.buildingsEmptyHint,
        actionLabel: AppStrings.addBuilding,
        onAction: onAdd,
      );
    }

    return BuildingMassingView(building: selected!);
  }
}

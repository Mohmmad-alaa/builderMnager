import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/unsynced_badge.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/building.dart';
import '../providers/buildings_providers.dart';
import '../widgets/building_card.dart';
import 'add_building_screen.dart';
import 'building_massing_screen.dart';

/// الشاشة الأولى: العمارات المضافة.
class BuildingsListScreen extends ConsumerWidget {
  const BuildingsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildings = ref.watch(buildingsProvider);

    // فشل المزامنة لا يمنع العمل، لكن نُبلّغ عنه مرة واحدة.
    ref.listen(syncControllerProvider.select((state) => state.error), (
      previous,
      next,
    ) {
      if (next != null && next != previous) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next)));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.buildingsTitle),
        actions: [
          const _SyncAction(),
          const UnsyncedBadge(),
          IconButton(
            tooltip: AppStrings.logout,
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AsyncView<List<Building>>(
        value: buildings,
        onRetry: () => ref.invalidate(buildingsProvider),
        builder: (context, list) {
          if (list.isEmpty) {
            return AppEmptyView(
              icon: Icons.apartment_outlined,
              title: AppStrings.buildingsEmpty,
              hint: AppStrings.buildingsEmptyHint,
              actionLabel: AppStrings.addBuilding,
              onAction: () => _openAddBuilding(context),
            );
          }
          return _BuildingsGrid(buildings: list);
        },
      ),
      floatingActionButton: buildings.value?.isNotEmpty ?? false
          ? FloatingActionButton.extended(
              onPressed: () => _openAddBuilding(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppStrings.addBuilding),
            )
          : null,
    );
  }

  void _openAddBuilding(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddBuildingScreen()),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.logoutQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }
}

/// زر المزامنة اليدوية، ويتحول إلى مؤشر أثناء العمل.
class _SyncAction extends ConsumerWidget {
  const _SyncAction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);

    if (syncState.isRunning) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return IconButton(
      tooltip: AppStrings.syncNow,
      onPressed: () => ref.read(syncControllerProvider.notifier).run(),
      icon: const Icon(Icons.sync_rounded),
    );
  }
}

class _BuildingsGrid extends StatelessWidget {
  const _BuildingsGrid({required this.buildings});

  final List<Building> buildings;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 960
            ? 3
            : (constraints.maxWidth >= 640 ? 2 : 1);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 92,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: buildings.length,
          itemBuilder: (context, index) {
            final building = buildings[index];
            return BuildingCard(
              building: building,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BuildingMassingScreen(building: building),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

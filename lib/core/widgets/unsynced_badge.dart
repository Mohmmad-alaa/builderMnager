import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/reports/presentation/providers/reports_providers.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';

/// مؤشر عدد التقارير غير المزامنة. لا يظهر شيئاً عندما يكون العدد صفراً.
class UnsyncedBadge extends ConsumerWidget {
  const UnsyncedBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(pendingSyncCountProvider).value ?? 0;
    if (count <= 0) return const SizedBox.shrink();

    return Tooltip(
      message: '$count ${AppStrings.unsynced}',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.unsynced.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.unsynced),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 16,
              color: AppColors.unsynced,
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: const TextStyle(
                color: AppColors.unsynced,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

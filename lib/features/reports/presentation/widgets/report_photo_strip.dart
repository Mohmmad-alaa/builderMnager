import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// شريط الصور: معاينات أفقية + زر إضافة صورة.
class ReportPhotoStrip extends StatelessWidget {
  const ReportPhotoStrip({
    super.key,
    required this.paths,
    required this.onAdd,
    required this.onRemove,
    this.isBusy = false,
  });

  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final bool isBusy;

  static const double _size = 92;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _AddTile(onTap: isBusy ? null : onAdd, isBusy: isBusy);
          }

          final photoIndex = index - 1;
          return _PhotoTile(
            path: paths[photoIndex],
            onRemove: () => onRemove(photoIndex),
          );
        },
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap, required this.isBusy});

  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: ReportPhotoStrip._size,
      height: ReportPhotoStrip._size,
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: isBusy
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.addPhoto,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ReportPhotoStrip._size,
      height: ReportPhotoStrip._size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(path),
              fit: BoxFit.cover,
              // الملف قد يكون محذوفاً من الجهاز؛ نعرض بديلاً بدل الانهيار.
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.background,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.border,
                ),
              ),
            ),
            PositionedDirectional(
              top: 2,
              end: 2,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.white,
                      semanticLabel: AppStrings.removePhoto,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

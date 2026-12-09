import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/month_range.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../../floors/domain/entities/floor_monthly_summary.dart';

/// مخطط العمارة (مسقط واجهي): طوابق مرسومة بخطوط رفيعة ونوافذ،
/// فوقها السطح، وتحتها منسوب الأرض ثم الأقبية بخلفية مخطّطة.
///
/// يبقى اللون دالّاً على نسبة الإنجاز: تظليل خفيف للطابق + شريط تقدّم
/// + النسبة الرقمية.
class BuildingElevation extends StatelessWidget {
  const BuildingElevation({
    super.key,
    required this.floors,
    required this.summaries,
    required this.month,
    required this.buildingName,
    required this.onFloorTap,
  });

  /// مرتبة تنازلياً (آخر طابق أولاً).
  final List<Floor> floors;
  final Map<String, FloorMonthlySummary> summaries;
  final MonthRange month;
  final String buildingName;
  final ValueChanged<Floor> onFloorTap;

  @override
  Widget build(BuildContext context) {
    const spacing = 5.0;
    const minBandHeight = 56.0;
    const roofHeight = 14.0;
    const groundHeight = 26.0;

    final theme = Theme.of(context);
    final above = floors.where((floor) => floor.number >= 0).toList();
    final below = floors.where((floor) => floor.number < 0).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final extras =
            roofHeight + (below.isEmpty ? 0 : groundHeight) + spacing * 2;
        final available = constraints.maxHeight - extras;
        final bandHeight = (available / floors.length).clamp(
          minBandHeight,
          double.infinity,
        );

        return SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Roof(),
                const SizedBox(height: spacing),
                for (final floor in above) ...[
                  _FloorBand(
                    floor: floor,
                    summary: _summaryFor(floor),
                    height: bandHeight,
                    onTap: () => onFloorTap(floor),
                  ),
                  const SizedBox(height: spacing),
                ],
                if (below.isNotEmpty) ...[
                  const _GroundLine(),
                  const SizedBox(height: spacing),
                  Container(
                    decoration: const BoxDecoration(color: Color(0xFFF7F7F5)),
                    child: Column(
                      children: [
                        for (var index = 0; index < below.length; index++) ...[
                          if (index > 0) const SizedBox(height: spacing),
                          _FloorBand(
                            floor: below[index],
                            summary: _summaryFor(below[index]),
                            height: bandHeight,
                            underground: true,
                            onTap: () => onFloorTap(below[index]),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                // جدول بيانات المخطط (مثل بلوك العنوان في المخططات الهندسية).
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          buildingName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        month.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  FloorMonthlySummary _summaryFor(Floor floor) =>
      summaries[floor.id] ??
      FloorMonthlySummary.empty(floor.id, floor.number);
}

/// خط السطح: قمتان مائلتان كسقف مسطّح بميل بسيط.
class _Roof extends StatelessWidget {
  const _Roof();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: CustomPaint(painter: _RoofPainter(), size: Size.infinite),
    );
  }
}

class _RoofPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.06, size.height * 0.35)
      ..lineTo(size.width * 0.94, size.height * 0.35)
      ..lineTo(size.width, size.height);

    canvas.drawPath(path, paint);
    // ظل السطح
    final shade = Paint()..color = const Color(0xFFEFEFEC);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.06, 0, size.width * 0.88, size.height * 0.35),
      shade,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// منسوب الأرض: خط سميك مع تظليل الأرض تحته.
class _GroundLine extends StatelessWidget {
  const _GroundLine();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 12,
            child: Container(height: 2, color: theme.colorScheme.onSurface),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SizedBox(
              height: 12,
              child: CustomPaint(painter: _SoilPainter()),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              AppStrings.groundLine,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// تظليل مائل يرمز للتراب تحت منسوب الأرض.
class _SoilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    const step = 9.0;
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// طابق واحد: شارة الرقم، الاسم والملخص، صفّ نوافذ، النسبة، وشريط تقدّم.
class _FloorBand extends StatelessWidget {
  const _FloorBand({
    required this.floor,
    required this.summary,
    required this.height,
    required this.onTap,
    this.underground = false,
  });

  final Floor floor;
  final FloorMonthlySummary summary;
  final double height;
  final VoidCallback onTap;
  final bool underground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = summary.avgProgress;
    final accent = AppColors.progressColor(percent);
    final line = AppColors.border;

    return SizedBox(
      height: height,
      child: Material(
        color: accent.withValues(alpha: summary.hasWork ? 0.16 : 0.04),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: underground ? line.withValues(alpha: 0.9) : line,
                width: 1,
                style: underground ? BorderStyle.solid : BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: line),
                            color: Colors.white,
                          ),
                          child: Text(
                            '${floor.number}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.floorLabel(floor.number),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                summary.hasWork
                                    ? '${AppStrings.daysLabel(summary.workDays)}'
                                          ' · ${AppStrings.workersLabel(summary.totalWorkers)}'
                                    : AppStrings.noWork,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: _WindowRow(
                            color: line,
                            percent: percent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          summary.hasWork ? '$percent%' : '—',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: summary.hasWork
                                ? accent
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // شريط التقدّم أسفل الطابق
                SizedBox(
                  height: 4,
                  child: Row(
                    children: [
                      Expanded(
                        flex: percent.clamp(0, 100),
                        child: Container(color: accent),
                      ),
                      Expanded(
                        flex: 100 - percent.clamp(0, 100),
                        child: Container(color: const Color(0xFFF0F0EC)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// صفّ نوافذ مرسومة بخطوط رفيعة — يزيد عدده مع اتساع المساحة.
class _WindowRow extends StatelessWidget {
  const _WindowRow({required this.color, required this.percent});

  final Color color;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 22).floor().clamp(1, 14);

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < count; index++) ...[
              if (index > 0) const SizedBox(width: 6),
              Container(
                width: 9,
                height: 13,
                decoration: BoxDecoration(
                  border: Border.all(color: color.withValues(alpha: 0.85)),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../../floors/domain/entities/floor_monthly_summary.dart';

/// مجسّم العمارة بمنظور أيزومتري: السطح فوق، والواجهة الأمامية على اليمين،
/// والجانب الأيسر يحمل بطاقة نسبة كل طابق. الأقبية أغمق وتحت منسوب الأرض.
class IsometricBuilding extends StatelessWidget {
  const IsometricBuilding({
    super.key,
    required this.floors,
    required this.summaries,
    required this.onFloorTap,
  });

  /// مرتبة تصاعدياً: الأعمق أولاً ثم الأرضي ثم الطوابق.
  final List<Floor> floors;
  final Map<String, FloorMonthlySummary> summaries;
  final ValueChanged<Floor> onFloorTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = _IsoLayout.compute(size, floors.length);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final index = layout.floorAt(details.localPosition);
                  if (index != null) onFloorTap(floors[index]);
                },
                child: CustomPaint(
                  painter: _IsoPainter(
                    floors: floors,
                    summaries: summaries,
                    layout: layout,
                  ),
                  size: size,
                ),
              ),
            ),
            for (var index = 0; index < floors.length; index++)
              _FloorLabel(
                position: layout.centerOf(index),
                floor: floors[index],
                summary: _summaryFor(floors[index]),
                onTap: () => onFloorTap(floors[index]),
                compact: layout.floorPixels < 30,
              ),
          ],
        );
      },
    );
  }

  FloorMonthlySummary _summaryFor(Floor floor) =>
      summaries[floor.id] ??
      FloorMonthlySummary.empty(floor.id, floor.number);
}

/// هندسة الرسم: إسقاط أيزومتري حقيقي (محور Z للأعلى، والعمق يصعد مع الشاشة).
class _IsoLayout {
  _IsoLayout._({
    required this.scale,
    required this.width,
    required this.depth,
    required this.floorHeight,
    required this.ox,
    required this.oy,
    required this.floorCount,
  });

  static const double _cos30 = 0.8660254037844386;
  static const double _sin30 = 0.5;

  factory _IsoLayout.compute(Size size, int floorCount) {
    const width = 3.4; // عرض الواجهة الأمامية
    const depth = 2.1; // عمق الجانب
    const floorHeight = 0.92;

    final floors = math.max(floorCount, 1);
    final totalHeight = floors * floorHeight;

    final bboxWidth = _cos30 * (width + depth);
    final bboxHeight = totalHeight + _sin30 * (width + depth);

    const padding = 20.0;
    final availableWidth = math.max(size.width - padding * 2, 40.0);
    final availableHeight = math.max(size.height - padding * 2, 40.0);

    final scale = math.min(
      availableWidth / bboxWidth,
      availableHeight / bboxHeight,
    );

    final left = (size.width - bboxWidth * scale) / 2;
    final top = (size.height - bboxHeight * scale) / 2;

    // نقطة الأصل = الزاوية السفلية القريبة (x=0,y=0,z=0).
    final ox = left + _cos30 * depth * scale;
    final oy = top + bboxHeight * scale;

    return _IsoLayout._(
      scale: scale,
      width: width,
      depth: depth,
      floorHeight: floorHeight,
      ox: ox,
      oy: oy,
      floorCount: floors,
    );
  }

  final double scale;
  final double width;
  final double depth;
  final double floorHeight;
  final double ox;
  final double oy;
  final int floorCount;

  double get totalHeight => floorCount * floorHeight;

  /// ارتفاع الطابق بالبكسل.
  double get floorPixels => floorHeight * scale;

  Offset project(double x, double y, double z) => Offset(
    ox + _cos30 * (x - y) * scale,
    oy - _sin30 * (x + y) * scale - z * scale,
  );

  /// مركز الجانب الأيسر للطابق (مكان البطاقة).
  Offset centerOf(int index) =>
      project(0, depth / 2, index * floorHeight + floorHeight / 2);

  /// أي طابق تحت نقطة اللمس (الواجهة أولاً ثم الجانب).
  int? floorAt(Offset point) {
    final u = (point.dx - ox) / scale; // = cos30*(x-y)
    final v = (oy - point.dy) / scale; // = sin30*(x+y)+z

    // الواجهة الأمامية: y = 0
    final xr = u / _cos30;
    final zr = v - _sin30 * xr;
    if (xr >= 0 && xr <= width && zr >= 0 && zr <= totalHeight) {
      return _indexAt(zr);
    }

    // الجانب الأيسر: x = 0
    final yl = -u / _cos30;
    final zl = v - _sin30 * yl;
    if (yl >= 0 && yl <= depth && zl >= 0 && zl <= totalHeight) {
      return _indexAt(zl);
    }

    return null;
  }

  int? _indexAt(double z) {
    if (floorCount == 0) return null;
    final index = (z / floorHeight).floor();
    return index.clamp(0, floorCount - 1);
  }
}

class _IsoPainter extends CustomPainter {
  _IsoPainter({
    required this.floors,
    required this.summaries,
    required this.layout,
  });

  final List<Floor> floors;
  final Map<String, FloorMonthlySummary> summaries;
  final _IsoLayout layout;

  static const Color _line = Color(0xFFA9AFB6);

  @override
  void paint(Canvas canvas, Size size) {
    if (floors.isEmpty) return;

    _paintShadow(canvas);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _line;

    for (var index = 0; index < floors.length; index++) {
      final floor = floors[index];
      final z0 = index * layout.floorHeight;
      final z1 = z0 + layout.floorHeight;

      final base = AppColors.progressColor(_percentOf(floor));
      final isBasement = floor.number < 0;
      final frontColor = isBasement ? _blend(base, Colors.black, 0.30) : base;
      final sideColor = _blend(frontColor, Colors.black, 0.16);

      // الواجهة الأمامية (y = 0).
      final front = Path()
        ..addPolygon([
          layout.project(0, 0, z0),
          layout.project(layout.width, 0, z0),
          layout.project(layout.width, 0, z1),
          layout.project(0, 0, z1),
        ], true);
      canvas.drawPath(front, Paint()..color = frontColor);
      canvas.drawPath(front, linePaint);

      // الجانب الأيسر (x = 0).
      final side = Path()
        ..addPolygon([
          layout.project(0, 0, z0),
          layout.project(0, layout.depth, z0),
          layout.project(0, layout.depth, z1),
          layout.project(0, 0, z1),
        ], true);
      canvas.drawPath(side, Paint()..color = sideColor);
      canvas.drawPath(side, linePaint);

      // شريط السقف (سماكة البلاطة) أعلى كل طابق.
      final slab = Path()
        ..addPolygon([
          layout.project(0, 0, z1 - 0.06),
          layout.project(layout.width, 0, z1 - 0.06),
          layout.project(layout.width, 0, z1),
          layout.project(0, 0, z1),
        ], true);
      canvas.drawPath(slab, Paint()..color = _blend(frontColor, Colors.black, 0.10));

      if (layout.floorPixels > 16) {
        _paintWindows(canvas, z0, z1, frontColor);
      }
    }

    // السطح.
    final roof = Path()
      ..addPolygon([
        layout.project(0, 0, layout.totalHeight),
        layout.project(layout.width, 0, layout.totalHeight),
        layout.project(layout.width, layout.depth, layout.totalHeight),
        layout.project(0, layout.depth, layout.totalHeight),
      ], true);
    canvas.drawPath(
      roof,
      Paint()..color = _blend(Colors.white, const Color(0xFFD8DDE3), 0.55),
    );
    canvas.drawPath(roof, linePaint);

    _paintGround(canvas);
  }

  /// ظل ناعم تحت المبنى يثبّته على الأرض.
  void _paintShadow(Canvas canvas) {
    final base = Path()
      ..addPolygon([
        layout.project(0, 0, 0),
        layout.project(layout.width, 0, 0),
        layout.project(layout.width, layout.depth, 0),
        layout.project(0, layout.depth, 0),
      ], true);
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(
      base,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.10)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10),
    );
    canvas.restore();
  }

  /// نوافذ الواجهة الأمامية.
  void _paintWindows(Canvas canvas, double z0, double z1, Color base) {
    const count = 5;
    const margin = 0.24;
    final span = layout.width - margin * 2;
    final step = span / count;
    final windowColor = _blend(base, Colors.white, 0.60);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = _blend(base, Colors.black, 0.28);

    for (var i = 0; i < count; i++) {
      final x0 = margin + i * step + step * 0.20;
      final x1 = x0 + step * 0.52;
      final wz0 = z0 + layout.floorHeight * 0.30;
      final wz1 = z0 + layout.floorHeight * 0.70;

      final path = Path()
        ..addPolygon([
          layout.project(x0, 0, wz0),
          layout.project(x1, 0, wz0),
          layout.project(x1, 0, wz1),
          layout.project(x0, 0, wz1),
        ], true);

      canvas.drawPath(path, Paint()..color = windowColor);
      canvas.drawPath(path, stroke);
    }
  }

  /// منسوب الأرض: خط على الواجهة والجانب عند نهاية الأقبية.
  void _paintGround(Canvas canvas) {
    final basements = floors.where((floor) => floor.number < 0).length;
    if (basements == 0) return;

    final z = basements * layout.floorHeight;
    final paint = Paint()
      ..color = const Color(0xFF3A3F44)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      layout.project(0, 0, z),
      layout.project(layout.width, 0, z),
      paint,
    );
    canvas.drawLine(
      layout.project(0, 0, z),
      layout.project(0, layout.depth, z),
      paint,
    );

    _paintGroundLabel(canvas, layout.project(0, layout.depth, z));
  }

  /// وسم «منسوب الأرض» أعلى يسار نهاية الخط، خارج حدود المجسّم.
  void _paintGroundLabel(Canvas canvas, Offset anchor) {
    final text = TextPainter(
      text: const TextSpan(
        text: AppStrings.groundLine,
        style: TextStyle(fontSize: 9, height: 1.15, color: Color(0xFF5F6368)),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    const padH = 5.0;
    const padV = 2.0;
    final rect = Rect.fromLTWH(
      anchor.dx - 8 - text.width - padH * 2,
      anchor.dy - 10 - text.height - padV * 2,
      text.width + padH * 2,
      text.height + padV * 2,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));

    canvas.drawRRect(rrect, Paint()..color = Colors.white);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.border,
    );
    text.paint(canvas, Offset(rect.left + padH, rect.top + padV));
  }

  int _percentOf(Floor floor) => summaries[floor.id]?.avgProgress ?? 0;

  Color _blend(Color a, Color b, double t) => Color.lerp(a, b, t) ?? a;

  @override
  bool shouldRepaint(covariant _IsoPainter oldDelegate) =>
      oldDelegate.floors != floors ||
      oldDelegate.summaries != summaries ||
      oldDelegate.layout.scale != layout.scale;
}

/// بطاقة الطابق على جانبه الأيسر: رقم الطابق ثم نسبة إنجازه، تفتحه عند الضغط.
class _FloorLabel extends StatelessWidget {
  const _FloorLabel({
    required this.position,
    required this.floor,
    required this.summary,
    required this.onTap,
    required this.compact,
  });

  final Offset position;
  final Floor floor;
  final FloorMonthlySummary summary;
  final VoidCallback onTap;
  final bool compact;

  /// رقم مختصر يظهر على وجه المبنى: 3، أرضي، ق1…
  String get _shortNumber {
    if (floor.number > 0) return '${floor.number}';
    if (floor.number == 0) return 'أرضي';
    return 'ق${-floor.number}';
  }

  @override
  Widget build(BuildContext context) {
    final percent = summary.avgProgress;
    final background = AppColors.onProgressColor(percent);
    final foreground = AppColors.progressColor(percent);
    final percentText = summary.hasWork ? '$percent%' : null;

    return Positioned(
      left: position.dx,
      top: position.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Tooltip(
          message: percentText == null
              ? '${AppStrings.floorLabel(floor.number)} · ${AppStrings.noWork}'
              : '${AppStrings.floorLabel(floor.number)} · $percentText',
          waitDuration: const Duration(milliseconds: 350),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4 : 6,
                vertical: compact ? 1 : 2,
              ),
              decoration: BoxDecoration(
                color: background.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: foreground.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _shortNumber,
                    style: TextStyle(
                      fontSize: compact ? 9 : 10.5,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      color: foreground,
                    ),
                  ),
                  if (percentText != null) ...[
                    SizedBox(width: compact ? 3 : 4),
                    Text(
                      percentText,
                      style: TextStyle(
                        fontSize: compact ? 8 : 9,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: foreground.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

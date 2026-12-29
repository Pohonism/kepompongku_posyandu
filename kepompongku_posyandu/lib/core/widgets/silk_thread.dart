import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Posisi dan gaya motif benang kepompong pada kartu atau latar.
enum SilkThreadAnchor {
  topRight,
  topLeft,
  bottomRight,
  bottomLeft,
  ambientCanvas,
  logoOrbit,
}

/// Widget dekoratif motif benang kepompong tipis (`1px`, kurva bezier halus,
/// opsional putus-putus) sesuai SVG referensi pada `code.html` dan `DESIGN.md`.
class SilkThread extends StatelessWidget {
  const SilkThread({
    super.key,
    this.anchor = SilkThreadAnchor.topRight,
    this.color = AppColors.primary,
    this.secondaryColor = AppColors.secondaryFixed,
    this.opacity = 0.35,
    this.isDashed = true,
    this.size = const Size(156, 156),
  });

  final SilkThreadAnchor anchor;
  final Color color;
  final Color secondaryColor;
  final double opacity;
  final bool isDashed;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: size,
          painter: ThreadPainter(
            anchor: anchor,
            color: color,
            secondaryColor: secondaryColor,
            opacity: opacity,
            isDashed: isDashed,
          ),
        ),
      ),
    );
  }
}

class ThreadPainter extends CustomPainter {
  const ThreadPainter({
    required this.anchor,
    this.color = AppColors.primary,
    this.secondaryColor = AppColors.secondaryFixed,
    this.opacity = 0.35,
    this.isDashed = true,
  });

  final SilkThreadAnchor anchor;
  final Color color;
  final Color secondaryColor;
  final double opacity;
  final bool isDashed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final primaryPaint = Paint()
      ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final secondaryPaint = Paint()
      ..color = secondaryColor.withValues(
        alpha: (opacity * 0.72).clamp(0.0, 1.0),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final speckPaint = Paint()
      ..color = color.withValues(alpha: (opacity * 1.1).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    switch (anchor) {
      case SilkThreadAnchor.topRight:
        _paintCornerLoops(
          canvas,
          size,
          primaryPaint,
          secondaryPaint,
          speckPaint,
          flipX: false,
          flipY: false,
        );
      case SilkThreadAnchor.topLeft:
        _paintCornerLoops(
          canvas,
          size,
          primaryPaint,
          secondaryPaint,
          speckPaint,
          flipX: true,
          flipY: false,
        );
      case SilkThreadAnchor.bottomRight:
        _paintCornerLoops(
          canvas,
          size,
          primaryPaint,
          secondaryPaint,
          speckPaint,
          flipX: false,
          flipY: true,
        );
      case SilkThreadAnchor.bottomLeft:
        _paintCornerLoops(
          canvas,
          size,
          primaryPaint,
          secondaryPaint,
          speckPaint,
          flipX: true,
          flipY: true,
        );
      case SilkThreadAnchor.ambientCanvas:
        _paintAmbientRibbons(canvas, size, primaryPaint, secondaryPaint);
      case SilkThreadAnchor.logoOrbit:
        _paintLogoOrbit(canvas, size, primaryPaint, secondaryPaint);
    }
  }

  void _paintCornerLoops(
    Canvas canvas,
    Size size,
    Paint primaryPaint,
    Paint secondaryPaint,
    Paint speckPaint, {
    required bool flipX,
    required bool flipY,
  }) {
    canvas.save();
    if (flipX || flipY) {
      canvas.translate(flipX ? size.width : 0, flipY ? size.height : 0);
      canvas.scale(flipX ? -1 : 1, flipY ? -1 : 1);
    }

    final w = size.width;
    final h = size.height;

    // Kurva bezier kepompong organik terinspirasi `M20,180 C80,170 180,140 170,50...`
    final mainCurve = Path()
      ..moveTo(w * 0.12, h * 0.88)
      ..cubicTo(w * 0.44, h * 0.82, w * 0.92, h * 0.68, w * 0.86, h * 0.22)
      ..cubicTo(w * 0.80, -h * 0.08, w * 0.38, h * 0.06, w * 0.30, h * 0.36)
      ..cubicTo(w * 0.22, h * 0.66, w * 0.58, h * 0.94, w * 1.02, h * 0.76);

    final innerRibbon = Path()
      ..moveTo(w * 0.22, h * 0.62)
      ..cubicTo(w * 0.42, h * 0.20, w * 0.78, h * 0.24, w * 0.92, h * 0.48)
      ..cubicTo(w * 1.04, h * 0.68, w * 0.72, h * 0.86, w * 0.52, h * 0.74);

    if (isDashed) {
      _drawDashedPath(canvas, mainCurve, primaryPaint, dash: 3.5, gap: 3.5);
    } else {
      canvas.drawPath(mainCurve, primaryPaint);
    }
    canvas.drawPath(innerRibbon, secondaryPaint);

    canvas.drawCircle(Offset(w * 0.70, h * 0.36), 1.8, speckPaint);
    canvas.drawCircle(Offset(w * 0.42, h * 0.66), 1.3, speckPaint);

    canvas.restore();
  }

  void _paintAmbientRibbons(
    Canvas canvas,
    Size size,
    Paint primaryPaint,
    Paint secondaryPaint,
  ) {
    final w = size.width;
    final h = size.height;

    final ribbonA = Path()
      ..moveTo(-w * 0.1, h * 0.18)
      ..cubicTo(w * 0.24, h * 0.12, w * 0.48, h * 0.28, w * 0.56, h * 0.45)
      ..cubicTo(w * 0.64, h * 0.62, w * 0.30, h * 0.80, w * 0.86, h * 0.92);

    final ribbonB = Path()
      ..moveTo(w * 1.08, h * 0.10)
      ..cubicTo(w * 0.74, h * 0.20, w * 0.42, h * 0.32, w * 0.50, h * 0.50)
      ..cubicTo(w * 0.58, h * 0.68, w * 0.90, h * 0.76, w * 0.96, h * 0.96);

    if (isDashed) {
      _drawDashedPath(canvas, ribbonA, primaryPaint, dash: 4, gap: 3);
    } else {
      canvas.drawPath(ribbonA, primaryPaint);
    }
    canvas.drawPath(ribbonB, secondaryPaint);
  }

  void _paintLogoOrbit(
    Canvas canvas,
    Size size,
    Paint primaryPaint,
    Paint secondaryPaint,
  ) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.785398); // 45 derajat

    final horizontalOval = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.92,
          height: size.height * 0.44,
        ),
      );
    final verticalOval = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.44,
          height: size.height * 0.92,
        ),
      );

    if (isDashed) {
      _drawDashedPath(canvas, horizontalOval, primaryPaint, dash: 3, gap: 3);
    } else {
      canvas.drawPath(horizontalOval, primaryPaint);
    }
    canvas.drawPath(verticalOval, secondaryPaint);
    canvas.restore();
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    // Jalur putus-putus di-cache: `computeMetrics` + `extractPath` mahal bila
    // dihitung ulang pada setiap kartu dan setiap repaint.
    final key = '$dash|$gap|${source.getBounds()}';
    final dashedPath = _dashCache.putIfAbsent(key, () {
      final result = Path();
      for (final PathMetric metric in source.computeMetrics()) {
        double distance = 0;
        while (distance < metric.length) {
          final next = (distance + dash).clamp(0.0, metric.length);
          result.addPath(metric.extractPath(distance, next), Offset.zero);
          distance += dash + gap;
        }
      }
      return result;
    });
    canvas.drawPath(dashedPath, paint);
  }

  static final Map<String, Path> _dashCache = <String, Path>{};

  @override
  bool shouldRepaint(covariant ThreadPainter oldDelegate) {
    return oldDelegate.anchor != anchor ||
        oldDelegate.color != color ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.opacity != opacity ||
        oldDelegate.isDashed != isDashed;
  }
}

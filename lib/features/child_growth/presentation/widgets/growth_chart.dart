import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/growth_models.dart';

/// Grafik Kurva Pertumbuhan WHO (`GrowthChart`) berbasis **`CustomPainter`** murni
/// (bukan library chart eksternal), menampilkan:
/// - Pita hijau area normal WHO (gradient mint transparan + tepi putus-putus)
/// - Garis pertumbuhan putih ber-glow halus
/// - Titik riwayat & titik pemeriksaan terakhir ber-halo tiga lapis
/// - Label sumbu X: `Lahir (0 bln) / 6 bln / 12 bln / 18 bln / 24 bln` (aktif tebal)
class GrowthChart extends StatelessWidget {
  const GrowthChart({
    super.key,
    required this.points,
    required this.whoBand,
    required this.activeAgeMonths,
    this.maxMonthAxis = 24,
  });

  final List<GrowthPoint> points;
  final List<WhoBandPoint> whoBand;
  final int activeAgeMonths;
  final int maxMonthAxis;

  static const List<int> _milestones = [0, 6, 12, 18, 24];

  @override
  Widget build(BuildContext context) {
    final nearestMilestone = _nearestAxisMilestone(activeAgeMonths);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 176,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<String>(
              '${points.length}-${points.isNotEmpty ? points.last.value : 0}',
            ),
            tween: Tween<double>(begin: 0.25, end: 1.0),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return RepaintBoundary(
                child: CustomPaint(
                  painter: _WhoGrowthChartPainter(
                    points: points,
                    whoBand: whoBand,
                    maxMonthAxis: maxMonthAxis,
                    progress: progress,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final month in _milestones)
              Text(
                month == 0 ? 'Lahir (0 bln)' : '$month bln',
                style: AppTypography.caption.copyWith(
                  color: month == nearestMilestone
                      ? AppColors.secondaryFixed
                      : AppColors.onSurfaceVariant,
                  fontWeight: month == nearestMilestone
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
          ],
        ),
      ],
    );
  }

  int _nearestAxisMilestone(int age) {
    int closest = 0;
    int bestDiff = 999;
    for (final m in _milestones) {
      final diff = (age - m).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        closest = m;
      }
    }
    return closest;
  }
}

class _WhoGrowthChartPainter extends CustomPainter {
  const _WhoGrowthChartPainter({
    required this.points,
    required this.whoBand,
    required this.maxMonthAxis,
    required this.progress,
  });

  final List<GrowthPoint> points;
  final List<WhoBandPoint> whoBand;
  final int maxMonthAxis;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const padTop = 14.0;
    const padBottom = 10.0;
    const padHorizontal = 8.0;
    final chartWidth = math.max(1.0, size.width - (padHorizontal * 2));
    final chartHeight = math.max(1.0, size.height - padTop - padBottom);

    // Hitung rentang Y gabungan dari pita WHO & titik pertumbuhan anak
    double minVal = double.infinity;
    double maxVal = -double.infinity;
    for (final b in whoBand) {
      minVal = math.min(minVal, b.min);
      maxVal = math.max(maxVal, b.max);
    }
    for (final p in points) {
      minVal = math.min(minVal, p.value);
      maxVal = math.max(maxVal, p.value);
    }
    if (!minVal.isFinite || !maxVal.isFinite) {
      minVal = 0;
      maxVal = 16;
    }
    final span = math.max(1.0, maxVal - minVal);
    final yMin = minVal - (span * 0.12);
    final yMax = maxVal + (span * 0.12);

    Offset mapPoint(num month, double value) {
      final xRatio = (month / maxMonthAxis).clamp(0.0, 1.0);
      final normalizedY = ((value - yMin) / (yMax - yMin)).clamp(0.0, 1.0);
      final animatedY = normalizedY * progress;
      final dx = padHorizontal + (xRatio * chartWidth);
      final dy = padTop + chartHeight - (animatedY * chartHeight);
      return Offset(dx, dy);
    }

    // 1. Garis bantu horizontal putus-putus halus
    final gridPaint = Paint()
      ..color = AppColors.outlineVariant.withValues(alpha: 0.28)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    for (final ratio in const [0.18, 0.50, 0.82]) {
      final y = padTop + (chartHeight * ratio);
      final linePath = Path()
        ..moveTo(padHorizontal, y)
        ..lineTo(size.width - padHorizontal, y);
      _drawDashed(canvas, linePath, gridPaint, dash: 2.5, gap: 3.5);
    }

    // 2. Pita hijau area normal WHO + garis batas atas & bawah putus-putus
    if (whoBand.length >= 2) {
      final upperPoints = [
        for (final b in whoBand) mapPoint(b.ageMonths, b.max),
      ];
      final lowerPoints = [
        for (final b in whoBand) mapPoint(b.ageMonths, b.min),
      ];

      final upperCurve = _smoothCurve(upperPoints);
      final lowerCurve = _smoothCurve(lowerPoints);
      final reversedLower = _smoothCurve(lowerPoints.reversed.toList());

      final bandPath = Path()..addPath(upperCurve, Offset.zero);
      bandPath.lineTo(lowerPoints.last.dx, lowerPoints.last.dy);
      bandPath.extendWithPath(reversedLower, Offset.zero);
      bandPath.close();

      final bandPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.tertiaryFixed.withValues(alpha: 0.22),
            AppColors.secondary.withValues(alpha: 0.11),
            AppColors.surfaceContainer.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(bandPath, bandPaint);

      final upperEdgePaint = Paint()
        ..color = AppColors.tertiaryFixedDim.withValues(alpha: 0.50)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      final lowerEdgePaint = Paint()
        ..color = AppColors.tertiaryFixedDim.withValues(alpha: 0.34)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      _drawDashed(canvas, upperCurve, upperEdgePaint, dash: 3, gap: 3);
      _drawDashed(canvas, lowerCurve, lowerEdgePaint, dash: 3, gap: 3);
    }

    // 3. Kurva pertumbuhan anak berwarna putih ber-glow + titik data
    if (points.isNotEmpty) {
      final plotted = [for (final p in points) mapPoint(p.ageMonths, p.value)];

      if (plotted.length >= 2) {
        final trajectory = _smoothCurve(plotted);

        final glowPaint = Paint()
          ..color = AppColors.primary.withValues(alpha: 0.55)
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawPath(trajectory, glowPaint);

        final linePaint = Paint()
          ..color = AppColors.primary
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawPath(trajectory, linePaint);
      }

      // Titik-titik riwayat sebelumnya
      final pastDotPaint = Paint()
        ..color = AppColors.secondaryFixed
        ..style = PaintingStyle.fill;

      for (int i = 0; i < plotted.length - 1; i++) {
        canvas.drawCircle(plotted[i], 3.2, pastDotPaint);
      }

      // Titik terakhir aktif dengan halo tiga lapis
      final last = plotted.last;
      canvas.drawCircle(
        last,
        12,
        Paint()..color = AppColors.secondaryFixed.withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        last,
        7,
        Paint()..color = AppColors.secondaryFixed.withValues(alpha: 0.38),
      );
      canvas.drawCircle(last, 4, Paint()..color = AppColors.primary);
    }
  }

  Path _smoothCurve(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 1) return path;

    for (int i = 0; i < pts.length - 1; i++) {
      final current = pts[i];
      final next = pts[i + 1];
      final midX = (current.dx + next.dx) / 2;
      path.cubicTo(midX, current.dy, midX, next.dy, next.dx, next.dy);
    }
    return path;
  }

  void _drawDashed(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final out = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        out.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dash + gap;
      }
    }
    canvas.drawPath(out, paint);
  }

  @override
  bool shouldRepaint(covariant _WhoGrowthChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.whoBand != whoBand ||
        oldDelegate.progress != progress;
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'silk_thread.dart';

/// Latar kanvas atmosferik Layer 0 (`DESIGN.md`):
/// - Gradien vertikal `#1E1F23` -> `#2E3036`
/// - Halo radial lembut lavender/mint
/// - Tekstur chalk grain & bintik starlight ber-seed tetap (opacity sangat rendah)
/// - Pita benang sutra tipis di latar belakang
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.showAmbientThreads = true,
    this.useSafeArea = false,
  });

  final Widget child;
  final bool showAmbientThreads;
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final content = useSafeArea ? SafeArea(child: child) : child;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [AppColors.canvasBase, AppColors.canvasZenith],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Radial atmospheric halos + starlight & chalk grain
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _AtmosphericGrainPainter()),
              ),
            ),
          ),
          if (showAmbientThreads)
            const Positioned.fill(
              child: SilkThread(
                anchor: SilkThreadAnchor.ambientCanvas,
                color: AppColors.primaryFixed,
                secondaryColor: AppColors.secondary,
                opacity: 0.16,
              ),
            ),
          content,
        ],
      ),
    );
  }
}

class _AtmosphericGrainPainter extends CustomPainter {
  const _AtmosphericGrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // 1. Diffused ambient radial halos
    final topHaloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.secondaryContainer.withValues(alpha: 0.22),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.2, size.height * 0.08),
              radius: size.width * 0.65,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.08),
      size.width * 0.65,
      topHaloPaint,
    );

    final midHaloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.tertiaryFixed.withValues(alpha: 0.07),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.85, size.height * 0.42),
              radius: size.width * 0.55,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.42),
      size.width * 0.55,
      midHaloPaint,
    );

    // 2. Fixed-seed chalk grain (~3% opacity)
    final rng = math.Random(20240516);
    final grainPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 110; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final radius = 0.5 + rng.nextDouble() * 0.8;
      canvas.drawCircle(Offset(dx, dy), radius, grainPaint);
    }

    // 3. Subtle starlight specks
    const starPositions = <Offset>[
      Offset(0.14, 0.18),
      Offset(0.82, 0.27),
      Offset(0.22, 0.48),
      Offset(0.88, 0.62),
      Offset(0.30, 0.76),
    ];
    for (int i = 0; i < starPositions.length; i++) {
      final pos = Offset(
        size.width * starPositions[i].dx,
        size.height * starPositions[i].dy,
      );
      final isMint = i == 3;
      final starColor = isMint
          ? AppColors.tertiaryFixed
          : (i.isEven ? AppColors.primary : AppColors.secondaryFixed);

      final glowPaint = Paint()
        ..color = starColor.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(pos, 4, glowPaint);

      final corePaint = Paint()..color = starColor.withValues(alpha: 0.55);
      canvas.drawCircle(pos, i == 3 ? 2.0 : 1.4, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'silk_thread.dart';

/// Emblem logo KepompongKu bercahaya lavender dengan orbit benang kepompong.
///
/// Digunakan di:
/// - Pilih Peran (`size: 96`, `showOrbitEnclosure: true`)
/// - Login Orang Tua (`size: 40`)
/// - Top Bar Orang Tua (`size: 32`)
class KepompongLogo extends StatelessWidget {
  const KepompongLogo({
    super.key,
    this.size = 40,
    this.showOrbitEnclosure = false,
  });

  final double size;
  final bool showOrbitEnclosure;

  @override
  Widget build(BuildContext context) {
    final coreLogo = SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.luminousLavender.withValues(alpha: 0.34),
              blurRadius: size * 0.28,
            ),
          ],
        ),
        child: CustomPaint(painter: _CocoonEmblemPainter()),
      ),
    );

    if (!showOrbitEnclosure) {
      return Semantics(
        image: true,
        label: 'Logo KepompongKu Posyandu',
        child: coreLogo,
      );
    }

    final enclosureSize = size * 1.34;
    return Semantics(
      image: true,
      label: 'Logo KepompongKu Posyandu',
      child: SizedBox(
        width: enclosureSize + 24,
        height: enclosureSize + 24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: enclosureSize + 20,
              height: enclosureSize + 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.24),
                    AppColors.luminousLavender.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Container(
              width: enclosureSize,
              height: enclosureSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.surfaceContainer.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
                border: Border.all(color: AppColors.cocoonBorder),
                boxShadow: const [
                  BoxShadow(color: AppColors.activeCardGlow, blurRadius: 28),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SilkThread(
                    anchor: SilkThreadAnchor.logoOrbit,
                    color: AppColors.primaryFixed,
                    secondaryColor: AppColors.secondary,
                    opacity: 0.55,
                    size: Size(enclosureSize, enclosureSize),
                  ),
                  coreLogo,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CocoonEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Lingkaran dasar kepompong lembut
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.secondaryContainer.withValues(alpha: 0.9),
          AppColors.surfaceContainerHigh,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: w / 2));
    canvas.drawCircle(center, w * 0.46, basePaint);

    // Siluet kepompong bercahaya (oval lembut membungkus tunas)
    final cocoonPath = Path()
      ..moveTo(w * 0.50, h * 0.18)
      ..cubicTo(w * 0.74, h * 0.20, w * 0.76, h * 0.62, w * 0.50, h * 0.82)
      ..cubicTo(w * 0.24, h * 0.62, w * 0.26, h * 0.20, w * 0.50, h * 0.18)
      ..close();

    final cocoonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary,
          AppColors.luminousLavender,
          AppColors.secondary,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(cocoonPath, cocoonPaint);

    // Inti mint hangat (simbol buah hati dalam naungan)
    final sproutPaint = Paint()
      ..color = AppColors.etherealMint
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.54),
        width: w * 0.19,
        height: h * 0.24,
      ),
      sproutPaint,
    );

    // Lilitan benang halus melintasi kepompong
    final wrapPaint = Paint()
      ..color = AppColors.ctaTextDark.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.025).clamp(0.9, 1.8);

    final wrapA = Path()
      ..moveTo(w * 0.31, h * 0.42)
      ..quadraticBezierTo(w * 0.50, h * 0.50, w * 0.69, h * 0.38);
    final wrapB = Path()
      ..moveTo(w * 0.33, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.66, w * 0.67, h * 0.54);
    canvas.drawPath(wrapA, wrapPaint);
    canvas.drawPath(wrapB, wrapPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

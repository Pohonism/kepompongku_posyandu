import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'silk_thread.dart';

/// Emblem logo resmi KepompongKu Posyandu (menggunakan ikon kepompong resmi baru)
/// dengan dukungan lingkaran orbit bercahaya.
///
/// Digunakan secara konsisten di:
/// - Pilih Peran (`size: 96`, `showOrbitEnclosure: true`)
/// - Login Kader Posyandu (`size: 68`)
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

  static const String iconAssetPath = 'assets/images/app_icon.png';

  @override
  Widget build(BuildContext context) {
    final coreLogo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1F1C2F),
        border: Border.all(
          color: AppColors.cocoonBorder,
          width: size >= 60 ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.luminousLavender.withValues(alpha: 0.28),
            blurRadius: size * 0.26,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          iconAssetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, _, _) =>
              CustomPaint(painter: _CocoonFallbackPainter()),
        ),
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

class _CocoonFallbackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    final basePaint = Paint()..color = const Color(0xFF1F1C2F);
    canvas.drawCircle(center, w * 0.5, basePaint);

    final cocoonPath = Path()
      ..moveTo(w * 0.50, h * 0.18)
      ..cubicTo(w * 0.74, h * 0.20, w * 0.76, h * 0.62, w * 0.50, h * 0.82)
      ..cubicTo(w * 0.24, h * 0.62, w * 0.26, h * 0.20, w * 0.50, h * 0.18)
      ..close();

    final cocoonPaint = Paint()..color = AppColors.primary;
    canvas.drawPath(cocoonPath, cocoonPaint);

    final sproutPaint = Paint()..color = AppColors.etherealMint;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.50),
        width: w * 0.19,
        height: h * 0.26,
      ),
      sproutPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

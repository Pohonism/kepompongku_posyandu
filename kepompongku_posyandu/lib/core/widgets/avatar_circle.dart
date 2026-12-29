import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AvatarTone {
  /// Lingkaran putih terang dengan ikon gelap (Top Bar referensi Stitch).
  brightTopBar,

  /// Lingkaran periwinkle/secondary-container berhalo (Akun Kader `"SA"` & Beranda).
  cocoonHalo,
}

/// Lingkaran avatar dengan fallback inisial atau ikon `person` ketika `photoUrl`
/// bernilai `null`. Menjaga target sentuh minimal `48x48dp` bila interaktif.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    this.initials,
    this.photoUrl,
    this.radius = 16,
    this.tone = AvatarTone.brightTopBar,
    this.semanticLabel = AppStrings.semanticsProfile,
    this.onTap,
  });

  final String? initials;
  final String? photoUrl;
  final double radius;
  final AvatarTone tone;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    final isBright = tone == AvatarTone.brightTopBar;

    final circle = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isBright
            ? AppColors.primary
            : AppColors.secondaryContainer.withValues(alpha: 0.75),
        border: isBright
            ? null
            : Border.all(color: AppColors.secondary.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: isBright
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.luminousLavender.withValues(alpha: 0.24),
            blurRadius: isBright ? 12 : 18,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _buildInner(isBright, diameter),
    );

    if (onTap == null) {
      return Semantics(label: semanticLabel, child: circle);
    }

    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Center(child: circle),
        ),
      ),
    );
  }

  Widget _buildInner(bool isBright, double diameter) {
    final trimmed = initials?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      final style = diameter >= 56
          ? AppTypography.headlineMd
          : AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700);
      return Text(
        trimmed.toUpperCase(),
        style: style.copyWith(
          color: isBright ? AppColors.onPrimary : AppColors.primaryFixed,
        ),
      );
    }

    return Icon(
      Symbols.person,
      size: diameter * 0.56,
      color: isBright ? AppColors.onPrimary : AppColors.secondaryFixed,
    );
  }
}

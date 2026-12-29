import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Header bagian (`SectionHeader`) dengan ikon opsional & metadata kanan.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.leadingIcon,
    this.trailingText,
    this.trailingWidget,
  });

  final String title;
  final IconData? leadingIcon;
  final String? trailingText;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: 22, color: AppColors.mutedPeriwinkle),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(child: Text(title, style: AppTypography.headlineSm)),
        if (trailingWidget != null)
          trailingWidget!
        else if (trailingText != null)
          Text(
            trailingText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.mutedPeriwinkle,
            ),
          ),
      ],
    );
  }
}

enum InfoBannerTone { neutral, mint, amber }

/// Kotak informasi hangat (`InfoBanner`) untuk afirmasi pertumbuhan,
/// pengingat WhatsApp H-2, atau rekomendasi rujukan gizi.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.tone = InfoBannerTone.neutral,
  });

  final String title;
  final String message;
  final IconData icon;
  final InfoBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final accentColor = switch (tone) {
      InfoBannerTone.mint => AppColors.etherealMint,
      InfoBannerTone.amber => AppColors.statusDiperiksa,
      InfoBannerTone.neutral => AppColors.mutedPeriwinkle,
    };

    final bgColor = switch (tone) {
      InfoBannerTone.amber => AppColors.statusDiperiksa.withValues(alpha: 0.11),
      InfoBannerTone.mint => AppColors.surfaceContainerHigh.withValues(
        alpha: 0.65,
      ),
      InfoBannerTone.neutral => AppColors.surfaceContainerLowest.withValues(
        alpha: 0.82,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: accentColor.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.18),
              ),
              child: Icon(icon, size: 19, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelMd.copyWith(
                      color: tone == InfoBannerTone.amber
                          ? AppColors.statusDiperiksa
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

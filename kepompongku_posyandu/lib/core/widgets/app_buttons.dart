import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Tombol Utama (`PrimaryPillButton`) dari `DESIGN.md`:
/// - Kapsul penuh, tinggi minimal 48dp
/// - Fill `#E9E7F5`, teks/ikon `#1E1F23` Bold 16sp
/// - Glow luar lembut `0px 4px 16px rgba(233, 231, 245, 0.30)`
class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.leadingInCircleBadge = false,
    this.leadingIconFill = false,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = true,
    this.minHeight = AppSpacing.primaryButtonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool leadingInCircleBadge;
  final bool leadingIconFill;
  final bool isLoading;
  final String? loadingLabel;
  final bool expand;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final effectiveEnabled = onPressed != null && !isLoading;

    final textStyle = AppTypography.labelLg.copyWith(
      color: AppColors.ctaTextDark,
      fontWeight: FontWeight.w700,
    );

    Widget content;
    if (isLoading) {
      content = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.ctaTextDark),
            ),
          ),
          if (loadingLabel != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(loadingLabel!, style: textStyle)),
          ],
        ],
      );
    } else if (leadingInCircleBadge) {
      content = Row(
        children: [
          if (leadingIcon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.ctaTextDark.withValues(alpha: 0.10),
              ),
              child: Icon(
                leadingIcon,
                size: 20,
                fill: leadingIconFill ? 1 : 0,
                color: AppColors.ctaTextDark,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(child: Text(label, style: textStyle)),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 22, color: AppColors.ctaTextDark),
          ],
        ],
      );
    } else {
      content = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(
              leadingIcon,
              size: 20,
              fill: leadingIconFill ? 1 : 0,
              color: AppColors.ctaTextDark,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(label, textAlign: TextAlign.center, style: textStyle),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 20, color: AppColors.ctaTextDark),
          ],
        ],
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: effectiveEnabled || isLoading ? 1.0 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.pillBorder,
          boxShadow: effectiveEnabled
              ? const [
                  BoxShadow(
                    color: AppColors.primaryPillGlow,
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: AppColors.luminousLavender,
          borderRadius: AppRadius.pillBorder,
          child: InkWell(
            borderRadius: AppRadius.pillBorder,
            onTap: effectiveEnabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight < AppSpacing.minTouchTarget
                    ? AppSpacing.minTouchTarget
                    : minHeight,
                minWidth: expand ? double.infinity : AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 12,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol Sekunder (`GhostPillButton`) dari `DESIGN.md`:
/// - Background `rgba(255, 255, 255, 0.08)`
/// - Border `1px solid rgba(255, 255, 255, 0.20)`
/// - Text `#F4F3FA`, tinggi minimal 48dp
class GhostPillButton extends StatelessWidget {
  const GhostPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.leadingIcon,
    this.trailingIcon,
    this.leadingInCircleBadge = false,
    this.leadingIconFill = false,
    this.expand = true,
    this.minHeight = AppSpacing.minTouchTarget,
  });

  final String label;
  final String? subtitle;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool leadingInCircleBadge;
  final bool leadingIconFill;
  final bool expand;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.labelLg.copyWith(
      color: AppColors.textPrimary,
    );

    Widget content;
    if (leadingInCircleBadge || subtitle != null) {
      content = Row(
        children: [
          if (leadingIcon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryContainer.withValues(alpha: 0.55),
              ),
              child: Icon(
                leadingIcon,
                size: 20,
                fill: leadingIconFill ? 1 : 0,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: titleStyle),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 22, color: AppColors.secondaryFixed),
          ],
        ],
      );
    } else {
      content = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(
              leadingIcon,
              size: 19,
              fill: leadingIconFill ? 1 : 0,
              color: AppColors.mutedPeriwinkle,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(label, textAlign: TextAlign.center, style: titleStyle),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 19, color: AppColors.mutedPeriwinkle),
          ],
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.pillBorder,
        onTap: onPressed,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.ghostPillFill,
            borderRadius: AppRadius.pillBorder,
            border: Border.all(color: AppColors.ghostPillBorder),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight < AppSpacing.minTouchTarget
                  ? AppSpacing.minTouchTarget
                  : minHeight,
              minWidth: expand ? double.infinity : AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 10,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol aksi keluar/peringatan lembut (Layar #10 Akun Kader).
class DangerPillButton extends StatelessWidget {
  const DangerPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.pillBorder,
        onTap: onPressed,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.10),
            borderRadius: AppRadius.pillBorder,
            border: Border.all(color: AppColors.error.withValues(alpha: 0.40)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
              minWidth: expand ? double.infinity : AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 12,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    Icon(leadingIcon, size: 20, color: AppColors.error),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol Ikon (`AppIconButton`) dari `DESIGN.md`:
/// - Area sentuh minimal `48x48dp`
/// - Glyph 24dp warna periwinkle (`#B8B5E0`) secara default
/// - Wajib memiliki `semanticLabel` aksesibilitas
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.iconColor = AppColors.mutedPeriwinkle,
    this.backgroundColor,
    this.iconSize = 24,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color iconColor;
  final Color? backgroundColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: backgroundColor ?? Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Center(
                child: Icon(icon, size: iconSize, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

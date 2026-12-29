import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'glow_focus.dart';
import 'silk_thread.dart';

enum CocoonCardTone {
  /// Kaca standar: putih 8–12%, border 1px putih 15% (tanpa blur).
  frosted,

  /// Kartu statistik hero terang (`#E3E1EF`) seperti kartu ukuran terakhir di Beranda.
  luminous,

  /// Permukaan peringatan lembut (`#E8C88A` tint halus) untuk kasus Pantauan Gizi.
  amberHighlight,
}

/// Kartu Kepompong (`CocoonCard`) Layer 1 dari `DESIGN.md`:
/// - Radius 24, padding 24 (tanpa blur agar ringan)
/// - Fill putih 8–12% + border 1px putih 15% (tanpa drop shadow gelap)
/// - Motif `SilkThread` di satu sudut secara konsisten
class CocoonCard extends StatelessWidget {
  const CocoonCard({
    super.key,
    required this.child,
    this.tone = CocoonCardTone.frosted,
    this.padding = AppSpacing.cardPadding,
    this.borderRadius = AppRadius.xlBorder,
    this.threadAnchor = SilkThreadAnchor.topRight,
    this.showThread = true,
    this.threadColor,
    this.isActiveGlow = false,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final CocoonCardTone tone;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final SilkThreadAnchor threadAnchor;
  final bool showThread;
  final Color? threadColor;
  final bool isActiveGlow;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fill =
        backgroundColor ??
        switch (tone) {
          CocoonCardTone.frosted => AppColors.cocoonGlass,
          CocoonCardTone.luminous => AppColors.primaryContainer,
          CocoonCardTone.amberHighlight => AppColors.cocoonGlass,
        };

    final stroke =
        borderColor ??
        switch (tone) {
          CocoonCardTone.frosted => AppColors.cocoonBorder,
          CocoonCardTone.luminous => AppColors.luminousLavender,
          CocoonCardTone.amberHighlight => AppColors.statusDiperiksa.withValues(
            alpha: 0.32,
          ),
        };

    final effectiveThreadColor =
        threadColor ??
        switch (tone) {
          CocoonCardTone.frosted => AppColors.primary,
          CocoonCardTone.luminous => AppColors.onPrimaryFixedVariant,
          CocoonCardTone.amberHighlight => AppColors.statusDiperiksa,
        };

    Widget cardBody = ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: borderRadius,
            border: Border.all(color: stroke),
          ),
          child: Stack(
            children: [
              if (tone == CocoonCardTone.amberHighlight)
                Positioned(
                  top: -28,
                  right: -28,
                  child: IgnorePointer(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.statusDiperiksa.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (showThread) _buildPositionedThread(effectiveThreadColor),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
    );

    if (onTap != null) {
      cardBody = Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: cardBody,
        ),
      );
    }

    return RepaintBoundary(
      child: GlowFocus(
        isFocused: isActiveGlow,
        borderRadius: borderRadius,
        child: cardBody,
      ),
    );
  }

  Widget _buildPositionedThread(Color effectiveColor) {
    final secondary = tone == CocoonCardTone.luminous
        ? AppColors.onPrimaryContainer
        : AppColors.secondaryFixed;

    final thread = SilkThread(
      anchor: threadAnchor,
      color: effectiveColor,
      secondaryColor: secondary,
      opacity: tone == CocoonCardTone.luminous ? 0.32 : 0.28,
      size: const Size(148, 148),
    );

    return switch (threadAnchor) {
      SilkThreadAnchor.topRight => Positioned(
        top: -24,
        right: -24,
        child: thread,
      ),
      SilkThreadAnchor.topLeft => Positioned(
        top: -24,
        left: -24,
        child: thread,
      ),
      SilkThreadAnchor.bottomRight => Positioned(
        bottom: -24,
        right: -24,
        child: thread,
      ),
      SilkThreadAnchor.bottomLeft => Positioned(
        bottom: -24,
        left: -24,
        child: thread,
      ),
      _ => Positioned(top: -24, right: -24, child: thread),
    };
  }
}

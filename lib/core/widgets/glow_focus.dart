import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Varian pendaran halo fokus sesuai bagian *Elevation & Depth* pada `DESIGN.md`:
/// - `card`: halo `#E9E7F5 @22%`, blur 16
/// - `input`: halo `#B8B5E0 @25%`, blur 12
enum GlowFocusKind { card, input }

class GlowFocus extends StatelessWidget {
  const GlowFocus({
    super.key,
    required this.child,
    this.isFocused = false,
    this.kind = GlowFocusKind.card,
    this.borderRadius,
  });

  final Widget child;
  final bool isFocused;
  final GlowFocusKind kind;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius =
        borderRadius ??
        (kind == GlowFocusKind.card ? AppRadius.xlBorder : AppRadius.lgBorder);

    final shadow = kind == GlowFocusKind.card
        ? const BoxShadow(color: AppColors.activeCardGlow, blurRadius: 16)
        : const BoxShadow(color: AppColors.focusedInputGlow, blurRadius: 12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: effectiveRadius,
        boxShadow: isFocused ? [shadow] : const [],
      ),
      child: child,
    );
  }
}

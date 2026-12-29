import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Navigasi bawah Orang Tua berbentuk **pil melayang** (`ParentBottomNav`):
/// 2 tab: *Beranda* (`Symbols.cottage`) dan *Perkembangan* (`Symbols.vital_signs`).
class ParentBottomNav extends StatelessWidget {
  const ParentBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.margin,
          AppSpacing.xs,
          AppSpacing.margin,
          AppSpacing.md,
        ),
        child: Center(
          heightFactor: 1,
          child: ClipRRect(
            borderRadius: AppRadius.pillBorder,
            child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer.withValues(alpha: 0.97),
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(color: AppColors.cocoonBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FloatingTabItem(
                        icon: Symbols.cottage,
                        label: AppStrings.navParentHome,
                        isSelected: currentIndex == 0,
                        onTap: () => onTap(0),
                      ),
                      const SizedBox(width: 4),
                      _FloatingTabItem(
                        icon: Symbols.vital_signs,
                        label: AppStrings.navParentGrowth,
                        isSelected: currentIndex == 1,
                        onTap: () => onTap(1),
                      ),
                    ],
                  ),
                ),
              ),
          ),
        ),
      ),
    );
  }
}

class _FloatingTabItem extends StatelessWidget {
  const _FloatingTabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        borderRadius: AppRadius.pillBorder,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.surfaceContainerHighest.withValues(alpha: 0.88)
                : Colors.transparent,
            borderRadius: AppRadius.pillBorder,
            boxShadow: isSelected
                ? const [
                    BoxShadow(color: AppColors.activeCardGlow, blurRadius: 16),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

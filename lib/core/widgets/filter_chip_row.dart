import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class FilterChipItem<T> {
  const FilterChipItem({
    required this.value,
    required this.label,
    this.count,
    this.dotColor,
    this.leadingIcon,
  });

  final T value;
  final String label;
  final int? count;
  final Color? dotColor;
  final IconData? leadingIcon;
}

/// Deretan chip filter horizontal scrollable (`FilterChipRow`) untuk Antrean & Riwayat.
class FilterChipRow<T> extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.horizontalPadding = AppSpacing.margin,
  });

  final List<FilterChipItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            _FilterPill<T>(
              item: items[i],
              isSelected: items[i].value == selectedValue,
              onTap: () => onSelected(items[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill<T> extends StatelessWidget {
  const _FilterPill({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FilterChipItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected
        ? AppColors.ctaTextDark
        : AppColors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.count != null ? '${item.label} ${item.count}' : item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.pillBorder,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: AppSpacing.filterPillPadding,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.luminousLavender
                  : AppColors.surfaceContainer,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(
                color: isSelected
                    ? AppColors.luminousLavender
                    : AppColors.outlineVariant.withValues(alpha: 0.4),
              ),
              boxShadow: isSelected
                  ? const [
                      BoxShadow(
                        color: AppColors.activeCardGlow,
                        blurRadius: 12,
                      ),
                    ]
                  : const [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.leadingIcon != null) ...[
                  Icon(
                    item.leadingIcon,
                    size: 16,
                    color: isSelected
                        ? AppColors.ctaTextDark
                        : AppColors.mutedPeriwinkle,
                  ),
                  const SizedBox(width: 6),
                ] else if (item.dotColor != null && !isSelected) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.dotColor,
                      boxShadow: [
                        BoxShadow(
                          color: item.dotColor!.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  item.label,
                  style: AppTypography.labelMd.copyWith(
                    color: fgColor,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (item.count != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.ctaTextDark.withValues(alpha: 0.12)
                          : AppColors.surfaceContainerHigh,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      '${item.count}',
                      style: AppTypography.caption.copyWith(
                        color: isSelected
                            ? AppColors.ctaTextDark
                            : AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

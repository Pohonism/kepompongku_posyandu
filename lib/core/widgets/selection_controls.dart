import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Kotak centang (`AppCheckbox`) sesuai `DESIGN.md`:
/// - Border `2px` `#B8B5E0`, state checked `#E9E7F5` + centang `#1E1F23`
/// - Target sentuh minimal `48x48dp`
/// - Mendukung baris sederhana ("Ingat saya") maupun kartu suplemen dengan subjudul
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.subtitle,
    this.showCardContainer = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? subtitle;
  final bool showCardContainer;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? AppColors.luminousLavender : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: value
                      ? AppColors.luminousLavender
                      : AppColors.mutedPeriwinkle,
                  width: 2,
                ),
              ),
              child: value
                  ? const Icon(
                      Symbols.check,
                      size: 16,
                      weight: 700,
                      color: AppColors.ctaTextDark,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: showCardContainer
                    ? AppTypography.bodyMdMedium
                    : AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTypography.caption.copyWith(
                    color: value
                        ? AppColors.secondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return Semantics(
      checked: value,
      label: label,
      child: Material(
        color: showCardContainer
            ? AppColors.surfaceContainerLow.withValues(alpha: 0.65)
            : Colors.transparent,
        borderRadius: AppRadius.mdBorder,
        child: InkWell(
          borderRadius: AppRadius.mdBorder,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: Padding(
            padding: showCardContainer
                ? const EdgeInsets.only(
                    left: AppSpacing.xs,
                    right: AppSpacing.md,
                    top: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                  )
                : EdgeInsets.zero,
            child: row,
          ),
        ),
      ),
    );
  }
}

/// Tombol Radio (`AppRadio`) sesuai `DESIGN.md`:
/// - Lingkaran `2px` `#B8B5E0`, state dipilih `#E9E7F5` + titik tengah `#1E1F23`
/// - Target sentuh minimal `48x48dp`
class AppRadio<T> extends StatelessWidget {
  const AppRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.label,
    this.subtitle,
  });

  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final String label;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      child: InkWell(
        borderRadius: AppRadius.mdBorder,
        onTap: onChanged == null ? null : () => onChanged!(value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            children: [
              SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? AppColors.luminousLavender
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? AppColors.luminousLavender
                            : AppColors.mutedPeriwinkle,
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.ctaTextDark,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: AppTypography.bodyMdMedium),
                    if (subtitle != null)
                      Text(subtitle!, style: AppTypography.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SegmentedPillOption<T> {
  const SegmentedPillOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Pilihan kapsul tersegmen (`SegmentedPill`) untuk:
/// - Toggle kurva *Berat Badan (kg)* / *Tinggi Badan (cm)* (`enclosedTrack: true`)
/// - Pilihan jenis kelamin *Laki-laki* / *Perempuan* (`enclosedTrack: false`)
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.enclosedTrack = true,
  });

  final List<SegmentedPillOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final bool enclosedTrack;

  @override
  Widget build(BuildContext context) {
    if (!enclosedTrack) {
      return Row(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(child: _buildStandaloneOption(options[i])),
          ],
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: AppRadius.pillBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final option in options)
              Expanded(child: _buildTrackOption(option)),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackOption(SegmentedPillOption<T> option) {
    final isSelected = option.value == selectedValue;

    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      child: InkWell(
        borderRadius: AppRadius.pillBorder,
        onTap: () => onChanged(option.value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surfaceBright : Colors.transparent,
            borderRadius: AppRadius.pillBorder,
            boxShadow: isSelected
                ? const [
                    BoxShadow(color: AppColors.activeCardGlow, blurRadius: 12),
                  ]
                : const [],
          ),
          alignment: Alignment.center,
          child: Text(
            option.label,
            textAlign: TextAlign.center,
            style: AppTypography.labelMd.copyWith(
              color: isSelected
                  ? AppColors.textPrimary
                  : AppColors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStandaloneOption(SegmentedPillOption<T> option) {
    final isSelected = option.value == selectedValue;

    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      child: InkWell(
        borderRadius: AppRadius.pillBorder,
        onTap: () => onChanged(option.value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.luminousLavender
                : AppColors.inputFill,
            borderRadius: AppRadius.pillBorder,
            border: Border.all(
              color: isSelected
                  ? AppColors.luminousLavender
                  : AppColors.ghostPillBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (option.icon != null) ...[
                Icon(
                  option.icon,
                  size: 18,
                  color: isSelected
                      ? AppColors.ctaTextDark
                      : AppColors.textPrimary,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  option.label,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMd.copyWith(
                    color: isSelected
                        ? AppColors.ctaTextDark
                        : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Baris switch M3 berwarna periwinkle (`ToggleRow`), mis. "Ingatkan via WhatsApp"
/// atau "Notifikasi & Pengingat Sesi".
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.leadingIcon,
    this.leadingIconColor = AppColors.mutedPeriwinkle,
    this.subtitle,
    this.backgroundColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? leadingIcon;
  final Color leadingIconColor;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 22, color: leadingIconColor),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: AppTypography.bodyMdMedium),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTypography.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );

    if (backgroundColor == null) {
      return InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: row,
      );
    }

    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.mdBorder,
      child: InkWell(
        borderRadius: AppRadius.mdBorder,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: row,
      ),
    );
  }
}

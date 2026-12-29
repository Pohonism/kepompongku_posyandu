import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../shared/models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Lencana Status (`StatusChip`) sesuai `DESIGN.md`:
/// - Tinggi minimal `32dp`, bentuk kapsul penuh (`pill`), padding `4px 12px`
/// - Fill 15% opacity, border 30% opacity dari warna status semantik
/// - **Tidak pernah memotong teks dengan ellipsis** (aman hingga font scale 1.3x)
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.variant,
    this.customLabel,
    this.leadingIcon,
    this.showIndicator = true,
  });

  final StatusChipVariant variant;
  final String? customLabel;
  final IconData? leadingIcon;
  final bool showIndicator;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForVariant(variant);
    final label = customLabel ?? variant.defaultLabel;
    final resolvedIcon = leadingIcon ?? _defaultIconForVariant(variant);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.statusChipHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.15),
          borderRadius: AppRadius.pillBorder,
          border: Border.all(color: tone.withValues(alpha: 0.30)),
        ),
        child: Padding(
          padding: AppSpacing.chipPadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIndicator) ...[
                if (resolvedIcon != null)
                  Icon(resolvedIcon, size: 15, color: tone)
                else
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone,
                      boxShadow: [
                        BoxShadow(
                          color: tone.withValues(alpha: 0.65),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  softWrap: true,
                  style: AppTypography.caption.copyWith(
                    color: tone,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _toneForVariant(StatusChipVariant v) {
    return switch (v) {
      StatusChipVariant.terdaftar ||
      StatusChipVariant.menunggu => AppColors.statusTerdaftar,
      StatusChipVariant.diperiksa ||
      StatusChipVariant.pantauan ||
      StatusChipVariant.sedangAktif => AppColors.statusDiperiksa,
      StatusChipVariant.selesai ||
      StatusChipVariant.mendatang => AppColors.statusSelesai,
    };
  }

  IconData? _defaultIconForVariant(StatusChipVariant v) {
    return switch (v) {
      StatusChipVariant.selesai => Symbols.check_circle,
      StatusChipVariant.pantauan => Symbols.warning,
      _ => null,
    };
  }
}

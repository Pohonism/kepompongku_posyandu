import 'package:flutter/material.dart';

import '../../shared/models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Kartu Pengukuran Anak (`MetricTile`) sesuai `DESIGN.md`:
/// - Angka `28sp+` `Plus Jakarta Sans SemiBold` + satuan (`kg`/`cm`)
/// - Label kapital kecil warna periwinkle (`#B8B5E0`), mis. `BERAT BADAN`
/// - Indikator titik status KMS (`Garis Hijau` / `Garis Kuning` / `Perlu Perhatian`)
///   yang bebas dari pemotongan teks (`ellipsis`).
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.kmsStatus,
    this.customStatusText,
    this.leadingStatusIcon,
    this.isOnLightSurface = false,
    this.compact = false,
    this.backgroundColor,
  });

  final String label;
  final String value;
  final String? unit;
  final GrowthStatus? kmsStatus;
  final String? customStatusText;
  final IconData? leadingStatusIcon;
  final bool isOnLightSurface;
  final bool compact;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final labelColor = isOnLightSurface
        ? AppColors.onPrimaryContainer
        : AppColors.mutedPeriwinkle;
    final valueColor = isOnLightSurface
        ? AppColors.onPrimaryFixed
        : AppColors.textPrimary;
    final unitColor = isOnLightSurface
        ? AppColors.onPrimaryContainer
        : AppColors.textSecondary;

    final statusColor = _resolveStatusColor();
    final statusLabel = customStatusText ?? kmsStatus?.label;

    final numberStyle = compact
        ? AppTypography.headlineSm.copyWith(color: valueColor)
        : AppTypography.displayNumberSm.copyWith(color: valueColor);

    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.caption.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 4,
          children: [
            Text(value, style: numberStyle),
            if (unit != null && unit!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit!,
                  style: AppTypography.labelMd.copyWith(color: unitColor),
                ),
              ),
          ],
        ),
        if (statusLabel != null) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leadingStatusIcon != null)
                Padding(
                  padding: const EdgeInsets.only(top: 1, right: 4),
                  child: Icon(leadingStatusIcon, size: 14, color: statusColor),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 6),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor,
                    ),
                  ),
                ),
              Flexible(
                child: Text(
                  statusLabel,
                  softWrap: true,
                  style: AppTypography.caption.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    if (backgroundColor == null) {
      return inner;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.28),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 10 : AppSpacing.md),
        child: inner,
      ),
    );
  }

  Color _resolveStatusColor() {
    if (isOnLightSurface) {
      return switch (kmsStatus) {
        GrowthStatus.garisKuning => const Color(0xFF8A5A00),
        GrowthStatus.perluPerhatian => AppColors.errorContainer,
        _ => AppColors.onTertiaryFixedVariant,
      };
    }
    return switch (kmsStatus) {
      GrowthStatus.garisKuning => AppColors.statusDiperiksa,
      GrowthStatus.perluPerhatian => AppColors.error,
      _ => AppColors.etherealMint,
    };
  }
}

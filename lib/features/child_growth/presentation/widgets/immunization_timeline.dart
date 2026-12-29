import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/immunization_record.dart';

/// Timeline Imunisasi Wajib (`ImmunizationTimeline`) pada Layar #5:
/// - Garis vertikal mint-ke-lavender bersambung
/// - Node centang bercahaya untuk `selesai`
/// - Node bercincin (`ring`) untuk `bulanIni`
/// - Chip tanggal/status di sisi kanan
class ImmunizationTimeline extends StatelessWidget {
  const ImmunizationTimeline({super.key, required this.records});

  final List<ImmunizationRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        // Garis vertikal bersambung di belakang node
        Positioned(
          left: 11,
          top: 14,
          bottom: 22,
          child: Container(
            width: 2,
            decoration: BoxDecoration(
              borderRadius: AppRadius.pillBorder,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.tertiaryFixedDim,
                  AppColors.tertiaryFixedDim.withValues(alpha: 0.72),
                  AppColors.secondaryContainer,
                ],
              ),
            ),
          ),
        ),
        Column(
          children: [
            for (int i = 0; i < records.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              _TimelineRow(record: records[i]),
            ],
          ],
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.record});

  final ImmunizationRecord record;

  @override
  Widget build(BuildContext context) {
    final isCurrentMonth = record.status == ImmunizationStatus.bulanIni;
    final isDone = record.status == ImmunizationStatus.selesai;

    final badgeLabel =
        record.badgeText ??
        (record.doneDate != null
            ? AppDateUtils.formatShortDate(record.doneDate!)
            : record.status.label);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _buildNode(isDone: isDone, isCurrentMonth: isCurrentMonth),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isCurrentMonth
                  ? AppColors.secondaryContainer.withValues(alpha: 0.34)
                  : AppColors.surfaceContainerHigh.withValues(alpha: 0.45),
              borderRadius: AppRadius.mdBorder,
              border: Border.all(
                color: isCurrentMonth
                    ? AppColors.secondaryFixed.withValues(alpha: 0.28)
                    : AppColors.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: 6,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          record.name,
                          style: AppTypography.labelMd.copyWith(
                            color: isCurrentMonth
                                ? AppColors.secondaryFixed
                                : AppColors.onSurface,
                            fontWeight: isCurrentMonth
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          record.description,
                          style: AppTypography.caption.copyWith(
                            color: isCurrentMonth
                                ? AppColors.onSecondaryContainer
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildRightChip(
                    badgeLabel: badgeLabel,
                    isDone: isDone,
                    isCurrentMonth: isCurrentMonth,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNode({required bool isDone, required bool isCurrentMonth}) {
    if (isDone) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.tertiaryContainer.withValues(alpha: 0.30),
          boxShadow: [
            BoxShadow(
              color: AppColors.tertiaryFixedDim.withValues(alpha: 0.35),
              blurRadius: 10,
            ),
          ],
        ),
        child: const Icon(
          Symbols.check,
          size: 15,
          weight: 700,
          color: AppColors.tertiaryFixedDim,
        ),
      );
    }

    if (isCurrentMonth) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.secondaryContainer,
          border: Border.all(color: AppColors.secondaryFixed, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondaryFixed.withValues(alpha: 0.42),
              blurRadius: 12,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondaryFixed,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceContainerHigh,
        border: Border.all(color: AppColors.outlineVariant, width: 1.5),
      ),
    );
  }

  Widget _buildRightChip({
    required String badgeLabel,
    required bool isDone,
    required bool isCurrentMonth,
  }) {
    if (isCurrentMonth) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: const BoxDecoration(
          color: AppColors.secondaryFixed,
          borderRadius: AppRadius.pillBorder,
        ),
        child: Text(
          badgeLabel,
          style: AppTypography.caption.copyWith(
            color: AppColors.onSecondaryFixed,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.tertiaryContainer.withValues(alpha: 0.20)
            : AppColors.surfaceContainerHighest,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        badgeLabel,
        style: AppTypography.caption.copyWith(
          color: isDone
              ? AppColors.tertiaryFixedDim
              : AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';

/// Kartu Antrean Balita (`QueueCard`) pada Layar #6 untuk 3 status:
/// - `diperiksa`: strip 2 metrik + CTA utama `"Lanjutkan Pemeriksaan"`
/// - `menunggu`: info timbangan/PB sebelumnya & jadwal imunisasi + `"Panggil Antrean"`
/// - `selesai`: hasil BB/TB & garis KMS + tautan `"Lihat Rekam KMS"`
class QueueCard extends StatelessWidget {
  const QueueCard({
    super.key,
    required this.entry,
    required this.onContinueExam,
    required this.onCallQueue,
    required this.onViewKmsRecord,
    required this.onMoreDetail,
  });

  final QueueEntry entry;
  final VoidCallback onContinueExam;
  final VoidCallback onCallQueue;
  final VoidCallback onViewKmsRecord;
  final VoidCallback onMoreDetail;

  @override
  Widget build(BuildContext context) {
    final isExamining = entry.status == QueueStatus.diperiksa;
    final isWaiting = entry.status == QueueStatus.menunggu;

    final statusVariant = switch (entry.status) {
      QueueStatus.diperiksa => StatusChipVariant.diperiksa,
      QueueStatus.menunggu => StatusChipVariant.menunggu,
      QueueStatus.selesai => StatusChipVariant.selesai,
    };

    final threadColor = isExamining
        ? AppColors.statusDiperiksa
        : AppColors.secondary;

    return CocoonCard(
      padding: const EdgeInsets.all(20),
      showThread: isExamining || isWaiting,
      threadColor: threadColor,
      threadAnchor: SilkThreadAnchor.topRight,
      isActiveGlow: isExamining,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris Header: Nomor antrean + Nama Balita & Ibu + StatusChip
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isExamining
                          ? AppColors.secondaryContainer.withValues(alpha: 0.72)
                          : AppColors.surfaceContainerHigh,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      entry.queueLabel,
                      style: AppTypography.labelLg.copyWith(
                        color: isExamining
                            ? AppColors.secondary
                            : AppColors.secondaryFixedDim,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.childName, style: AppTypography.headlineSm),
                        const SizedBox(height: 2),
                        Text(
                          'Orang Tua: ${entry.motherName} • '
                          '${AgeUtils.formatMonthsLabel(entry.childAgeMonths)} '
                          '(${entry.childGender.shortCode})',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              StatusChip(variant: statusVariant),
            ],
          ),
          const SizedBox(height: 12),

          if (isExamining)
            _buildExaminingBody()
          else if (isWaiting)
            _buildWaitingBody()
          else
            _buildDoneBody(),
        ],
      ),
    );
  }

  Widget _buildExaminingBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer.withValues(alpha: 0.75),
            borderRadius: AppRadius.mdBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.lastWeighingLabel.toUpperCase(),
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          color: AppColors.secondary.withValues(alpha: 0.82),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.lastWeightKg != null
                            ? '${entry.lastWeightKg!.toStringAsFixed(1)} kg'
                            : '-',
                        style: AppTypography.labelLg,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.scheduledServiceLabel.toUpperCase(),
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          color: AppColors.secondary.withValues(alpha: 0.82),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.scheduledService ??
                            entry.scheduledImmunization ??
                            'Antropometri Rutin',
                        style: AppTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PrimaryPillButton(
                label: AppStrings.continueExamination,
                leadingIcon: Symbols.stethoscope,
                minHeight: AppSpacing.minTouchTarget,
                onPressed: onContinueExam,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: Symbols.more_vert,
              iconColor: AppColors.onSurfaceVariant,
              backgroundColor: AppColors.surfaceContainer,
              semanticLabel: AppStrings.semanticsMoreDetail,
              onPressed: onMoreDetail,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWaitingBody() {
    final hasWeight = entry.lastWeightKg != null && entry.queueNumber != 16;
    final leftMetricTitle = hasWeight
        ? AppStrings.previousWeightLabel
        : AppStrings.lastLengthLabel;
    final leftMetricValue = hasWeight
        ? '${entry.lastWeightKg!.toStringAsFixed(1)} kg'
        : '${entry.lastLengthCm?.toStringAsFixed(1) ?? '-'} cm';
    final leftIcon = hasWeight ? Symbols.scale : Symbols.straighten;

    final timeNote =
        entry.arrivalTime ?? entry.estimatedWait ?? 'Menunggu giliran';
    final timeIcon = entry.arrivalTime != null
        ? Symbols.timer
        : Symbols.schedule;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer.withValues(alpha: 0.45),
            borderRadius: AppRadius.mdBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(leftIcon, size: 18, color: AppColors.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              leftMetricTitle,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                            Text(leftMetricValue, style: AppTypography.labelMd),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: AppColors.outlineVariant.withValues(alpha: 0.4),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Symbols.vaccines,
                        size: 18,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppStrings.immunizationScheduleLabel,
                              textAlign: TextAlign.right,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              entry.scheduledImmunization ?? 'Rutin',
                              textAlign: TextAlign.right,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(timeIcon, size: 15, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    timeNote,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            Material(
              color: AppColors.surfaceContainer,
              borderRadius: AppRadius.pillBorder,
              child: InkWell(
                borderRadius: AppRadius.pillBorder,
                onTap: onCallQueue,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppStrings.callQueueAction,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Symbols.campaign,
                          size: 17,
                          color: AppColors.secondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoneBody() {
    final kmsText = entry.kmsStatus == GrowthStatus.garisKuning
        ? GrowthStatus.garisKuning.label
        : AppStrings.greenLineAgeMatch;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer.withValues(alpha: 0.35),
            borderRadius: AppRadius.mdBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.tertiaryFixedDim,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.measurementResultLabel,
                            style: AppTypography.caption.copyWith(fontSize: 11),
                          ),
                          Text(
                            entry.resultSummary ?? '-',
                            style: AppTypography.labelMd,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    kmsText,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.tertiaryFixed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            borderRadius: AppRadius.mdBorder,
            onTap: onViewKmsRecord,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.viewKmsRecord,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Symbols.chevron_right,
                      size: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

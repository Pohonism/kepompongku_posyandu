import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';

/// Kartu Hasil Riwayat Pemeriksaan (`ExaminationHistoryCard`) pada Layar #9:
/// - Kartu lengkap (4 metrik, tindakan imunisasi & suplemen, petugas, Detail KMS, unduh PDF)
/// - Kartu pantauan gizi (`kmsStatus != garisHijau`) dengan kotak rekomendasi rujukan MPASI
/// - Kartu arsip ringkas bulan sebelumnya (`isArchivedCompact: true`)
class ExaminationHistoryCard extends StatelessWidget {
  const ExaminationHistoryCard({
    super.key,
    required this.examination,
    required this.onViewDetailKms,
    required this.onDownloadPdf,
  });

  final Examination examination;
  final VoidCallback onViewDetailKms;
  final VoidCallback onDownloadPdf;

  @override
  Widget build(BuildContext context) {
    if (examination.isArchivedCompact) {
      return _buildArchivedCompactCard();
    }

    final isMonitoring = examination.kmsStatus != GrowthStatus.garisHijau;
    final hasInterventions =
        (examination.immunizationGiven != null &&
            examination.immunizationGiven!.isNotEmpty) ||
        examination.supplements.isNotEmpty;

    return CocoonCard(
      tone: isMonitoring
          ? CocoonCardTone.amberHighlight
          : CocoonCardTone.frosted,
      padding: const EdgeInsets.all(20),
      threadAnchor: SilkThreadAnchor.topRight,
      showThread: !isMonitoring,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header balita & status chip
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainerHigh,
                    ),
                    child: Icon(
                      Symbols.child_care,
                      size: 24,
                      color: isMonitoring
                          ? AppColors.statusDiperiksa
                          : AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [
                            Text(
                              examination.childName,
                              style: AppTypography.labelLg,
                            ),
                            Text(
                              '(${examination.childAgeMonths} Bln)',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Orang Tua: ${examination.motherName}'
                          '${examination.childNikMasked != null ? ' • NIK: ${examination.childNikMasked}' : ''}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              StatusChip(
                variant: isMonitoring
                    ? StatusChipVariant.pantauan
                    : StatusChipVariant.selesai,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Grid Metrik Antropometri (Responsif LayoutBuilder 2 atau 4 kolom)
          LayoutBuilder(
            builder: (context, constraints) {
              final diff = examination.weightDiffKg;
              final diffStr = diff != null
                  ? '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)} kg'
                  : examination.kmsStatus.label;

              if (isMonitoring || constraints.maxWidth < 280) {
                return Row(
                  children: [
                    Expanded(
                      child: _MiniMetricBox(
                        label: 'BERAT BADAN',
                        value: examination.weightKg.toStringAsFixed(1),
                        unit: 'kg',
                        note: isMonitoring
                            ? '$diffStr (${examination.kmsStatus.label})'
                            : diffStr,
                        noteColor: isMonitoring
                            ? AppColors.statusDiperiksa
                            : AppColors.tertiaryFixed,
                        noteIcon: (diff ?? 0) < 0
                            ? Symbols.trending_down
                            : Symbols.arrow_upward,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniMetricBox(
                        label: 'TINGGI BADAN',
                        value: examination.heightCm.toStringAsFixed(1),
                        unit: 'cm',
                        note: 'Normal Usia ${examination.childAgeMonths} Bln',
                        noteColor: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _MiniMetricBox(
                      label: 'BERAT (BB)',
                      value: examination.weightKg.toStringAsFixed(1),
                      unit: 'kg',
                      note: diffStr,
                      noteColor: AppColors.tertiaryFixed,
                      noteIcon: Symbols.arrow_upward,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MiniMetricBox(
                      label: 'TINGGI (TB)',
                      value: examination.heightCm.toStringAsFixed(1),
                      unit: 'cm',
                      note: examination.kmsStatus.label,
                      noteColor: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MiniMetricBox(
                      label: 'LINGKAR (LK)',
                      value: examination.headCircumferenceCm.toStringAsFixed(1),
                      unit: 'cm',
                      note: 'Normal',
                      noteColor: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MiniMetricBox(
                      label: 'LILA',
                      value: examination.upperArmCircumferenceCm
                          .toStringAsFixed(1),
                      unit: 'cm',
                      note: 'Hijau (Baik)',
                      noteColor: AppColors.tertiaryFixed,
                    ),
                  ),
                ],
              );
            },
          ),

          if (hasInterventions) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh.withValues(alpha: 0.45),
                borderRadius: AppRadius.mdBorder,
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Symbols.vaccines,
                          size: 15,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            AppStrings.interventionSectionLabel,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (examination.immunizationGiven != null &&
                            examination.immunizationGiven!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer.withValues(
                                alpha: 0.45,
                              ),
                              borderRadius: AppRadius.defaultBorder,
                            ),
                            child: Text(
                              examination.immunizationGiven!,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        for (final sup in examination.supplements)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer.withValues(
                                alpha: 0.42,
                              ),
                              borderRadius: AppRadius.defaultBorder,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.error,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    sup.shortTitle,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (examination.recommendationNote != null) ...[
            const SizedBox(height: 12),
            InfoBanner(
              icon: Symbols.assignment_late,
              tone: InfoBannerTone.amber,
              title: AppStrings.cadreRecommendationLabel,
              message: examination.recommendationNote!,
            ),
          ],

          const SizedBox(height: 12),

          // Footer Petugas + Detail KMS + Unduh PDF
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Symbols.clinical_notes,
                    size: 15,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    examination.examinedByJoined,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: AppRadius.pillBorder,
                    child: InkWell(
                      borderRadius: AppRadius.pillBorder,
                      onTap: onViewDetailKms,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Symbols.monitoring,
                                size: 15,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                AppStrings.kmsDetailAction,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppIconButton(
                    icon: Symbols.download,
                    iconSize: 18,
                    iconColor: AppColors.onSurfaceVariant,
                    backgroundColor: AppColors.surfaceContainerHighest,
                    semanticLabel: AppStrings.semanticsDownloadKms,
                    onPressed: onDownloadPdf,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArchivedCompactCard() {
    return CocoonCard(
      showThread: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainer,
                    ),
                    child: const Icon(
                      Symbols.person,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${examination.childName} (${examination.childAgeMonths} Bln)',
                          style: AppTypography.labelLg,
                        ),
                        if (examination.motherName.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Orang Tua: ${examination.motherName}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text(
                          examination.cadreNotes,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const StatusChip(
                variant: StatusChipVariant.selesai,
                showIndicator: false,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ArchiveCell(
                  label: 'BB',
                  value: '${examination.weightKg.toStringAsFixed(1)} kg',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ArchiveCell(
                  label: 'TB',
                  value: '${examination.heightCm.toStringAsFixed(1)} cm',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ArchiveCell(
                  label: 'LK',
                  value:
                      '${examination.headCircumferenceCm.toStringAsFixed(1)} cm',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetricBox extends StatelessWidget {
  const _MiniMetricBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    required this.noteColor,
    this.noteIcon,
  });

  final String label;
  final String value;
  final String unit;
  final String note;
  final Color noteColor;
  final IconData? noteIcon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.80),
        borderRadius: AppRadius.defaultBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                color: AppColors.secondary.withValues(alpha: 0.85),
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 2),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 2,
              children: [
                Text(value, style: AppTypography.bodyMdMedium),
                Text(unit, style: AppTypography.caption.copyWith(fontSize: 11)),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (noteIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 2),
                    child: Icon(noteIcon, size: 11, color: noteColor),
                  ),
                Flexible(
                  child: Text(
                    note,
                    softWrap: true,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10.5,
                      color: noteColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchiveCell extends StatelessWidget {
  const _ArchiveCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.55),
        borderRadius: AppRadius.defaultBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Column(
          children: [
            Text(label, style: AppTypography.caption.copyWith(fontSize: 10.5)),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMdMedium,
            ),
          ],
        ),
      ),
    );
  }
}

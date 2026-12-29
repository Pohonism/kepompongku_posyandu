import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/screens/parent_home_screen.dart';
import '../providers/child_growth_providers.dart';
import '../widgets/growth_chart.dart';
import '../widgets/immunization_timeline.dart';

/// Layar #5 (`perkembangan_anak`):
/// Grafik kurva pertumbuhan standar WHO (`GrowthChart` `CustomPainter`),
/// timeline rekam imunisasi wajib balita (`ImmunizationTimeline`),
/// serta riwayat transaksi kunjungan pemeriksaan per anak (F3).
class ChildGrowthScreen extends ConsumerWidget {
  const ChildGrowthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final asyncData = ref.watch(childGrowthScreenDataProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ParentTopBar(
        title: AppStrings.titleChildGrowth,
        userInitials: user?.initials,
        onNotificationTap: () async {
          await ref
              .read(notificationServiceProvider)
              .triggerInstantTestNotification(
                title: 'KMS Digital & Riwayat Sinkron',
                body:
                    'Kurva pertumbuhan WHO dan riwayat pemeriksaan balita Anda telah mutakhir.',
              );
        },
        onAvatarTap: () => showParentProfileSheet(context, ref),
      ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: AsyncStateView<ChildGrowthScreenData>(
            value: asyncData,
            onRetry: () => ref.invalidate(childGrowthScreenDataProvider),
            dataBuilder: (data) => _buildContent(context, ref, data),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ChildGrowthScreenData data,
  ) {
    final selectedMetric = ref.watch(selectedGrowthMetricProvider);
    final isWeight = selectedMetric == GrowthMetricKind.weight;
    final child = data.child;
    final ageMonths = child.ageInMonthsAt(AppConfig.parentReferenceDate);

    final activeValue = isWeight
        ? (child.lastWeightKg?.toStringAsFixed(1) ?? '-')
        : (child.lastHeightCm?.toStringAsFixed(1) ?? '-');
    final activeUnit = isWeight ? 'kg' : 'cm';
    final delta = isWeight ? child.weightDeltaKg : child.heightDeltaCm;
    final deltaLabel = delta != null
        ? '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} $activeUnit bln ini'
        : 'Sesuai kurva';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.margin,
        AppSpacing.md,
        AppSpacing.margin,
        AppSpacing.bottomNavClearance + AppSpacing.md,
      ),
      children: [
        // 1. Header Konteks Usia & Verifikasi Posyandu
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: 6,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer.withValues(alpha: 0.42),
                borderRadius: AppRadius.pillBorder,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondaryFixedDim,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Usia ${AgeUtils.formatMonthsLabel(ageMonths)}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Symbols.verified,
                  size: 16,
                  color: AppColors.tertiaryFixedDim,
                ),
                const SizedBox(width: 4),
                Text(
                  AppStrings.verifiedPosyanduMelati,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Tumbuh Kembang ${child.firstName}',
          style: AppTypography.headlineMd,
        ),
        const SizedBox(height: 2),
        Text(
          AppStrings.whoCurveSubtitle,
          style: AppTypography.labelMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // 2. Kartu 1: Kurva Pertumbuhan Standar WHO
        CocoonCard(
          threadAnchor: SilkThreadAnchor.topRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedPill<GrowthMetricKind>(
                      selectedValue: selectedMetric,
                      onChanged: (kind) => ref
                          .read(selectedGrowthMetricProvider.notifier)
                          .select(kind),
                      options: const [
                        SegmentedPillOption(
                          value: GrowthMetricKind.weight,
                          label: AppStrings.tabWeightKg,
                        ),
                        SegmentedPillOption(
                          value: GrowthMetricKind.height,
                          label: AppStrings.tabHeightCm,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tertiaryFixedDim,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        AppStrings.normalTrackLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.tertiaryFixedDim,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Angka Sorotan Aktif
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(activeValue, style: AppTypography.displayNumber),
                      const SizedBox(width: 4),
                      Text(
                        activeUnit,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryContainer.withValues(
                        alpha: 0.20,
                      ),
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Symbols.arrow_upward,
                            size: 14,
                            color: AppColors.tertiaryFixedDim,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            deltaLabel,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.tertiaryFixedDim,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Grafik CustomPainter WHO
              GrowthChart(
                points: isWeight ? data.weightPoints : data.heightPoints,
                whoBand: isWeight ? data.whoWeightBand : data.whoHeightBand,
                activeAgeMonths: ageMonths,
              ),
              const SizedBox(height: AppSpacing.md),

              // Kotak Afirmasi Pertumbuhan
              InfoBanner(
                icon: Symbols.favorite,
                tone: InfoBannerTone.mint,
                title: child.growthAffirmationTitle,
                message: child.growthAffirmationBody,
              ),
            ],
          ),
        ),

        // Pemisah Tiga Titik Sutra
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryFixedDim,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryFixedDim,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),

        // 3. Kartu 2: Daftar Imunisasi Wajib
        CocoonCard(
          threadAnchor: SilkThreadAnchor.bottomLeft,
          threadColor: AppColors.tertiaryFixed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.mandatoryImmunizationTitle,
                          style: AppTypography.headlineSm,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.mandatoryImmunizationSubtitle,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${data.completedImmunizationCount} dari ${data.immunizations.length}',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.tertiaryFixedDim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        AppStrings.fulfilledLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ImmunizationTimeline(records: data.immunizations),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Symbols.info,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.immunizationFooterGuidance,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // 4. Tombol Pasang Pengingat Imunisasi
        PrimaryPillButton(
          label: AppStrings.setImmunizationReminder,
          leadingIcon: Symbols.calendar_month,
          minHeight: 50,
          onPressed: () async {
            final pending = data.immunizations
                .where((i) => i.status.name != 'selesai')
                .toList();
            final vaccineName = pending.isNotEmpty
                ? pending.first.name
                : 'Imunisasi Lanjutan';
            final msg = await ref
                .read(reminderServiceProvider)
                .scheduleImmunizationReminder(
                  childName: child.fullName,
                  vaccineName: vaccineName,
                );
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(msg)));
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),

        // 5. Riwayat Transaksi Pemeriksaan Anak (F3: Riwayat transaksi per pengguna)
        CocoonCard(
          showThread: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Riwayat Kunjungan & Pemeriksaan',
                          style: AppTypography.headlineSm,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rekam transaksi pemeriksaan Posyandu ${child.firstName}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${data.examinationHistory.length} Kunjungan',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.tertiaryFixed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (data.examinationHistory.isEmpty)
                Text(
                  'Belum ada riwayat pemeriksaan tercatat untuk ${child.fullName}.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                )
              else
                for (var i = 0; i < data.examinationHistory.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 20,
                      color: AppColors.outlineVariant.withValues(alpha: 0.28),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppDateUtils.formatFullDate(
                                data.examinationHistory[i].sessionDate,
                              ),
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'BB ${data.examinationHistory[i].weightKg.toStringAsFixed(1)} kg • '
                              'TB ${data.examinationHistory[i].heightCm.toStringAsFixed(1)} cm • '
                              '${data.examinationHistory[i].kmsStatus.label}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            if (data.examinationHistory[i].immunizationGiven !=
                                null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  'Vaksin: ${data.examinationHistory[i].immunizationGiven}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const StatusChip(variant: StatusChipVariant.selesai),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

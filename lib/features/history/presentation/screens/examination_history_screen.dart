import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/filter_chip_row.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/history_repository.dart';
import '../providers/history_providers.dart';
import '../widgets/examination_history_card.dart';

/// Layar #9 (`riwayat_pemeriksaan_balita`):
/// Rekapitulasi capaian bulanan (142 terperiksa: Normal 128, Pantauan 14, Vaksin 45),
/// pencarian + pemindai QR placeholder, filter chip, pengelompokan riwayat per tanggal,
/// unduh PDF KMS placeholder, serta kartu sinkronisasi e-PPGBM Kemenkes RI.
class ExaminationHistoryScreen extends ConsumerStatefulWidget {
  const ExaminationHistoryScreen({super.key});

  @override
  ConsumerState<ExaminationHistoryScreen> createState() =>
      _ExaminationHistoryScreenState();
}

class _ExaminationHistoryScreenState
    extends ConsumerState<ExaminationHistoryScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _syncSpinController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void dispose() {
    _searchCtrl.dispose();
    _syncSpinController.dispose();
    super.dispose();
  }

  Future<void> _handleSyncNow() async {
    if (_syncSpinController.isAnimating) return;
    _syncSpinController.repeat();
    try {
      final result = await ref
          .read(eppgbmSyncStatusProvider.notifier)
          .triggerManualSync();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Data berhasil disinkronkan ke e-PPGBM (${result.syncTimeLabel}).',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        _syncSpinController
          ..stop()
          ..reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;
    final posyanduAsync = ref.watch(activePosyanduProvider);
    final posyanduName =
        posyanduAsync.asData?.value.shortTopBarName ?? 'Posyandu Melati 03';

    final summaryAsync = ref.watch(historyMonthlySummaryProvider);
    final listAsync = ref.watch(examinationHistoryListProvider);
    final selectedFilter = ref.watch(selectedHistoryFilterProvider);
    final searchQuery = ref.watch(historySearchQueryProvider);
    final syncAsync = ref.watch(eppgbmSyncStatusProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CadreTopBar(
        posyanduName: posyanduName,
        subtitle: AppStrings.titleHistory,
        cadreInitials: user?.initials,
        onNotificationTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Rekapitulasi e-PPGBM bulan Mei 2024 telah mutakhir.',
              ),
            ),
          );
        },
        onAvatarTap: () => context.push(AppRoutes.cadreAccount),
      ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.margin,
              AppSpacing.md,
              AppSpacing.margin,
              AppSpacing.xl,
            ),
            children: [
              // 1. Kartu Rekapitulasi Capaian Bulanan
              AsyncStateView<HistorySummary>(
                value: summaryAsync,
                skeletonCount: 1,
                skeletonHeight: 168,
                onRetry: () => ref.invalidate(historyMonthlySummaryProvider),
                dataBuilder: (summary) => _buildRecapBanner(summary),
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. Kolom Pencarian Real-time (Nama Balita atau Orang Tua)
              AppTextField(
                controller: _searchCtrl,
                hintText: AppStrings.hintSearchHistory,
                leadingIcon: Symbols.search,
                textInputAction: TextInputAction.search,
                onChanged: (val) => ref
                    .read(historySearchQueryProvider.notifier)
                    .updateQuery(val),
                suffix: searchQuery.isNotEmpty
                    ? AppIconButton(
                        icon: Symbols.close,
                        iconSize: 18,
                        iconColor: AppColors.onSurfaceVariant,
                        semanticLabel: AppStrings.semanticsClearSearch,
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(historySearchQueryProvider.notifier)
                              .updateQuery('');
                        },
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),

              // 3. Chip Filter Periode & Status
              FilterChipRow<HistoryFilterOption>(
                horizontalPadding: 0,
                selectedValue: selectedFilter,
                onSelected: (filter) => ref
                    .read(selectedHistoryFilterProvider.notifier)
                    .select(filter),
                items: const [
                  FilterChipItem(
                    value: HistoryFilterOption.all,
                    label: AppStrings.filterAllToddlers,
                  ),
                  FilterChipItem(
                    value: HistoryFilterOption.todayMay16,
                    label: AppStrings.filterTodayMay16,
                    dotColor: AppColors.tertiaryFixed,
                  ),
                  FilterChipItem(
                    value: HistoryFilterOption.april2024,
                    label: AppStrings.filterApril2024,
                  ),
                  FilterChipItem(
                    value: HistoryFilterOption.monitoringOnly,
                    label: AppStrings.filterMonitoringOnly,
                    leadingIcon: Symbols.tune,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 4. Daftar Riwayat Dikelompokkan per Tanggal
              AsyncStateView<List<Examination>>(
                value: listAsync,
                skeletonCount: 3,
                skeletonHeight: 196,
                onRetry: () => ref.invalidate(rawExaminationHistoryProvider),
                dataBuilder: (exams) {
                  if (exams.isEmpty) {
                    return const EmptyStateView(
                      icon: Symbols.history,
                      title: AppStrings.emptyQueueSearchTitle,
                      message: 'Belum ada riwayat pemeriksaan yang cocok dengan filter atau kata kunci pencarian.',
                    );
                  }
                  return _buildGroupedList(context, exams);
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // 5. Kartu Sinkronisasi e-PPGBM Kemenkes RI
              _buildSyncCard(syncAsync.asData?.value),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecapBanner(HistorySummary summary) {
    return CocoonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tertiaryFixed,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.toddlerRecapUpper.toUpperCase(),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.secondary,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
              Text(
                summary.month,
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.totalRecordedAchievement,
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                '${summary.totalExamined}',
                style: AppTypography.displayNumber,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  AppStrings.examinedToddlersSuffix,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _RecapDistPill(
                  label: AppStrings.distNormal,
                  count: summary.normalCount,
                  dotColor: AppColors.tertiaryFixed,
                  valueColor: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RecapDistPill(
                  label: AppStrings.distMonitoring,
                  count: summary.monitoringCount,
                  dotColor: AppColors.statusDiperiksa,
                  valueColor: AppColors.statusDiperiksa,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RecapDistPill(
                  label: AppStrings.distVaccine,
                  count: summary.vaccineCount,
                  dotColor: AppColors.secondary,
                  valueColor: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(BuildContext context, List<Examination> exams) {
    final Map<String, List<Examination>> groups = {};
    final Map<String, DateTime> groupDates = {};

    for (final exam in exams) {
      final key =
          '${exam.sessionDate.year}-${exam.sessionDate.month}-${exam.sessionDate.day}';
      groups.putIfAbsent(key, () => []).add(exam);
      groupDates[key] = exam.sessionDate;
    }

    final keys = groups.keys.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int g = 0; g < keys.length; g++) ...[
          if (g > 0) const SizedBox(height: AppSpacing.lg),
          _buildGroupSection(
            context,
            date: groupDates[keys[g]]!,
            items: groups[keys[g]]!,
          ),
        ],
      ],
    );
  }

  Widget _buildGroupSection(
    BuildContext context, {
    required DateTime date,
    required List<Examination> items,
  }) {
    final isTodayGroup = date.month == 5 && date.day == 16;
    final badgeCount = isTodayGroup
        ? (items.length < 7 ? 7 : items.length)
        : 28;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTodayGroup ? Symbols.event_available : Symbols.history,
                  size: 18,
                  color: isTodayGroup
                      ? AppColors.secondary
                      : AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  AppDateUtils.formatFullDate(date),
                  style: AppTypography.labelMd.copyWith(
                    color: isTodayGroup
                        ? AppColors.textPrimary
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: isTodayGroup
                    ? AppColors.secondaryContainer.withValues(alpha: 0.42)
                    : AppColors.surfaceContainer,
                borderRadius: AppRadius.pillBorder,
              ),
              child: Text(
                '$badgeCount Selesai',
                style: AppTypography.caption.copyWith(
                  color: isTodayGroup
                      ? AppColors.secondary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.gutter),
          ExaminationHistoryCard(
            examination: items[i],
            onViewDetailKms: () => _showKmsDetailSheet(context, items[i]),
            onDownloadPdf: () async {
              final msg = await ref
                  .read(exportServiceProvider)
                  .downloadKmsRecord(
                    examinationId: items[i].id,
                    childName: items[i].childName,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSyncCard(SyncStatus? syncStatus) {
    final subtitle =
        syncStatus?.syncTimeLabel ??
        'Sinkronisasi terakhir: Hari ini, 11:42 WIB (Otomatis)';

    return CocoonCard(
      showThread: false,
      padding: AppSpacing.compactCardPadding,
      backgroundColor: AppColors.surfaceContainerHigh.withValues(alpha: 0.65),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.tertiaryContainer.withValues(alpha: 0.28),
            ),
            child: const Icon(
              Symbols.cloud_done,
              size: 19,
              color: AppColors.tertiaryFixed,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.syncedEppgbmTitle,
                  style: AppTypography.labelMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sinkronisasi terakhir: $subtitle',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          RotationTransition(
            turns: _syncSpinController,
            child: AppIconButton(
              icon: Symbols.sync,
              iconSize: 20,
              iconColor: AppColors.onSurfaceVariant,
              semanticLabel: AppStrings.semanticsRefreshSync,
              onPressed: _handleSyncNow,
            ),
          ),
        ],
      ),
    );
  }

  void _showKmsDetailSheet(BuildContext context, Examination exam) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rekam KMS • ${exam.childName}',
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: 4),
          Text(
            'Orang Tua: ${exam.motherName}',
            style: AppTypography.caption.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${AppDateUtils.formatFullDate(exam.sessionDate)} • Usia ${exam.childAgeMonths} Bulan',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'BB: ${exam.weightKg.toStringAsFixed(1)} kg • '
            'TB: ${exam.heightCm.toStringAsFixed(1)} cm • '
            'LK: ${exam.headCircumferenceCm.toStringAsFixed(1)} cm • '
            'LiLA: ${exam.upperArmCircumferenceCm.toStringAsFixed(1)} cm',
            style: AppTypography.bodyMdMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Status KMS: ${exam.kmsStatus.label}\nCatatan: ${exam.cadreNotes}',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryPillButton(
            label: AppStrings.closeAction,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}

class _RecapDistPill extends StatelessWidget {
  const _RecapDistPill({
    required this.label,
    required this.count,
    required this.dotColor,
    required this.valueColor,
  });

  final String label;
  final int count;
  final Color dotColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withValues(alpha: 0.65),
        borderRadius: AppRadius.defaultBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: AppTypography.headlineSm.copyWith(color: valueColor),
            ),
          ],
        ),
      ),
    );
  }
}

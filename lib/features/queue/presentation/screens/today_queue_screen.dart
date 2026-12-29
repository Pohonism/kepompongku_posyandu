import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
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
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/models/queue_entry.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../providers/queue_providers.dart';
import '../widgets/queue_card.dart';

/// Layar #6 (`antrean_balita_hari_ini`):
/// Antrean balita sesi hari ini, pencarian real-time, filter status dengan jumlah
/// dinamis, aksi lanjut pemeriksaan / panggil antrean / lihat rekam KMS.
class TodayQueueScreen extends ConsumerStatefulWidget {
  const TodayQueueScreen({super.key});

  @override
  ConsumerState<TodayQueueScreen> createState() => _TodayQueueScreenState();
}

class _TodayQueueScreenState extends ConsumerState<TodayQueueScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;
    final posyanduAsync = ref.watch(activePosyanduProvider);
    final posyanduName =
        posyanduAsync.asData?.value.shortTopBarName ?? 'Posyandu Melati 03';

    final sessionAsync = ref.watch(todaySessionBannerProvider);
    final queueViewAsync = ref.watch(filteredQueueViewProvider);
    final selectedFilter = ref.watch(selectedQueueFilterProvider);
    final searchQuery = ref.watch(queueSearchQueryProvider);

    final sessionDate =
        sessionAsync.asData?.value?.date ?? AppConfig.cadreReferenceDate;
    final dutyCadres =
        sessionAsync.asData?.value?.onDutyCadres ?? 'Bidan Siti & Kader Nita';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CadreTopBar(
        posyanduName: posyanduName,
        subtitle: AppStrings.titleCadreQueue,
        cadreInitials: user?.initials,
        onNotificationTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Antrean sesi pagi berjalan aktif.')),
          );
        },
        onAvatarTap: () => context.push(AppRoutes.cadreAccount),
      ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: AsyncStateView<FilteredQueueViewData>(
            value: queueViewAsync,
            onRetry: () => ref.invalidate(todayQueueListProvider),
            dataBuilder: (viewData) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.md,
                  AppSpacing.margin,
                  AppSpacing.xl,
                ),
                children: [
                  // 1. Banner Ringkasan Sesi Hari Ini
                  CocoonCard(
                    padding: AppSpacing.compactCardPadding,
                    threadAnchor: SilkThreadAnchor.bottomRight,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Symbols.calendar_today,
                                  size: 16,
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    AppDateUtils.formatFullDate(sessionDate)
                                        .toUpperCase(),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.secondary,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.morningSessionTitle,
                              style: AppTypography.headlineSm,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppStrings.totalTargetLabel,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '${viewData.totalCount}',
                                  style: AppTypography.displayNumberSm,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  AppStrings.toddlerUnit,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 2. Kolom Pencarian Real-time
                  AppTextField(
                    controller: _searchController,
                    hintText: AppStrings.hintSearchQueue,
                    leadingIcon: Symbols.search,
                    onChanged: (val) => ref
                        .read(queueSearchQueryProvider.notifier)
                        .updateQuery(val),
                    suffix: searchQuery.isNotEmpty
                        ? AppIconButton(
                            icon: Symbols.close,
                            iconSize: 18,
                            iconColor: AppColors.onSurfaceVariant,
                            semanticLabel: AppStrings.semanticsClearSearch,
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(queueSearchQueryProvider.notifier)
                                  .updateQuery('');
                            },
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Chip Filter Status Horizontal dengan Jumlah Dinamis
                  FilterChipRow<QueueFilterStatus>(
                    horizontalPadding: 0,
                    selectedValue: selectedFilter,
                    onSelected: (filter) => ref
                        .read(selectedQueueFilterProvider.notifier)
                        .select(filter),
                    items: [
                      FilterChipItem(
                        value: QueueFilterStatus.all,
                        label: AppStrings.filterAll,
                        count: viewData.totalCount,
                      ),
                      FilterChipItem(
                        value: QueueFilterStatus.menunggu,
                        label: AppStrings.filterWaiting,
                        count: viewData.waitingCount,
                        dotColor: AppColors.statusTerdaftar,
                      ),
                      FilterChipItem(
                        value: QueueFilterStatus.diperiksa,
                        label: AppStrings.filterExamining,
                        count: viewData.examiningCount,
                        dotColor: AppColors.statusDiperiksa,
                      ),
                      FilterChipItem(
                        value: QueueFilterStatus.selesai,
                        label: AppStrings.filterDone,
                        count: viewData.doneCount,
                        dotColor: AppColors.statusSelesai,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 4. Daftar Kartu Antrean atau Empty State Pencarian
                  if (viewData.visibleEntries.isEmpty)
                    const EmptyStateView(
                      title: AppStrings.emptyQueueSearchTitle,
                      message: AppStrings.emptyQueueSearchBody,
                      icon: Symbols.child_care,
                    )
                  else
                    for (
                      int i = 0;
                      i < viewData.visibleEntries.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.gutter),
                      QueueCard(
                        entry: viewData.visibleEntries[i],
                        onContinueExam: () => context.push(
                          AppRoutes.childExamination(
                            viewData.visibleEntries[i].id,
                          ),
                        ),
                        onCallQueue: () => _handleCallQueue(
                          context,
                          viewData.visibleEntries[i],
                        ),
                        onViewKmsRecord: () =>
                            context.go(AppRoutes.cadreHistory),
                        onMoreDetail: () => _showChildQuickSheet(
                          context,
                          viewData.visibleEntries[i],
                        ),
                      ),
                    ],

                  const SizedBox(height: AppSpacing.lg),

                  // 5. Banner Kader Bertugas Hari Ini
                  CocoonCard(
                    showThread: false,
                    padding: AppSpacing.compactCardPadding,
                    backgroundColor: AppColors.surfaceContainerHigh.withValues(
                      alpha: 0.9,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.secondaryContainer.withValues(
                              alpha: 0.8,
                            ),
                          ),
                          child: const Icon(
                            Symbols.medical_services,
                            size: 20,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.onDutyCadreToday,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                              Text(
                                dutyCadres,
                                style: AppTypography.labelMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                            const SizedBox(width: 5),
                            Text(
                              AppStrings.activeShort,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.tertiaryFixed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleCallQueue(BuildContext context, QueueEntry entry) async {
    final msg = await ref
        .read(queueCallServiceProvider)
        .callQueueEntry(
          queueNumber: entry.queueNumber,
          childName: entry.childName,
          motherName: entry.motherName,
        );
    await ref.read(queueRepositoryProvider).callQueue(entry.id);
    ref.invalidate(todayQueueListProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _showChildQuickSheet(BuildContext context, QueueEntry entry) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.queueLabel} • ${entry.childName}',
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Orang Tua: ${entry.motherName} • Usia ${entry.childAgeMonths} Bulan',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryPillButton(
            label: AppStrings.continueExamination,
            leadingIcon: Symbols.stethoscope,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(AppRoutes.childExamination(entry.id));
            },
          ),
        ],
      ),
    );
  }
}

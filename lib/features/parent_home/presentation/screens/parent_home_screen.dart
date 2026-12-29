import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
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
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/device_notification_tester_card.dart';
import '../../../../core/widgets/metric_tile.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/parent_home_providers.dart';

/// Layar #4 (`beranda_orang_tua`):
/// Ringkasan anak, ukuran terakhir, jadwal Posyandu berikutnya, pengingat WA &
/// notifikasi lokal perangkat (F6), imunisasi mendatang, dan konsultasi Kader Pembina.
class ParentHomeScreen extends ConsumerStatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  ConsumerState<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends ConsumerState<ParentHomeScreen> {
  bool _isChildDropdownExpanded = false;
  bool _isReRegistering = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;
    final dashboardAsync = ref.watch(parentHomeDashboardProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ParentTopBar(
        title: AppStrings.titleParentHome,
        userInitials: user?.initials,
        onNotificationTap: () async {
          await ref
              .read(notificationServiceProvider)
              .triggerInstantTestNotification(
                title: 'Pengingat Kunjungan Posyandu',
                body:
                    'Pengingat lokal Posyandu Melati 03 aktif. Jangan lupa membawa Buku KIA pada jadwal penimbangan berikutnya.',
              );
        },
        onAvatarTap: () => showParentProfileSheet(context, ref),
      ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: AsyncStateView<ParentHomeDashboardData>(
            value: dashboardAsync,
            onRetry: () => ref.invalidate(parentHomeDashboardProvider),
            dataBuilder: (data) => _buildContent(context, data),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ParentHomeDashboardData data) {
    final user = ref.watch(authSessionProvider).user;
    final greeting = AppDateUtils.greetingForTime();
    final parentName = user?.shortGreetingName ?? 'Ibu Nurul';
    final refDate = AppConfig.parentReferenceDate;

    final activeChild = data.activeChild;
    final ageMonths = activeChild.ageInMonthsAt(refDate);
    final ageChipLabel = AgeUtils.formatYearsMonthsCompact(ageMonths);

    final weightDelta = activeChild.weightDeltaKg;
    final weightStatusText = weightDelta != null
        ? '${weightDelta >= 0 ? '+' : ''}${weightDelta.toStringAsFixed(1)} kg dr bln lalu'
        : activeChild.kmsStatus.label;

    final session = data.nextSession;
    final countdownLabel = session != null
        ? AppDateUtils.formatCountdownLabel(
            targetDate: session.date,
            referenceDate: refDate,
          )
        : 'Terjadwal';

    final queueNumber = data.queueEntry?.queueNumber;
    final queueStatusLabel = queueNumber != null
        ? 'Status: Terdaftar (#$queueNumber)'
        : 'Status: Belum Daftar Ulang';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.margin,
        AppSpacing.md,
        AppSpacing.margin,
        AppSpacing.bottomNavClearance + AppSpacing.md,
      ),
      children: [
        // 1. Header Sapaan & Pemilih Profil Anak
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tertiaryFixed,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.tertiaryFixed,
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '$greeting, $parentName',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    label: AppStrings.semanticsSwitchChild,
                    child: InkWell(
                      borderRadius: AppRadius.mdBorder,
                      onTap: () => setState(
                        () => _isChildDropdownExpanded =
                            !_isChildDropdownExpanded,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                activeChild.fullName,
                                style: AppTypography.headlineSm,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryContainer
                                      .withValues(alpha: 0.55),
                                  borderRadius: AppRadius.pillBorder,
                                ),
                                child: Text(
                                  ageChipLabel,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondaryFixedDim,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              AnimatedRotation(
                                turns: _isChildDropdownExpanded ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 220),
                                child: const Icon(
                                  Symbols.arrow_drop_down,
                                  size: 22,
                                  color: AppColors.secondary,
                                ),
                              ),
                              if (data.children.length > 1)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiaryContainer
                                        .withValues(alpha: 0.18),
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Text(
                                    '${data.children.length} Anak',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.tertiaryFixed,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AvatarCircle(
              initials: user?.initials ?? 'NA',
              radius: 24,
              tone: AvatarTone.cocoonHalo,
              onTap: () => showParentProfileSheet(context, ref),
            ),
          ],
        ),

        // Dropdown Ganti Anak Interaktif
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: _ChildSwitcherMenu(
              children: data.children,
              activeChildId: activeChild.id,
              referenceDate: refDate,
              onSelect: (child) {
                ref
                    .read(selectedParentChildIdProvider.notifier)
                    .select(child.id);
                setState(() => _isChildDropdownExpanded = false);
              },
            ),
          ),
          crossFadeState: _isChildDropdownExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Kartu 1: Ukuran Terakhir (Luminous Hero Cocoon Card)
        CocoonCard(
          tone: CocoonCardTone.luminous,
          threadAnchor: SilkThreadAnchor.topRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.onPrimaryFixed,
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
                            const Icon(
                              Symbols.eco,
                              fill: 1,
                              size: 14,
                              color: AppColors.tertiaryFixed,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                AppStrings.growthGoodNormalBadge,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primaryFixed,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppIconButton(
                    icon: Symbols.show_chart,
                    iconSize: 19,
                    iconColor: AppColors.onPrimaryFixed,
                    backgroundColor: AppColors.onPrimaryFixed.withValues(
                      alpha: 0.07,
                    ),
                    semanticLabel: AppStrings.semanticsViewKmsChart,
                    onPressed: () => context.go(AppRoutes.childGrowth),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MetricTile(
                      label: AppStrings.labelWeightUpper,
                      value:
                          activeChild.lastWeightKg?.toStringAsFixed(1) ?? '-',
                      unit: 'kg',
                      kmsStatus: activeChild.kmsStatus,
                      customStatusText: weightStatusText,
                      leadingStatusIcon: Symbols.arrow_upward,
                      isOnLightSurface: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: MetricTile(
                      label: AppStrings.labelHeightUpper,
                      value:
                          activeChild.lastHeightCm?.toStringAsFixed(1) ?? '-',
                      unit: 'cm',
                      kmsStatus: activeChild.kmsStatus,
                      customStatusText: AppStrings.idealWhoCurve,
                      isOnLightSurface: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: AppColors.onPrimaryFixed.withValues(alpha: 0.10)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Symbols.verified,
                        size: 14,
                        color: AppColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${activeChild.lastExaminedPosyandu} • '
                          '${activeChild.lastExaminedAt != null ? AppDateUtils.formatMediumDate(activeChild.lastExaminedAt!) : '-'}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => context.go(AppRoutes.childGrowth),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        AppStrings.kiaBookLink,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.onPrimaryFixed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gutter),

        // 3. Kartu 2: Posyandu Berikutnya
        if (session != null)
          CocoonCard(
            threadAnchor: SilkThreadAnchor.bottomLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.secondaryContainer.withValues(
                              alpha: 0.60,
                            ),
                          ),
                          child: const Icon(
                            Symbols.event_available,
                            fill: 1,
                            size: 20,
                            color: AppColors.secondaryFixed,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            AppStrings.nextPosyanduTitle,
                            style: AppTypography.headlineSm,
                          ),
                        ),
                      ],
                    ),
                    StatusChip(
                      variant: StatusChipVariant.diperiksa,
                      leadingIcon: Symbols.hourglass_top,
                      customLabel: countdownLabel,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Blok tanggal & lokasi
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh.withValues(
                      alpha: 0.60,
                    ),
                    borderRadius: AppRadius.lgBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Symbols.calendar_month,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppDateUtils.formatFullDate(session.date),
                                    style: AppTypography.labelMd.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Pukul ${session.startTime} – ${session.endTime} WIB',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Symbols.location_on,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data.posyandu.name,
                                    style: AppTypography.labelMd.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    data.posyandu.address,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.onSurfaceVariant,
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
                const SizedBox(height: AppSpacing.md),

                // Status antrean terdaftar + estimasi jam
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: 6,
                  children: [
                    StatusChip(
                      variant: StatusChipVariant.terdaftar,
                      customLabel: queueStatusLabel,
                    ),
                    Text(
                      'Estimasi jam 09:15 WIB',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Switch Ingatkan via WhatsApp
                ToggleRow(
                  label: AppStrings.remindViaWhatsapp,
                  leadingIcon: Symbols.chat,
                  leadingIconColor: AppColors.tertiaryFixed,
                  backgroundColor: AppColors.surfaceContainerLowest.withValues(
                    alpha: 0.55,
                  ),
                  value: data.whatsappReminderEnabled,
                  onChanged: (enabled) async {
                    final parentId = user?.id ?? 'usr-parent-01';
                    await ref
                        .read(childRepositoryProvider)
                        .setWhatsappReminderEnabled(
                          parentId: parentId,
                          enabled: enabled,
                        );
                    await ref
                        .read(whatsAppServiceProvider)
                        .scheduleHMinus2Reminder(
                          phoneNumber: user?.phone ?? '081234567890',
                          childName: activeChild.fullName,
                          sessionDate: session.date,
                          enabled: enabled,
                        );
                    ref.invalidate(parentHomeDashboardProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            enabled
                                ? 'Pengingat WhatsApp H-2 diaktifkan untuk ${activeChild.fullName}.'
                                : 'Pengingat WhatsApp H-2 dinonaktifkan.',
                          ),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Tombol Daftar Ulang Kunjungan
                PrimaryPillButton(
                  label: AppStrings.reRegisterVisit,
                  leadingIcon: Symbols.assignment_turned_in,
                  isLoading: _isReRegistering,
                  loadingLabel: AppStrings.saving,
                  onPressed: () async {
                    setState(() => _isReRegistering = true);
                    try {
                      final entry = await ref
                          .read(childRepositoryProvider)
                          .reRegisterNextVisit(
                            childId: activeChild.id,
                            sessionId: session.id,
                          );
                      ref.invalidate(parentHomeDashboardProvider);
                      await ref
                          .read(notificationServiceProvider)
                          .triggerInstantTestNotification(
                            title:
                                'Terdaftar di Antrean #${entry.queueNumber}',
                            body:
                                '${activeChild.fullName} berstatus MENUNGGU pada sesi ${AppDateUtils.formatMediumDate(session.date)}.',
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${activeChild.fullName} terdaftar pada antrean #${entry.queueNumber} (${AppDateUtils.formatMediumDate(session.date)}).',
                            ),
                          ),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() => _isReRegistering = false);
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.gutter),

        // 4. Kartu 3: Imunisasi Mendatang
        if (data.upcomingImmunization != null) ...[
          CocoonCard(
            showThread: false,
            padding: AppSpacing.compactCardPadding,
            onTap: () => context.go(AppRoutes.childGrowth),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer.withValues(alpha: 0.55),
                    borderRadius: AppRadius.lgBorder,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.2),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Symbols.vaccines,
                    fill: 1,
                    size: 22,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.upcomingImmunization!.name,
                        style: AppTypography.labelLg,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.upcomingImmunization!.upcomingScheduleNote ??
                            data.upcomingImmunization!.description,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const StatusChip(
                  variant: StatusChipVariant.mendatang,
                  showIndicator: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gutter),
        ],

        // 5. Baris Kader Pembina + Konsultasi WhatsApp
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow.withValues(alpha: 0.65),
            borderRadius: AppRadius.lgBorder,
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Symbols.volunteer_activism,
                  size: 18,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      children: [
                        const TextSpan(text: AppStrings.superviseCadrePrefix),
                        TextSpan(
                          text: data.posyandu.assignedMidwifeName,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  borderRadius: AppRadius.defaultBorder,
                  onTap: () async {
                    final msg = await ref
                        .read(contactServiceProvider)
                        .openCadreConsultation(
                          midwifeName: data.posyandu.assignedMidwifeName,
                          childName: activeChild.fullName,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(msg)));
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.consultationAction,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.secondaryFixed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Symbols.chevron_right,
                            size: 16,
                            color: AppColors.secondaryFixed,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gutter),

        // 6. Panel Uji Fitur Perangkat (F6: Notifikasi Lokal Pop-up & WhatsApp)
        DeviceNotificationTesterCard(
          roleLabel: 'Orang Tua',
          defaultWhatsapp: user?.phone ?? '081234567890',
          sampleSubjectName: activeChild.fullName,
        ),
      ],
    );
  }
}

class _ChildSwitcherMenu extends StatelessWidget {
  const _ChildSwitcherMenu({
    required this.children,
    required this.activeChildId,
    required this.referenceDate,
    required this.onSelect,
  });

  final List<Child> children;
  final String activeChildId;
  final DateTime referenceDate;
  final ValueChanged<Child> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.92),
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: AppColors.cocoonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 4),
              _buildItem(children[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItem(Child child) {
    final isSelected = child.id == activeChildId;
    final ageLabel = AgeUtils.formatYearsMonthsCompact(
      child.ageInMonthsAt(referenceDate),
    );

    return Material(
      color: isSelected
          ? AppColors.surfaceContainerHighest.withValues(alpha: 0.7)
          : Colors.transparent,
      borderRadius: AppRadius.mdBorder,
      child: InkWell(
        borderRadius: AppRadius.mdBorder,
        onTap: () => onSelect(child),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(
                  child.gender == Gender.male ? Symbols.face : Symbols.face_2,
                  fill: isSelected ? 1 : 0,
                  size: 20,
                  color: isSelected
                      ? AppColors.secondary
                      : AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${child.fullName} ($ageLabel)',
                    style: AppTypography.labelMd.copyWith(
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Symbols.check_circle,
                    size: 18,
                    color: AppColors.tertiaryFixed,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showParentProfileSheet(BuildContext context, WidgetRef ref) {
  final user = ref.read(authSessionProvider).user;

  showCocoonBottomSheet<void>(
    context: context,
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AvatarCircle(
              initials: user?.initials ?? 'NA',
              radius: 26,
              tone: AvatarTone.cocoonHalo,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.fullName ?? 'Ibu Nurul Aini',
                    style: AppTypography.headlineSm,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'WhatsApp: ${user?.phone ?? '081234567890'}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        DangerPillButton(
          label: AppStrings.logoutButton,
          leadingIcon: Symbols.logout,
          onPressed: () async {
            Navigator.of(sheetContext).pop();
            final confirmed = await showCocoonDialog<bool>(
              context: context,
              icon: Symbols.logout,
              iconColor: AppColors.error,
              title: AppStrings.logoutConfirmTitle,
              message: AppStrings.logoutConfirmBody,
              actions: [
                GhostPillButton(
                  label: AppStrings.cancelAction,
                  expand: false,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(false),
                ),
                DangerPillButton(
                  label: AppStrings.logoutButton,
                  expand: false,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(true),
                ),
              ],
            );
            if (confirmed == true) {
              await ref.read(authSessionProvider.notifier).logout();
            }
          },
        ),
      ],
    ),
  );
}

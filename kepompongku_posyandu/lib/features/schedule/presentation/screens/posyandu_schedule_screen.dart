import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../providers/schedule_providers.dart';
import '../widgets/session_card.dart';

/// Layar #8 (`jadwal_posyandu`):
/// Daftar sesi Posyandu per bulan (navigator bulan, sesi hari ini & mendatang,
/// siaran notifikasi, info pengingat H-2, serta bottom sheet tambah jadwal baru).
class PosyanduScheduleScreen extends ConsumerWidget {
  const PosyanduScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final posyanduAsync = ref.watch(activePosyanduProvider);
    final posyanduName =
        posyanduAsync.asData?.value.shortTopBarName ?? 'Posyandu Melati 03';

    final currentMonth = ref.watch(scheduleMonthProvider);
    final sessionsAsync = ref.watch(monthlySessionsProvider);
    final countInMonth = sessionsAsync.asData?.value.length ?? 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CadreTopBar(
        posyanduName: posyanduName,
        subtitle: AppStrings.titleSchedule,
        cadreInitials: user?.initials,
        onNotificationTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pengingat otomatis H-2 berjalan aktif.'),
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
              // 1. Navigator Bulan (◀ Mei 2024 ▶)
              CocoonCard(
                padding: AppSpacing.compactCardPadding,
                threadAnchor: SilkThreadAnchor.bottomRight,
                child: Row(
                  children: [
                    AppIconButton(
                      icon: Symbols.chevron_left,
                      iconColor: AppColors.onSurfaceVariant,
                      backgroundColor: AppColors.surfaceContainer.withValues(
                        alpha: 0.65,
                      ),
                      semanticLabel: AppStrings.semanticsPrevMonth,
                      onPressed: () => ref
                          .read(scheduleMonthProvider.notifier)
                          .previousMonth(),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Symbols.calendar_month,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  AppDateUtils.formatMonthYear(currentMonth),
                                  textAlign: TextAlign.center,
                                  style: AppTypography.headlineSm,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.secondaryFixed,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '$countInMonth Jadwal Terdaftar Bulan Ini',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.85,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppIconButton(
                      icon: Symbols.chevron_right,
                      iconColor: AppColors.onSurfaceVariant,
                      backgroundColor: AppColors.surfaceContainer.withValues(
                        alpha: 0.65,
                      ),
                      semanticLabel: AppStrings.semanticsNextMonth,
                      onPressed: () =>
                          ref.read(scheduleMonthProvider.notifier).nextMonth(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 2. Daftar Sesi Bulan Ini
              AsyncStateView<List<PosyanduSession>>(
                value: sessionsAsync,
                skeletonCount: 2,
                skeletonHeight: 240,
                onRetry: () => ref.invalidate(monthlySessionsProvider),
                dataBuilder: (sessions) {
                  if (sessions.isEmpty) {
                    return const EmptyStateView(
                      icon: Symbols.event_busy,
                      title: 'Belum Ada Jadwal Terdaftar',
                      message: 'Tambahkan jadwal sesi penimbangan atau imunisasi baru untuk bulan ini.',
                    );
                  }

                  return Column(
                    children: [
                      for (int i = 0; i < sessions.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.gutter),
                        SessionCard(
                          session: sessions[i],
                          onOpenQueue: () => context.go(AppRoutes.cadreQueue),
                          onSendNotification: () async {
                            final msg = await ref
                                .read(notificationServiceProvider)
                                .sendSessionBroadcast(
                                  sessionId: sessions[i].id,
                                  sessionTitle: sessions[i].title,
                                  recipientCount:
                                      sessions[i].registeredParentCount,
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
                },
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 3. Banner Info Pengingat Otomatis H-2
              const InfoBanner(
                icon: Symbols.mark_chat_unread,
                title: AppStrings.autoReminderActiveTitle,
                message: AppStrings.autoReminderActiveBody,
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 4. Tombol Tambah Jadwal Posyandu Baru
              GhostPillButton(
                label: AppStrings.addNewScheduleAction,
                leadingIcon: Symbols.add_circle,
                minHeight: 50,
                onPressed: () => _openAddScheduleSheet(
                  context,
                  ref,
                  initialMonth: currentMonth,
                  posyanduId:
                      posyanduAsync.asData?.value.id ??
                      MockDataStore.defaultPosyanduId,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddScheduleSheet(
    BuildContext context,
    WidgetRef ref, {
    required DateTime initialMonth,
    required String posyanduId,
  }) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (_) => _AddScheduleFormSheet(
        initialMonth: initialMonth,
        posyanduId: posyanduId,
      ),
    );
  }
}

class _AddScheduleFormSheet extends ConsumerStatefulWidget {
  const _AddScheduleFormSheet({
    required this.initialMonth,
    required this.posyanduId,
  });

  final DateTime initialMonth;
  final String posyanduId;

  @override
  ConsumerState<_AddScheduleFormSheet> createState() =>
      _AddScheduleFormSheetState();
}

class _AddScheduleFormSheetState extends ConsumerState<_AddScheduleFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _dateCtrl = TextEditingController();
  final TextEditingController _startCtrl = TextEditingController(text: '08:30');
  final TextEditingController _endCtrl = TextEditingController(text: '11:30');
  final TextEditingController _locationCtrl = TextEditingController(
    text: 'Balai Warga RW 05, Mekarwangi',
  );
  final TextEditingController _servicesCtrl = TextEditingController(
    text: 'Penimbangan rutin, Imunisasi, & Edukasi MPASI',
  );

  late DateTime _selectedDate = DateTime(
    widget.initialMonth.year,
    widget.initialMonth.month,
    25,
  );
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = AppDateUtils.formatInputDate(_selectedDate);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _locationCtrl.dispose();
    _servicesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2027, 12, 31),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text = AppDateUtils.formatInputDate(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final newSession = PosyanduSession(
        id: 'ses-${DateTime.now().millisecondsSinceEpoch}',
        posyanduId: widget.posyanduId,
        title: _titleCtrl.text.trim(),
        date: _selectedDate,
        startTime: _startCtrl.text.trim(),
        endTime: _endCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        services: _servicesCtrl.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        status: SessionStatus.upcoming,
        targetCount: 30,
        attendedCount: 0,
        registeredParentCount: 0,
      );

      await ref.read(sessionRepositoryProvider).createSession(newSession);
      ref.invalidate(monthlySessionsProvider);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Jadwal "${newSession.title}" (${AppDateUtils.formatMediumDate(_selectedDate)}) berhasil ditambahkan.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.addScheduleSheetTitle,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _titleCtrl,
            label: 'Judul Sesi Posyandu',
            hintText: 'Contoh: Posyandu Balita & Kelas Ibu',
            validator: AppValidators.requiredField,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _dateCtrl,
            label: 'Tanggal Pelaksanaan',
            readOnly: true,
            onTap: _pickDate,
            suffix: const Icon(
              Symbols.calendar_today,
              color: AppColors.mutedPeriwinkle,
            ),
            validator: AppValidators.requiredField,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _startCtrl,
                  label: 'Jam Mulai',
                  validator: AppValidators.requiredField,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: _endCtrl,
                  label: 'Jam Selesai',
                  validator: AppValidators.requiredField,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _locationCtrl,
            label: 'Lokasi Posyandu',
            validator: AppValidators.requiredField,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _servicesCtrl,
            label: 'Layanan Terjadwal',
            maxLines: 2,
            validator: AppValidators.requiredField,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryPillButton(
            label: AppStrings.saveAction,
            isLoading: _submitting,
            loadingLabel: AppStrings.saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

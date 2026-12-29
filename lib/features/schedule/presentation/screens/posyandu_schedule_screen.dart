import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../providers/schedule_providers.dart';
import '../widgets/session_card.dart';

/// Layar #8 (`jadwal_posyandu`):
/// CRUD Lengkap Data Master Jadwal Sesi Posyandu (Create, Read, Update, Delete — F2),
/// siaran notifikasi lokal, serta kartu Data Referensi Vaksin Imunisasi Wajib Kemenkes RI.
class PosyanduScheduleScreen extends ConsumerWidget {
  const PosyanduScheduleScreen({super.key});

  static const List<({String code, String name, String schedule})>
  _kemenkesVaccineReferences = [
    (code: 'HB-0', name: 'Hepatitis B (HB-0)', schedule: 'Usia 0 Bulan (< 24 Jam)'),
    (code: 'BCG-P1', name: 'BCG & Polio Tetes 1', schedule: 'Usia 1 Bulan'),
    (
      code: 'DPT1',
      name: 'DPT-HB-Hib 1 & Polio 2',
      schedule: 'Usia 2 Bulan',
    ),
    (
      code: 'DPT2',
      name: 'DPT-HB-Hib 2 & Polio 3',
      schedule: 'Usia 3 Bulan',
    ),
    (
      code: 'DPT3',
      name: 'DPT-HB-Hib 3, Polio 4 & IPV',
      schedule: 'Usia 4 Bulan',
    ),
    (
      code: 'CR-1',
      name: 'Campak-Rubella (MR)',
      schedule: 'Usia 9 Bulan & Booster 18 Bulan',
    ),
  ];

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
        onNotificationTap: () async {
          await ref
              .read(notificationServiceProvider)
              .triggerInstantTestNotification(
                title: 'Pengingat Jadwal Posyandu Aktif',
                body:
                    'Terdapat $countInMonth jadwal sesi terdaftar pada ${AppDateUtils.formatMonthYear(currentMonth)}.',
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
              // 1. Navigator Bulan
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

              // 2. Daftar Sesi Bulan Ini (Read, Update, Delete)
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
                      message:
                          'Tambahkan jadwal sesi penimbangan atau imunisasi baru untuk bulan ini.',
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
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          },
                          onEdit: () => _openScheduleSheet(
                            context,
                            ref,
                            initialMonth: currentMonth,
                            posyanduId: sessions[i].posyanduId,
                            existingSession: sessions[i],
                          ),
                          onDelete: () =>
                              _confirmDeleteSession(context, ref, sessions[i]),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 3. Tombol Tambah Jadwal Posyandu Baru (Create)
              GhostPillButton(
                label: AppStrings.addNewScheduleAction,
                leadingIcon: Symbols.add_circle,
                minHeight: 50,
                onPressed: () => _openScheduleSheet(
                  context,
                  ref,
                  initialMonth: currentMonth,
                  posyanduId:
                      posyanduAsync.asData?.value.id ??
                      MockDataStore.defaultPosyanduId,
                ),
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 4. Banner Info Pengingat Otomatis H-2
              const InfoBanner(
                icon: Symbols.mark_chat_unread,
                title: AppStrings.autoReminderActiveTitle,
                message: AppStrings.autoReminderActiveBody,
              ),
              const SizedBox(height: AppSpacing.gutter),

              // 5. Data Referensi Read-Only (F2: 1 Data Referensi yang cukup ditampilkan)
              CocoonCard(
                showThread: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.secondaryContainer.withValues(
                              alpha: 0.55,
                            ),
                          ),
                          child: const Icon(
                            Symbols.vaccines,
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
                                'Referensi Imunisasi Dasar Kemenkes RI',
                                style: AppTypography.labelLg,
                              ),
                              Text(
                                'Data referensi nasional layanan vaksinasi Posyandu',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final vac in _kemenkesVaccineReferences) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerHigh,
                                borderRadius: AppRadius.pillBorder,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                child: Text(
                                  vac.code,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.tertiaryFixed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                vac.name,
                                style: AppTypography.labelMd,
                              ),
                            ),
                            Text(
                              vac.schedule,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openScheduleSheet(
    BuildContext context,
    WidgetRef ref, {
    required DateTime initialMonth,
    required String posyanduId,
    PosyanduSession? existingSession,
  }) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (_) => _ScheduleFormSheet(
        initialMonth: initialMonth,
        posyanduId: posyanduId,
        existingSession: existingSession,
      ),
    );
  }

  Future<void> _confirmDeleteSession(
    BuildContext context,
    WidgetRef ref,
    PosyanduSession session,
  ) async {
    final confirmed = await showCocoonDialog<bool>(
      context: context,
      icon: Symbols.delete,
      iconColor: AppColors.error,
      title: 'Hapus Jadwal Posyandu?',
      message:
          'Jadwal "${session.title}" pada ${AppDateUtils.formatMediumDate(session.date)} akan dihapus dari daftar jadwal aktif.',
      actions: [
        GhostPillButton(
          label: AppStrings.cancelAction,
          expand: false,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
        ),
        DangerPillButton(
          label: 'Hapus Jadwal',
          expand: false,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );

    if (confirmed == true) {
      await ref.read(sessionRepositoryProvider).deleteSession(session.id);
      ref.invalidate(monthlySessionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Jadwal "${session.title}" berhasil dihapus.'),
          ),
        );
      }
    }
  }
}

class _ScheduleFormSheet extends ConsumerStatefulWidget {
  const _ScheduleFormSheet({
    required this.initialMonth,
    required this.posyanduId,
    this.existingSession,
  });

  final DateTime initialMonth;
  final String posyanduId;
  final PosyanduSession? existingSession;

  @override
  ConsumerState<_ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends ConsumerState<_ScheduleFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _servicesCtrl;
  late final TextEditingController _targetCtrl;

  late DateTime _selectedDate;
  late SessionStatus _selectedStatus;
  bool _submitting = false;

  bool get _isEdit => widget.existingSession != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSession;
    _selectedDate =
        existing?.date ??
        DateTime(widget.initialMonth.year, widget.initialMonth.month, 25);
    _selectedStatus = existing?.status ?? SessionStatus.upcoming;

    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _dateCtrl = TextEditingController(
      text: AppDateUtils.formatInputDate(_selectedDate),
    );
    _startCtrl = TextEditingController(text: existing?.startTime ?? '08:30');
    _endCtrl = TextEditingController(text: existing?.endTime ?? '11:30');
    _locationCtrl = TextEditingController(
      text: existing?.location ?? 'Balai Warga RW 05, Mekarwangi',
    );
    _servicesCtrl = TextEditingController(
      text:
          existing?.servicesJoined ??
          'Penimbangan rutin, Imunisasi, & Edukasi MPASI',
    );
    _targetCtrl = TextEditingController(
      text: '${existing?.targetCount ?? 30}',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _locationCtrl.dispose();
    _servicesCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2028, 12, 31),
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
      final parsedTarget = int.tryParse(_targetCtrl.text.trim()) ?? 30;
      final services = _servicesCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (_isEdit) {
        final updated = widget.existingSession!.copyWith(
          title: _titleCtrl.text.trim(),
          date: _selectedDate,
          startTime: _startCtrl.text.trim(),
          endTime: _endCtrl.text.trim(),
          location: _locationCtrl.text.trim(),
          services: services,
          targetCount: parsedTarget,
          status: _selectedStatus,
        );
        await ref.read(sessionRepositoryProvider).updateSession(updated);
      } else {
        final newSession = PosyanduSession(
          id: 'ses-${DateTime.now().millisecondsSinceEpoch}',
          posyanduId: widget.posyanduId,
          title: _titleCtrl.text.trim(),
          date: _selectedDate,
          startTime: _startCtrl.text.trim(),
          endTime: _endCtrl.text.trim(),
          location: _locationCtrl.text.trim(),
          services: services,
          status: _selectedStatus,
          targetCount: parsedTarget,
          attendedCount: 0,
          registeredParentCount: 0,
        );
        await ref.read(sessionRepositoryProvider).createSession(newSession);
      }

      ref.invalidate(monthlySessionsProvider);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Jadwal "${_titleCtrl.text.trim()}" berhasil diperbarui.'
                  : 'Jadwal "${_titleCtrl.text.trim()}" (${AppDateUtils.formatMediumDate(_selectedDate)}) berhasil ditambahkan.',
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
            _isEdit ? 'Ubah Jadwal Sesi Posyandu' : AppStrings.addScheduleSheetTitle,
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
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppTextField(
                  controller: _locationCtrl,
                  label: 'Lokasi Posyandu',
                  validator: AppValidators.requiredField,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: _targetCtrl,
                  label: 'Target Balita',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: AppValidators.requiredField,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _servicesCtrl,
            label: 'Layanan Terjadwal',
            maxLines: 2,
            validator: AppValidators.requiredField,
          ),
          if (_isEdit) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Status Sesi',
              style: AppTypography.labelMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedPill<SessionStatus>(
              enclosedTrack: false,
              selectedValue: _selectedStatus,
              onChanged: (s) => setState(() => _selectedStatus = s),
              options: const [
                SegmentedPillOption(
                  value: SessionStatus.upcoming,
                  label: 'Terjadwal',
                ),
                SegmentedPillOption(
                  value: SessionStatus.active,
                  label: 'Aktif',
                ),
                SegmentedPillOption(
                  value: SessionStatus.finished,
                  label: 'Selesai',
                ),
              ],
            ),
          ],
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

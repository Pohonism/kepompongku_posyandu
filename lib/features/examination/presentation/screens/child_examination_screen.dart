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
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/queue_entry.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../child_growth/presentation/providers/child_growth_providers.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../../../queue/presentation/providers/queue_providers.dart';
import '../providers/examination_providers.dart';
import '../widgets/measurement_input_card.dart';

/// Layar #7 (`pemeriksaan_balita`):
/// Formulir pemeriksaan antropometri (BB, TB, LK, LiLA), penilaian status & selisih
/// otomatis real-time (`GrowthAssessmentService`), imunisasi, suplementasi, catatan,
/// simpan selesai & simpan sementara, serta proteksi keluar tanpa menyimpan.
class ChildExaminationScreen extends ConsumerStatefulWidget {
  const ChildExaminationScreen({super.key, required this.queueEntryId});

  final String queueEntryId;

  @override
  ConsumerState<ChildExaminationScreen> createState() =>
      _ChildExaminationScreenState();
}

class _ChildExaminationScreenState
    extends ConsumerState<ChildExaminationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _bbCtrl = TextEditingController();
  final TextEditingController _tbCtrl = TextEditingController();
  final TextEditingController _lkCtrl = TextEditingController();
  final TextEditingController _lilaCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  bool _initialized = false;
  bool _hasUnsavedChanges = false;
  bool _isSaving = false;
  String _selectedVaccine = '';
  final Set<Supplement> _selectedSupplements = {Supplement.vitaminA};

  @override
  void dispose() {
    _bbCtrl.dispose();
    _tbCtrl.dispose();
    _lkCtrl.dispose();
    _lilaCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _initializeOnce(ExaminationFormBootstrap bootstrap) {
    if (_initialized) return;
    _initialized = true;

    final existing = bootstrap.existingOrDraft;
    final entry = bootstrap.queueEntry;

    _bbCtrl.text =
        (existing?.weightKg ??
                (entry.lastWeightKg != null ? entry.lastWeightKg! + 0.3 : 12.4))
            .toStringAsFixed(1);
    _tbCtrl.text =
        (existing?.heightCm ??
                (entry.lastLengthCm != null ? entry.lastLengthCm! + 1.0 : 88.5))
            .toStringAsFixed(1);
    _lkCtrl.text =
        (existing?.headCircumferenceCm ??
                (entry.lastHeadCircumferenceCm != null
                    ? entry.lastHeadCircumferenceCm! + 0.4
                    : 48.2))
            .toStringAsFixed(1);
    _lilaCtrl.text = (existing?.upperArmCircumferenceCm ?? 15.0)
        .toStringAsFixed(1);

    _notesCtrl.text = existing?.cadreNotes ?? 'Pertumbuhan anak sangat baik sesuai kurva WHO. Nafsu makan terjaga, ASI diteruskan hingga selesai 24 bln.';

    final options = bootstrap.vaccineOptions;
    if (existing?.immunizationGiven != null &&
        options.contains(existing!.immunizationGiven)) {
      _selectedVaccine = existing.immunizationGiven!;
    } else if (entry.scheduledImmunization != null &&
        options.contains(entry.scheduledImmunization)) {
      _selectedVaccine = entry.scheduledImmunization!;
    } else if (options.isNotEmpty) {
      _selectedVaccine = options.first;
    }

    if (existing != null) {
      _selectedSupplements
        ..clear()
        ..addAll(existing.supplements);
    }
  }

  void _markDirty([String? _]) {
    setState(() => _hasUnsavedChanges = true);
  }

  Future<void> _handleBackAttempt(ExaminationFormBootstrap? bootstrap) async {
    if (!_hasUnsavedChanges || _isSaving) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.cadreQueue);
      }
      return;
    }

    final action = await showCocoonDialog<String>(
      context: context,
      icon: Symbols.warning,
      iconColor: AppColors.statusDiperiksa,
      title: AppStrings.discardExamChangesTitle,
      message: AppStrings.discardExamChangesBody,
      actions: [
        GhostPillButton(
          label: AppStrings.cancelAction,
          expand: false,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop('cancel'),
        ),
        if (bootstrap != null)
          GhostPillButton(
            label: AppStrings.saveDraftAction,
            expand: false,
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pop('draft'),
          ),
        DangerPillButton(
          label: AppStrings.exitWithoutSaving,
          expand: false,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop('discard'),
        ),
      ],
    );

    if (!mounted) return;
    if (action == 'draft' && bootstrap != null) {
      await _save(bootstrap, isDraft: true, popAfterSave: true);
    } else if (action == 'discard') {
      setState(() => _hasUnsavedChanges = false);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.cadreQueue);
      }
    }
  }

  Future<void> _confirmAndSaveFinal(ExaminationFormBootstrap bootstrap) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final confirmed = await showCocoonDialog<bool>(
      context: context,
      icon: Symbols.check_circle,
      iconColor: AppColors.etherealMint,
      title: AppStrings.confirmFinishExamTitle,
      message: AppStrings.confirmFinishExamBody,
      actions: [
        GhostPillButton(
          label: AppStrings.cancelAction,
          expand: false,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
        ),
        PrimaryPillButton(
          label: AppStrings.confirmAction,
          expand: false,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );

    if (confirmed == true && mounted) {
      await _save(bootstrap, isDraft: false, popAfterSave: true);
    }
  }

  Future<void> _save(
    ExaminationFormBootstrap bootstrap, {
    required bool isDraft,
    required bool popAfterSave,
  }) async {
    if (!isDraft && !(_formKey.currentState?.validate() ?? false)) return;

    final entry = bootstrap.queueEntry;
    final bb = AppValidators.parseDecimal(_bbCtrl.text) ?? 0.0;
    final tb = AppValidators.parseDecimal(_tbCtrl.text) ?? 0.0;
    final lk = AppValidators.parseDecimal(_lkCtrl.text) ?? 0.0;
    final lila = AppValidators.parseDecimal(_lilaCtrl.text) ?? 0.0;

    final assessment = ref
        .read(growthAssessmentServiceProvider)
        .assess(
          ageMonths: entry.childAgeMonths,
          gender: entry.childGender,
          weightKg: bb,
          prevWeightKg: entry.lastWeightKg,
          heightCm: tb,
          prevHeightCm: entry.lastLengthCm,
          headCircumferenceCm: lk,
          upperArmCircumferenceCm: lila,
        );

    final noVaccine = _selectedVaccine.toLowerCase().contains(
      'tidak ada imunisasi',
    );

    final exam = Examination(
      id: bootstrap.existingOrDraft?.id ?? 'exam-${entry.id}',
      childId: entry.childId,
      childName: entry.childName,
      childAgeMonths: entry.childAgeMonths,
      motherName: entry.motherName,
      childNikMasked: entry.childNikMasked,
      sessionId: entry.sessionId,
      sessionDate: AppConfig.cadreReferenceDate,
      queueEntryId: entry.id,
      weightKg: bb,
      prevWeightKg: entry.lastWeightKg,
      heightCm: tb,
      prevHeightCm: entry.lastLengthCm,
      headCircumferenceCm: lk,
      upperArmCircumferenceCm: lila,
      immunizationGiven: noVaccine ? null : _selectedVaccine,
      supplements: _selectedSupplements.toList(),
      cadreNotes: _notesCtrl.text.trim(),
      recommendationNote: assessment.kmsStatus != GrowthStatus.garisHijau
          ? 'Rujuk Konseling MPASI Puskesmas & jadwalkan evaluasi gizi 2 minggu ke depan.'
          : null,
      kmsStatus: assessment.kmsStatus,
      lkStatus: assessment.lkStatus,
      lilaStatus: assessment.lilaStatus,
      examinedBy: const ['Bidan Siti', 'Kader Nita'],
      isDraft: isDraft,
      createdAt: DateTime.now(),
    );

    setState(() => _isSaving = true);
    try {
      await ref.read(examinationRepositoryProvider).saveExamination(exam);
      ref.invalidate(todayQueueListProvider);
      ref.invalidate(rawExaminationHistoryProvider);
      ref.invalidate(examinationHistoryListProvider);
      ref.invalidate(historyMonthlySummaryProvider);
      ref.invalidate(parentHomeDashboardProvider);
      ref.invalidate(childGrowthScreenDataProvider);

      if (!isDraft) {
        await ref
            .read(notificationServiceProvider)
            .triggerInstantTestNotification(
              title: 'Pemeriksaan Selesai: ${entry.childName}',
              body:
                  'BB ${bb.toStringAsFixed(1)} kg • TB ${tb.toStringAsFixed(1)} cm (${assessment.kmsStatus.label}). Status antrean diperbarui ke Selesai.',
            );
      }

      if (!mounted) return;
      setState(() => _hasUnsavedChanges = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDraft
                ? 'Draft pemeriksaan ${entry.childName} berhasil disimpan sementara.'
                : 'Pemeriksaan ${entry.childName} (${entry.queueLabel}) selesai disimpan.',
          ),
        ),
      );
      if (popAfterSave) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.cadreQueue);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;
    final asyncBootstrap = ref.watch(
      examinationBootstrapProvider(widget.queueEntryId),
    );
    final bootstrapData = asyncBootstrap.asData?.value;

    return PopScope(
      canPop: !_hasUnsavedChanges || _isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackAttempt(bootstrapData);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppStackTopBar(
          title: AppStrings.titleChildExam,
          onBack: () => _handleBackAttempt(bootstrapData),
          trailing: AvatarCircle(
            initials: user?.initials,
            onTap: () => context.push(AppRoutes.cadreAccount),
          ),
        ),
        body: AppBackground(
          child: SafeArea(
            bottom: false,
            child: AsyncStateView<ExaminationFormBootstrap>(
              value: asyncBootstrap,
              onRetry: () => ref.invalidate(
                examinationBootstrapProvider(widget.queueEntryId),
              ),
              dataBuilder: (bootstrap) {
                _initializeOnce(bootstrap);
                return _buildForm(context, bootstrap);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, ExaminationFormBootstrap bootstrap) {
    final QueueEntry entry = bootstrap.queueEntry;
    final assessment = ref
        .watch(growthAssessmentServiceProvider)
        .assess(
          ageMonths: entry.childAgeMonths,
          gender: entry.childGender,
          weightKg: AppValidators.parseDecimal(_bbCtrl.text),
          prevWeightKg: entry.lastWeightKg,
          heightCm: AppValidators.parseDecimal(_tbCtrl.text),
          prevHeightCm: entry.lastLengthCm,
          headCircumferenceCm: AppValidators.parseDecimal(_lkCtrl.text),
          upperArmCircumferenceCm: AppValidators.parseDecimal(_lilaCtrl.text),
        );

    final weightBadgeColor = switch (assessment.kmsStatus) {
      GrowthStatus.garisHijau => AppColors.tertiaryFixed,
      GrowthStatus.garisKuning => AppColors.statusDiperiksa,
      GrowthStatus.perluPerhatian => AppColors.error,
    };

    final lilaBadgeColor = switch (assessment.lilaStatus) {
      LilaStatus.pitaHijau => AppColors.tertiaryFixed,
      LilaStatus.pitaKuning => AppColors.statusDiperiksa,
      LilaStatus.pitaMerah => AppColors.error,
    };

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.margin,
          AppSpacing.md,
          AppSpacing.margin,
          AppSpacing.xl,
        ),
        children: [
          // Baris konteks Meja 2-4 & lencana Antrean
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
                    Symbols.graph_4,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AppStrings.desk2To4Label,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.tertiaryContainer,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ANTREAN ${entry.queueLabel}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // 1. Kartu Profil Balita & Snapshot Bulan Lalu
          CocoonCard(
            threadAnchor: SilkThreadAnchor.bottomRight,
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
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                entry.childName,
                                style: AppTypography.headlineMd,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: AppRadius.pillBorder,
                                ),
                                child: Text(
                                  '${entry.childGender.label} • ${entry.childAgeMonths} Bln',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Orang Tua: ${entry.motherName}'
                            '${entry.childNikMasked != null ? ' • NIK: ${entry.childNikMasked}' : ''}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: AppRadius.mdBorder,
                      ),
                      child: const Icon(
                        Symbols.child_care,
                        size: 26,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: AppRadius.defaultBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _PrevSnapshotCell(
                            label: AppStrings.prevWeightShort,
                            value:
                                entry.lastWeightKg?.toStringAsFixed(1) ?? '-',
                            unit: 'kg',
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.surfaceVariant,
                        ),
                        Expanded(
                          child: _PrevSnapshotCell(
                            label: AppStrings.prevHeightShort,
                            value:
                                entry.lastLengthCm?.toStringAsFixed(1) ?? '-',
                            unit: 'cm',
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.surfaceVariant,
                        ),
                        Expanded(
                          child: _PrevSnapshotCell(
                            label: AppStrings.prevHeadShort,
                            value:
                                entry.lastHeadCircumferenceCm?.toStringAsFixed(
                                  1,
                                ) ??
                                '-',
                            unit: 'cm',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Pengukuran Fisik (Kalkulasi Otomatis Real-Time)
          const SectionHeader(
            title: AppStrings.physicalMeasurementTitle,
            leadingIcon: Symbols.vital_signs,
            trailingText: AppStrings.kmsWhoStandard,
          ),
          const SizedBox(height: AppSpacing.md),

          MeasurementInputCard(
            label: AppStrings.fieldWeightLabel,
            unit: 'kg',
            controller: _bbCtrl,
            isFeatured: true,
            validator: AppValidators.weightKg,
            onChanged: _markDirty,
            badgeText: assessment.weightBadgeLabel,
            badgeIcon: (assessment.weightDiffKg ?? 0) >= 0
                ? Symbols.trending_up
                : Symbols.trending_down,
            badgeColor: weightBadgeColor,
            footnoteText:
                'Rentang ideal usia ${entry.childAgeMonths} bln: '
                '${assessment.idealWeightMinKg.toStringAsFixed(1)} - '
                '${assessment.idealWeightMaxKg.toStringAsFixed(1)} kg',
          ),
          const SizedBox(height: AppSpacing.sm),

          MeasurementInputCard(
            label: AppStrings.fieldHeightLabel,
            unit: 'cm',
            controller: _tbCtrl,
            validator: AppValidators.heightCm,
            onChanged: _markDirty,
            badgeText: assessment.heightBadgeLabel,
            badgeColor: AppColors.onSurface,
          ),
          const SizedBox(height: AppSpacing.sm),

          MeasurementInputCard(
            label: AppStrings.fieldHeadCircLabel,
            unit: 'cm',
            controller: _lkCtrl,
            validator: AppValidators.headCircumferenceCm,
            onChanged: _markDirty,
            badgeText: assessment.lkStatus.label,
            badgeColor: AppColors.tertiaryFixed,
          ),
          const SizedBox(height: AppSpacing.sm),

          MeasurementInputCard(
            label: AppStrings.fieldLilaLabel,
            unit: 'cm',
            controller: _lilaCtrl,
            validator: AppValidators.upperArmCircumferenceCm,
            onChanged: _markDirty,
            badgeText: assessment.lilaStatus.label,
            badgeColor: lilaBadgeColor,
            showBadgeDot: true,
          ),
          const SizedBox(height: AppSpacing.lg),

          // 3. Imunisasi & Suplementasi
          CocoonCard(
            showThread: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: AppStrings.immunizationAndVitaminTitle,
                  leadingIcon: Symbols.vaccines,
                  trailingText: AppStrings.desk4Schedule,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.todayImmunizationLabel,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: AppRadius.lgBorder,
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 4,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value:
                            bootstrap.vaccineOptions.contains(_selectedVaccine)
                            ? _selectedVaccine
                            : bootstrap.vaccineOptions.first,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceContainerHigh,
                        icon: const Icon(
                          Symbols.expand_more,
                          color: AppColors.outline,
                        ),
                        style: AppTypography.bodyMd,
                        items: [
                          for (final opt in bootstrap.vaccineOptions)
                            DropdownMenuItem<String>(
                              value: opt,
                              child: Text(opt),
                            ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedVaccine = val;
                              _hasUnsavedChanges = true;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.periodSupplementationLabel,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final sup in Supplement.values) ...[
                  AppCheckbox(
                    value: _selectedSupplements.contains(sup),
                    showCardContainer: true,
                    label: sup.title,
                    subtitle: sup.periodNote,
                    onChanged: (checked) {
                      setState(() {
                        if (checked) {
                          _selectedSupplements.add(sup);
                        } else {
                          _selectedSupplements.remove(sup);
                        }
                        _hasUnsavedChanges = true;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 4. Catatan Kader & Bidan
          CocoonCard(
            showThread: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: AppStrings.cadreNotesTitle,
                  leadingIcon: Symbols.stylus_note,
                  trailingText: AppStrings.counselingLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _notesCtrl,
                  hintText: AppStrings.hintCadreNotes,
                  minLines: 3,
                  maxLines: 5,
                  onChanged: _markDirty,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 5. Tombol Aksi Simpan & Selesaikan / Simpan Sementara
          PrimaryPillButton(
            label: AppStrings.saveAndFinishExamination,
            leadingIcon: Symbols.check_circle,
            minHeight: 56,
            isLoading: _isSaving,
            loadingLabel: AppStrings.saving,
            onPressed: () => _confirmAndSaveFinal(bootstrap),
          ),
          const SizedBox(height: AppSpacing.sm),
          GhostPillButton(
            label: AppStrings.saveDraftAction,
            leadingIcon: Symbols.save,
            onPressed: _isSaving
                ? null
                : () => _save(bootstrap, isDraft: true, popAfterSave: false),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.eppgbmIntegrationNote,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.outline),
          ),
        ],
      ),
    );
  }
}

class _PrevSnapshotCell extends StatelessWidget {
  const _PrevSnapshotCell({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: AppTypography.labelLg,
            children: [
              TextSpan(text: '$value '),
              TextSpan(
                text: unit,
                style: AppTypography.caption.copyWith(color: AppColors.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

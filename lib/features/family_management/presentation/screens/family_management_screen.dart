import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../parent_home/presentation/providers/parent_home_providers.dart';
import '../../../queue/presentation/providers/queue_providers.dart';
import '../../domain/family_management_repository.dart';
import '../providers/family_management_providers.dart';

/// Layar #12 (`kelola_orang_tua_anak` — diakses dari Akun Kader):
/// Memungkinkan Kader melihat seluruh akun Orang Tua di Posyandu aktif,
/// menambahkan anak ke-2 / ke-3 / dst. pada satu akun Orang Tua, mengubah
/// data Orang Tua maupun profil Balita, menghapus profil Balita, serta
/// memasukkan salah satu anak langsung ke antrean sesi hari ini.
class FamilyManagementScreen extends ConsumerStatefulWidget {
  const FamilyManagementScreen({super.key});

  @override
  ConsumerState<FamilyManagementScreen> createState() =>
      _FamilyManagementScreenState();
}

class _FamilyManagementScreenState
    extends ConsumerState<FamilyManagementScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refreshAllRelatedProviders() {
    ref.invalidate(parentFamiliesListProvider);
    ref.invalidate(todayQueueListProvider);
    ref.invalidate(todaySessionBannerProvider);
    ref.invalidate(parentChildrenProvider);
    ref.invalidate(parentHomeDashboardProvider);
  }

  @override
  Widget build(BuildContext context) {
    final posyanduAsync = ref.watch(activePosyanduProvider);
    final posyanduName =
        posyanduAsync.asData?.value.name ?? 'Posyandu Balita Melati 03';
    final posyanduId =
        posyanduAsync.asData?.value.id ?? MockDataStore.defaultPosyanduId;

    final allFamiliesAsync = ref.watch(parentFamiliesListProvider);
    final filteredAsync = ref.watch(filteredParentFamiliesProvider);
    final searchQuery = ref.watch(familySearchQueryProvider);

    final totalParents = allFamiliesAsync.asData?.value.length ?? 0;
    final totalChildren =
        allFamiliesAsync.asData?.value.fold<int>(
          0,
          (sum, f) => sum + f.childCount,
        ) ??
        0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppStackTopBar(
        title: AppStrings.titleFamilyManagement,
        showActiveCadreChip: true,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.cadreAccount);
          }
        },
      ),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: AsyncStateView<List<ParentFamilyAccount>>(
            value: filteredAsync,
            onRetry: () => ref.invalidate(parentFamiliesListProvider),
            dataBuilder: (families) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.margin,
                  AppSpacing.md,
                  AppSpacing.margin,
                  AppSpacing.xl,
                ),
                children: [
                  // 1. Kartu Ringkasan Keluarga & Tombol Buat Akun Baru
                  CocoonCard(
                    padding: AppSpacing.compactCardPadding,
                    threadAnchor: SilkThreadAnchor.topRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    posyanduName.toUpperCase(),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.secondary,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$totalParents Akun Orang Tua • $totalChildren Balita',
                                    style: AppTypography.headlineSm,
                                  ),
                                ],
                              ),
                            ),
                            GhostPillButton(
                              label: '+ Akun Baru',
                              expand: false,
                              onPressed: () async {
                                await context.push(
                                  AppRoutes.parentRegistration,
                                );
                                _refreshAllRelatedProviders();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Satu akun Orang Tua dapat menaungi lebih dari satu anak. Ketuk "+ Tambah Anak" pada kartu keluarga untuk mendaftarkan adik/kakak.',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 2. Pencarian Keluarga / Nomor WA / Nama Anak
                  AppTextField(
                    controller: _searchCtrl,
                    hintText: AppStrings.hintSearchFamily,
                    leadingIcon: Symbols.search,
                    onChanged: (v) => ref
                        .read(familySearchQueryProvider.notifier)
                        .updateQuery(v),
                    suffix: searchQuery.isNotEmpty
                        ? AppIconButton(
                            icon: Symbols.close,
                            iconSize: 18,
                            semanticLabel: 'Bersihkan pencarian',
                            onPressed: () {
                              _searchCtrl.clear();
                              ref
                                  .read(familySearchQueryProvider.notifier)
                                  .updateQuery('');
                            },
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Daftar Kartu Keluarga (Orang Tua + Multi-Anak)
                  if (families.isEmpty)
                    CocoonCard(
                      showThread: false,
                      child: Column(
                        children: [
                          const Icon(
                            Symbols.family_restroom,
                            size: 36,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            searchQuery.isEmpty
                                ? 'Belum ada akun Orang Tua terdaftar'
                                : 'Data keluarga tidak ditemukan',
                            style: AppTypography.headlineSm,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            searchQuery.isEmpty
                                ? 'Buat akun Orang Tua baru terlebih dahulu untuk mulai menambahkan data balita.'
                                : 'Periksa kembali ejaan nama orang tua, nomor WhatsApp, atau nama balita.',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    for (final family in families) ...[
                      _ParentFamilyCard(
                        family: family,
                        onEditParent: () =>
                            _openEditParentSheet(context, family.parent),
                        onAddChild: () => _openChildFormSheet(
                          context,
                          parent: family.parent,
                          posyanduId: posyanduId,
                        ),
                        onEditChild: (child) => _openChildFormSheet(
                          context,
                          parent: family.parent,
                          posyanduId: posyanduId,
                          existingChild: child,
                        ),
                        onRemoveChild: (child) =>
                            _confirmRemoveChild(context, family.parent, child),
                        onEnqueueChild: (child) =>
                            _enqueueChildToday(context, child, posyanduId),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _enqueueChildToday(
    BuildContext context,
    Child child,
    String posyanduId,
  ) async {
    try {
      final entry = await ref
          .read(familyManagementRepositoryProvider)
          .enqueueChildToTodaySession(
            childId: child.id,
            posyanduId: posyanduId,
          );
      _refreshAllRelatedProviders();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${child.fullName} masuk antrean sesi aktif (${entry.queueLabel}).',
            ),
          ),
        );
      }
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _openEditParentSheet(BuildContext context, AppUser parent) {
    final nameCtrl = TextEditingController(text: parent.fullName);
    final phoneCtrl = TextEditingController(text: parent.phone);
    final formKey = GlobalKey<FormState>();

    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) => Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.editParentAction,
                  style: AppTypography.headlineSm,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: nameCtrl,
                  label: AppStrings.labelParentFullName,
                  validator: AppValidators.requiredField,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: phoneCtrl,
                  label: AppStrings.labelWhatsappPhone,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.indonesianPhone,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryPillButton(
                  label: AppStrings.saveAction,
                  isLoading: saving,
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    setModalState(() => saving = true);
                    try {
                      await ref
                          .read(familyManagementRepositoryProvider)
                          .updateParentInfo(
                            parentId: parent.id,
                            fullName: nameCtrl.text.trim(),
                            whatsappNumber: phoneCtrl.text.trim(),
                          );
                      _refreshAllRelatedProviders();
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Data akun Orang Tua berhasil diperbarui.',
                            ),
                          ),
                        );
                      }
                    } on AppException catch (e) {
                      setModalState(() => saving = false);
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(
                          ctx,
                        ).showSnackBar(SnackBar(content: Text(e.message)));
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openChildFormSheet(
    BuildContext context, {
    required AppUser parent,
    required String posyanduId,
    Child? existingChild,
  }) {
    final isEdit = existingChild != null;
    final nameCtrl = TextEditingController(text: existingChild?.fullName ?? '');
    DateTime? selectedDate = existingChild?.birthDate;
    final dateCtrl = TextEditingController(
      text: selectedDate != null
          ? AppDateUtils.formatInputDate(selectedDate)
          : '',
    );
    final nikCtrl = TextEditingController(text: existingChild?.nik ?? '');
    Gender selectedGender = existingChild?.gender ?? Gender.male;
    bool enqueueToday = !isEdit;
    final formKey = GlobalKey<FormState>();

    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> pickDate() async {
              final now = DateTime.now();
              final initial =
                  selectedDate ?? DateTime(now.year - 1, now.month, now.day);
              final picked = await showDatePicker(
                context: ctx,
                initialDate: initial.isAfter(now) ? now : initial,
                firstDate: DateTime(2018),
                lastDate: now,
                locale: const Locale('id', 'ID'),
              );
              if (picked != null) {
                setModalState(() {
                  selectedDate = picked;
                  dateCtrl.text = AppDateUtils.formatInputDate(picked);
                });
              }
            }

            return Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEdit
                          ? AppStrings.editChildAction
                          : 'Tambah Anak — ${parent.fullName}',
                      style: AppTypography.headlineSm,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEdit
                          ? 'Perbarui identitas balita pada akun ${parent.fullName}.'
                          : 'Profil anak baru akan langsung terhubung ke akun WhatsApp ${parent.phone}.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: nameCtrl,
                      label: AppStrings.labelChildFullName,
                      hintText: AppStrings.hintChildFullName,
                      validator: AppValidators.requiredField,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: dateCtrl,
                      label: AppStrings.labelBirthDate,
                      hintText: AppStrings.hintBirthDateFormat,
                      readOnly: true,
                      onTap: pickDate,
                      validator: AppValidators.requiredField,
                      suffix: AppIconButton(
                        icon: Symbols.calendar_today,
                        iconSize: 20,
                        semanticLabel: AppStrings.labelBirthDate,
                        onPressed: pickDate,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppStrings.labelGender,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SegmentedPill<Gender>(
                      enclosedTrack: false,
                      selectedValue: selectedGender,
                      onChanged: (g) =>
                          setModalState(() => selectedGender = g),
                      options: [
                        SegmentedPillOption(
                          value: Gender.male,
                          label: Gender.male.label,
                          icon: Symbols.male,
                        ),
                        SegmentedPillOption(
                          value: Gender.female,
                          label: Gender.female.label,
                          icon: Symbols.female,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: nikCtrl,
                      label: AppStrings.labelOptionalChildNik,
                      hintText: AppStrings.hintNik16Digits,
                      keyboardType: TextInputType.number,
                      maxLength: 16,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: AppValidators.optionalNik,
                    ),
                    if (!isEdit) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppCheckbox(
                        value: enqueueToday,
                        label: 'Daftarkan langsung ke antrean sesi aktif',
                        onChanged: (v) => setModalState(() => enqueueToday = v),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    PrimaryPillButton(
                      label: isEdit ? AppStrings.saveAction : 'Simpan Data Anak',
                      isLoading: saving,
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        if (selectedDate == null) return;

                        setModalState(() => saving = true);
                        try {
                          final repo = ref.read(
                            familyManagementRepositoryProvider,
                          );
                          if (isEdit) {
                            await repo.updateChild(
                              childId: existingChild.id,
                              fullName: nameCtrl.text.trim(),
                              birthDate: selectedDate!,
                              gender: selectedGender,
                              nik: nikCtrl.text.trim(),
                            );
                          } else {
                            await repo.addChildToParent(
                              parentId: parent.id,
                              posyanduId: posyanduId,
                              fullName: nameCtrl.text.trim(),
                              birthDate: selectedDate!,
                              gender: selectedGender,
                              nik: nikCtrl.text.trim(),
                              enqueueTodaySession: enqueueToday,
                            );
                          }
                          _refreshAllRelatedProviders();
                          if (ctx.mounted) {
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'Data ${nameCtrl.text.trim()} berhasil diperbarui.'
                                      : '${nameCtrl.text.trim()} berhasil ditambahkan ke akun ${parent.fullName}.',
                                ),
                              ),
                            );
                          }
                        } on AppException catch (e) {
                          setModalState(() => saving = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(
                              ctx,
                            ).showSnackBar(SnackBar(content: Text(e.message)));
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmRemoveChild(
    BuildContext context,
    AppUser parent,
    Child child,
  ) async {
    final confirmed = await showCocoonDialog<bool>(
      context: context,
      icon: Symbols.warning,
      iconColor: AppColors.error,
      title: 'Nonaktifkan Profil Anak?',
      message:
          'Profil ${child.fullName} akan dihapus dari daftar aktif akun ${parent.fullName}. Riwayat pemeriksaan arsip tetap tersimpan aman.',
      actions: [
        GhostPillButton(
          label: AppStrings.cancelAction,
          expand: false,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
        ),
        DangerPillButton(
          label: 'Hapus',
          expand: false,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );

    if (confirmed == true) {
      try {
        await ref
            .read(familyManagementRepositoryProvider)
            .removeChild(childId: child.id);
        _refreshAllRelatedProviders();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profil ${child.fullName} telah dihapus dari daftar aktif.',
              ),
            ),
          );
        }
      } on AppException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.message)));
        }
      }
    }
  }
}

class _ParentFamilyCard extends StatelessWidget {
  const _ParentFamilyCard({
    required this.family,
    required this.onEditParent,
    required this.onAddChild,
    required this.onEditChild,
    required this.onRemoveChild,
    required this.onEnqueueChild,
  });

  final ParentFamilyAccount family;
  final VoidCallback onEditParent;
  final VoidCallback onAddChild;
  final ValueChanged<Child> onEditChild;
  final ValueChanged<Child> onRemoveChild;
  final ValueChanged<Child> onEnqueueChild;

  @override
  Widget build(BuildContext context) {
    final parent = family.parent;
    final refDate = AppConfig.cadreReferenceDate;

    return CocoonCard(
      threadAnchor: SilkThreadAnchor.bottomLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Orang Tua
          Row(
            children: [
              AvatarCircle(
                initials: parent.initials,
                radius: 22,
                tone: AvatarTone.cocoonHalo,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            parent.fullName,
                            style: AppTypography.headlineSm,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer.withValues(
                              alpha: 0.55,
                            ),
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            '${family.childCount} Anak',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.secondaryFixed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'WA Login: ${parent.phone.isEmpty ? '-' : parent.phone}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                icon: Symbols.edit,
                iconSize: 18,
                semanticLabel: AppStrings.editParentAction,
                onPressed: onEditParent,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(color: AppColors.outlineVariant.withValues(alpha: 0.35)),
          const SizedBox(height: AppSpacing.sm),

          // Daftar Anak pada Akun Orang Tua Ini
          if (family.children.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(
                'Belum ada data balita aktif pada akun ini.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < family.children.length; i++) ...[
              _ChildItemTile(
                indexNumber: i + 1,
                child: family.children[i],
                referenceDate: refDate,
                onEnqueue: () => onEnqueueChild(family.children[i]),
                onEdit: () => onEditChild(family.children[i]),
                onRemove: () => onRemoveChild(family.children[i]),
              ),
              if (i < family.children.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],

          const SizedBox(height: AppSpacing.md),
          GhostPillButton(
            label: '+ ${AppStrings.addChildToParentAction}',
            leadingIcon: Symbols.person_add,
            onPressed: onAddChild,
          ),
        ],
      ),
    );
  }
}

class _ChildItemTile extends StatelessWidget {
  const _ChildItemTile({
    required this.indexNumber,
    required this.child,
    required this.referenceDate,
    required this.onEnqueue,
    required this.onEdit,
    required this.onRemove,
  });

  final int indexNumber;
  final Child child;
  final DateTime referenceDate;
  final VoidCallback onEnqueue;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ageMonths = child.ageInMonthsAt(referenceDate);
    final ageLabel = AgeUtils.formatYearsMonthsCompact(ageMonths);
    final lastMetric = child.lastWeightKg != null
        ? 'BB ${child.lastWeightKg!.toStringAsFixed(1)} kg'
        : 'Belum ditimbang';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.45),
        borderRadius: AppRadius.lgBorder,
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.30),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondaryContainer.withValues(alpha: 0.45),
                  ),
                  child: Center(
                    child: Text(
                      '$indexNumber',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.secondaryFixed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.fullName,
                        style: AppTypography.bodyMdMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${child.gender.label} • $ageLabel • $lastMetric',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      if (child.maskedNik != null)
                        Text(
                          'NIK: ${child.maskedNik}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 6,
              children: [
                TextButton.icon(
                  onPressed: onEnqueue,
                  icon: const Icon(
                    Symbols.playlist_add_check,
                    size: 17,
                    color: AppColors.tertiaryFixed,
                  ),
                  label: Text(
                    'Antrekan',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.tertiaryFixed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(
                    Symbols.edit,
                    size: 16,
                    color: AppColors.secondary,
                  ),
                  label: Text(
                    'Ubah',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(
                    Symbols.delete,
                    size: 16,
                    color: AppColors.error,
                  ),
                  label: Text(
                    'Hapus',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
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

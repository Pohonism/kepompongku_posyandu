import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/error/app_exception.dart';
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
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../family_management/presentation/providers/family_management_providers.dart';
import '../../../queue/presentation/providers/queue_providers.dart';
import '../../domain/parent_registration_repository.dart';
import '../providers/parent_registration_providers.dart';

class _ExtraChildFormControllers {
  _ExtraChildFormControllers();

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController birthDateCtrl = TextEditingController();
  final TextEditingController nikCtrl = TextEditingController();
  DateTime? selectedBirthDate;
  Gender selectedGender = Gender.male;

  void dispose() {
    nameCtrl.dispose();
    birthDateCtrl.dispose();
    nikCtrl.dispose();
  }
}

/// Layar #11 (`daftar_akun_orang_tua`):
/// Kader mendaftarkan akun Orang Tua/Wali + 1 atau lebih data Balita baru sekaligus,
/// tombol `"Acak"` penghasil kata sandi sementara 8–10 karakter, pemilih tanggal
/// format `dd/MM/yyyy`, segmented jenis kelamin, validasi NIK opsional 16 digit,
/// serta tautan cepat ke layar **Kelola Orang Tua & Anak** bila akun sudah ada.
class ParentRegistrationScreen extends ConsumerStatefulWidget {
  const ParentRegistrationScreen({super.key});

  @override
  ConsumerState<ParentRegistrationScreen> createState() =>
      _ParentRegistrationScreenState();
}

class _ParentRegistrationScreenState
    extends ConsumerState<ParentRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _parentNameCtrl = TextEditingController();
  final TextEditingController _whatsappCtrl = TextEditingController();
  final TextEditingController _tempPasswordCtrl = TextEditingController(
    text: 'Posyandu24',
  );
  final TextEditingController _childNameCtrl = TextEditingController();
  final TextEditingController _birthDateCtrl = TextEditingController();
  final TextEditingController _childNikCtrl = TextEditingController();

  final List<_ExtraChildFormControllers> _extraChildren = [];

  DateTime? _selectedBirthDate;
  Gender _selectedGender = Gender.male;
  bool _isSubmitting = false;
  int _passwordKeyVersion = 0;
  bool _initiallyObscured = true;

  @override
  void dispose() {
    _parentNameCtrl.dispose();
    _whatsappCtrl.dispose();
    _tempPasswordCtrl.dispose();
    _childNameCtrl.dispose();
    _birthDateCtrl.dispose();
    _childNikCtrl.dispose();
    for (final c in _extraChildren) {
      c.dispose();
    }
    super.dispose();
  }

  void _randomizePassword() {
    final generated = generateTemporaryPassword();
    setState(() {
      _tempPasswordCtrl.text = generated;
      _initiallyObscured = false;
      _passwordKeyVersion++;
    });
  }

  void _addExtraChildForm() {
    setState(() {
      _extraChildren.add(_ExtraChildFormControllers());
    });
  }

  void _removeExtraChildForm(int index) {
    setState(() {
      final removed = _extraChildren.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _selectedBirthDate ?? DateTime(2023, 5, 14);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2018),
      lastDate: now,
      locale: const Locale('id', 'ID'),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedBirthDate = picked;
        _birthDateCtrl.text = AppDateUtils.formatInputDate(picked);
      });
    }
  }

  Future<void> _pickExtraBirthDate(int index) async {
    final now = DateTime.now();
    final item = _extraChildren[index];
    final initial = item.selectedBirthDate ?? DateTime(2024, 1, 15);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2018),
      lastDate: now,
      locale: const Locale('id', 'ID'),
    );
    if (picked != null && mounted) {
      setState(() {
        item.selectedBirthDate = picked;
        item.birthDateCtrl.text = AppDateUtils.formatInputDate(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedBirthDate == null) return;
    for (final extra in _extraChildren) {
      if (extra.selectedBirthDate == null) return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      final user = ref.read(authSessionProvider).user;
      final posyanduId = user?.posyanduId ?? MockDataStore.defaultPosyanduId;

      final additionalDrafts = [
        for (final extra in _extraChildren)
          NewChildDraft(
            fullName: extra.nameCtrl.text.trim(),
            birthDate: extra.selectedBirthDate!,
            gender: extra.selectedGender,
            nik: extra.nikCtrl.text.trim(),
          ),
      ];

      final result = await ref
          .read(parentRegistrationRepositoryProvider)
          .registerParentAndChild(
            parentFullName: _parentNameCtrl.text.trim(),
            whatsappNumber: _whatsappCtrl.text.trim(),
            temporaryPassword: _tempPasswordCtrl.text,
            childFullName: _childNameCtrl.text.trim(),
            birthDate: _selectedBirthDate!,
            gender: _selectedGender,
            posyanduId: posyanduId,
            childNik: _childNikCtrl.text.trim(),
            additionalChildren: additionalDrafts,
          );

      final childNames = result.effectiveChildren
          .map((c) => c.fullName)
          .join(', ');

      await ref
          .read(whatsAppServiceProvider)
          .sendCredentials(
            phoneNumber: result.parent.phone,
            parentName: result.parent.fullName,
            childName: childNames,
            temporaryPassword: _tempPasswordCtrl.text,
          );

      ref.invalidate(todayQueueListProvider);
      ref.invalidate(parentFamiliesListProvider);

      if (!mounted) return;
      await showCocoonDialog<void>(
        context: context,
        barrierDismissible: false,
        icon: Symbols.check_circle,
        iconColor: AppColors.etherealMint,
        title: AppStrings.registrationSuccessTitle,
        message:
            'Akun ${result.parent.fullName} beserta ${result.effectiveChildren.length} profil balita '
            '($childNames) berhasil disimpan. Info login telah dikirimkan ke WhatsApp ${result.parent.phone}.',
        actions: [
          PrimaryPillButton(
            label: AppStrings.closeAction,
            expand: false,
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          ),
        ],
      );

      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.cadreAccount);
        }
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppStackTopBar(
        title: AppStrings.titleParentRegistration,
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
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.margin,
                AppSpacing.md,
                AppSpacing.margin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                // Tautan Cepat bila Orang Tua sudah memiliki akun
                InkWell(
                  borderRadius: AppRadius.lgBorder,
                  onTap: () => context.pushReplacement(
                    AppRoutes.familyManagement,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer.withValues(
                        alpha: 0.32,
                      ),
                      borderRadius: AppRadius.lgBorder,
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Symbols.family_restroom,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Orang tua sudah punya akun? Tambah anak ke-2/dst. di Kelola Orang Tua & Anak',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const Icon(
                            Symbols.chevron_right,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Kartu 1: Data Orang Tua / Wali
                CocoonCard(
                  threadAnchor: SilkThreadAnchor.topRight,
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
                                alpha: 0.60,
                              ),
                            ),
                            child: const Icon(
                              Symbols.family_restroom,
                              size: 18,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppStrings.parentGuardianCardTitle,
                              style: AppTypography.headlineSm,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _parentNameCtrl,
                        label: AppStrings.labelParentFullName,
                        hintText: AppStrings.hintParentFullName,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.requiredField,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _whatsappCtrl,
                        label: AppStrings.labelWhatsappPhone,
                        hintText: '081234567890',
                        helperText: AppStrings.helperWhatsappLogin,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.indonesianPhone,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        key: ValueKey<int>(_passwordKeyVersion),
                        controller: _tempPasswordCtrl,
                        label: AppStrings.labelTempPassword,
                        initiallyObscured: _initiallyObscured,
                        validator: AppValidators.password,
                        extraTrailingAction: Material(
                          color: AppColors.ghostPillFill,
                          borderRadius: AppRadius.pillBorder,
                          child: InkWell(
                            borderRadius: AppRadius.pillBorder,
                            onTap: _randomizePassword,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: AppRadius.pillBorder,
                                border: Border.all(
                                  color: AppColors.ghostPillBorder,
                                ),
                              ),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 40,
                                  minWidth: AppSpacing.minTouchTarget,
                                ),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: Text(
                                      AppStrings.randomAction,
                                      style: AppTypography.labelMd,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutter),

                // Kartu 2: Data Balita Pertama
                CocoonCard(
                  threadAnchor: SilkThreadAnchor.bottomLeft,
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
                                alpha: 0.60,
                              ),
                            ),
                            child: const Icon(
                              Symbols.child_care,
                              size: 18,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _extraChildren.isEmpty
                                  ? AppStrings.childDataCardTitle
                                  : '${AppStrings.childDataCardTitle} 1',
                              style: AppTypography.headlineSm,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _childNameCtrl,
                        label: AppStrings.labelChildFullName,
                        hintText: AppStrings.hintChildFullName,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.requiredField,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _birthDateCtrl,
                        label: AppStrings.labelBirthDate,
                        hintText: AppStrings.hintBirthDateFormat,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        validator: AppValidators.requiredField,
                        suffix: AppIconButton(
                          icon: Symbols.calendar_today,
                          iconSize: 21,
                          semanticLabel: AppStrings.labelBirthDate,
                          onPressed: _pickBirthDate,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.labelGender,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SegmentedPill<Gender>(
                        enclosedTrack: false,
                        selectedValue: _selectedGender,
                        onChanged: (gender) =>
                            setState(() => _selectedGender = gender),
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
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _childNikCtrl,
                        label: AppStrings.labelOptionalChildNik,
                        hintText: AppStrings.hintNik16Digits,
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: AppValidators.optionalNik,
                      ),
                    ],
                  ),
                ),

                // Kartu Tambahan: Data Balita 2, 3, dst.
                for (var i = 0; i < _extraChildren.length; i++) ...[
                  const SizedBox(height: AppSpacing.gutter),
                  CocoonCard(
                    threadAnchor: SilkThreadAnchor.bottomRight,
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
                                  alpha: 0.60,
                                ),
                              ),
                              child: const Icon(
                                Symbols.child_care,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${AppStrings.childDataCardTitle} ${i + 2}',
                                style: AppTypography.headlineSm,
                              ),
                            ),
                            AppIconButton(
                              icon: Symbols.delete,
                              iconSize: 18,
                              iconColor: AppColors.error,
                              semanticLabel: 'Hapus kartu balita ${i + 2}',
                              onPressed: () => _removeExtraChildForm(i),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _extraChildren[i].nameCtrl,
                          label: AppStrings.labelChildFullName,
                          hintText: 'Nama adik / kakak',
                          textInputAction: TextInputAction.next,
                          validator: AppValidators.requiredField,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _extraChildren[i].birthDateCtrl,
                          label: AppStrings.labelBirthDate,
                          hintText: AppStrings.hintBirthDateFormat,
                          readOnly: true,
                          onTap: () => _pickExtraBirthDate(i),
                          validator: AppValidators.requiredField,
                          suffix: AppIconButton(
                            icon: Symbols.calendar_today,
                            iconSize: 21,
                            semanticLabel: AppStrings.labelBirthDate,
                            onPressed: () => _pickExtraBirthDate(i),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          AppStrings.labelGender,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SegmentedPill<Gender>(
                          enclosedTrack: false,
                          selectedValue: _extraChildren[i].selectedGender,
                          onChanged: (gender) => setState(
                            () => _extraChildren[i].selectedGender = gender,
                          ),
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
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _extraChildren[i].nikCtrl,
                          label: AppStrings.labelOptionalChildNik,
                          hintText: AppStrings.hintNik16Digits,
                          keyboardType: TextInputType.number,
                          maxLength: 16,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: AppValidators.optionalNik,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.md),
                GhostPillButton(
                  label: '+ ${AppStrings.addAnotherChildAction}',
                  leadingIcon: Symbols.add_circle,
                  onPressed: _addExtraChildForm,
                ),
                const SizedBox(height: AppSpacing.md),

                // Catatan pengiriman WhatsApp & Tombol Simpan
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Symbols.chat,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.autoSendWhatsappInfo,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryPillButton(
                  label: AppStrings.createAccountAndSave,
                  minHeight: 54,
                  isLoading: _isSubmitting,
                  loadingLabel: AppStrings.saving,
                  onPressed: _submit,
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu.dart';
import '../providers/auth_providers.dart';
import '../widgets/posyandu_picker_sheet.dart';

/// Halaman Registrasi Mandiri 2 Role (`F1 Autentikasi: Register, Login, Logout 2 Role`):
/// - Role 1: **Orang Tua** (mendaftarkan akun WhatsApp + data balita pertama)
/// - Role 2: **Kader / Petugas Posyandu** (mendaftarkan akun NIK/ID Kader + Posko)
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialRole = UserRole.parent});

  final UserRole initialRole;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late UserRole _selectedRole = widget.initialRole;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _whatsappCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  // Field khusus Kader
  final TextEditingController _cadreNikCtrl = TextEditingController();
  final TextEditingController _cadrePositionCtrl = TextEditingController(
    text: 'Kader Posyandu',
  );

  // Field khusus Orang Tua (Balita Pertama)
  final TextEditingController _childNameCtrl = TextEditingController();
  final TextEditingController _childBirthCtrl = TextEditingController();
  final TextEditingController _childNikCtrl = TextEditingController();
  DateTime _childBirthDate = DateTime(2024, 1, 15);
  Gender _childGender = Gender.male;

  @override
  void initState() {
    super.initState();
    _childBirthCtrl.text = AppDateUtils.formatInputDate(_childBirthDate);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whatsappCtrl.dispose();
    _passwordCtrl.dispose();
    _cadreNikCtrl.dispose();
    _cadrePositionCtrl.dispose();
    _childNameCtrl.dispose();
    _childBirthCtrl.dispose();
    _childNikCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _childBirthDate,
      firstDate: DateTime(now.year - 6, 1, 1),
      lastDate: now,
      locale: const Locale('id', 'ID'),
    );
    if (picked != null && mounted) {
      setState(() {
        _childBirthDate = picked;
        _childBirthCtrl.text = AppDateUtils.formatInputDate(picked);
      });
    }
  }

  Future<void> _pickPosyandu() async {
    final currentId = ref.read(selectedPosyanduIdProvider);
    final selected = await showPosyanduPickerSheet(
      context: context,
      currentPosyanduId: currentId,
    );
    if (selected != null && mounted) {
      ref.read(selectedPosyanduIdProvider.notifier).select(selected.id);
    }
  }

  Future<void> _submit() async {
    ref.read(authSessionProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final posyanduId = ref.read(selectedPosyanduIdProvider);

    if (_selectedRole == UserRole.parent) {
      final ok = await ref
          .read(authSessionProvider.notifier)
          .registerParent(
            fullName: _nameCtrl.text.trim(),
            whatsappNumber: _whatsappCtrl.text.trim(),
            password: _passwordCtrl.text,
            posyanduId: posyanduId,
            childFullName: _childNameCtrl.text.trim(),
            childBirthDate: _childBirthDate,
            childGender: _childGender,
            childNik: _childNikCtrl.text.trim(),
          );
      if (ok) {
        await ref
            .read(notificationServiceProvider)
            .triggerInstantTestNotification(
              title: 'Registrasi Orang Tua Berhasil',
              body:
                  'Selamat datang ${_nameCtrl.text.trim()}! Profil ${_childNameCtrl.text.trim()} telah aktif di KepompongKu Posyandu.',
            );
        if (mounted) context.go(AppRoutes.parentHome);
      }
    } else {
      final ok = await ref
          .read(authSessionProvider.notifier)
          .registerCadre(
            fullName: _nameCtrl.text.trim(),
            nikOrCadreId: _cadreNikCtrl.text.trim(),
            whatsappNumber: _whatsappCtrl.text.trim(),
            password: _passwordCtrl.text,
            posyanduId: posyanduId,
            jabatan: _cadrePositionCtrl.text.trim(),
          );
      if (ok) {
        await ref
            .read(notificationServiceProvider)
            .triggerInstantTestNotification(
              title: 'Registrasi Kader Berhasil',
              body:
                  'Akun petugas ${_nameCtrl.text.trim()} aktif. Anda dapat mengelola data balita, jadwal, & antrean Posyandu.',
            );
        if (mounted) context.go(AppRoutes.cadreQueue);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);
    final selectedId = ref.watch(selectedPosyanduIdProvider);
    final asyncPosyanduList = ref.watch(posyanduListProvider);

    Posyandu? currentPosyandu;
    final list = asyncPosyanduList.asData?.value;
    if (list != null && list.isNotEmpty) {
      currentPosyandu = list.firstWhere(
        (p) => p.id == selectedId,
        orElse: () => list.first,
      );
    }
    final activeBaseText =
        currentPosyandu?.activeBaseLabel ?? 'Posyandu Balita Melati 03 • RW 05';

    return Scaffold(
      body: AppBackground(
        useSafeArea: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.margin,
            AppSpacing.md,
            AppSpacing.margin,
            AppSpacing.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppIconButton(
                      icon: Symbols.arrow_back,
                      backgroundColor: AppColors.surfaceContainer.withValues(
                        alpha: 0.60,
                      ),
                      semanticLabel: AppStrings.semanticsBack,
                      onPressed: () {
                        ref.read(authSessionProvider.notifier).clearError();
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.welcome);
                        }
                      },
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Daftar Akun Baru',
                        style: AppTypography.headlineSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Pilih peran akun yang ingin didaftarkan (Orang Tua atau Kader Posyandu):',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Pemilih Role Registrasi (2 Role dengan Hak Akses Berbeda)
                SegmentedPill<UserRole>(
                  selectedValue: _selectedRole,
                  onChanged: (role) {
                    ref.read(authSessionProvider.notifier).clearError();
                    setState(() => _selectedRole = role);
                  },
                  options: const [
                    SegmentedPillOption(
                      value: UserRole.parent,
                      label: 'Orang Tua',
                      icon: Symbols.family_restroom,
                    ),
                    SegmentedPillOption(
                      value: UserRole.cadre,
                      label: 'Kader Posyandu',
                      icon: Symbols.medical_services,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Kartu Data Akun Utama
                CocoonCard(
                  threadAnchor: SilkThreadAnchor.topRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _selectedRole == UserRole.parent
                            ? 'Data Akun Orang Tua / Wali'
                            : 'Data Akun Kader / Petugas',
                        style: AppTypography.headlineSm,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _nameCtrl,
                        label: _selectedRole == UserRole.parent
                            ? 'Nama Lengkap Ibu / Ayah'
                            : 'Nama Lengkap Kader / Bidan',
                        hintText: _selectedRole == UserRole.parent
                            ? 'Contoh: Ibu Ratna Sari'
                            : 'Contoh: Kader Rina Lestari',
                        leadingIcon: Symbols.person,
                        validator: AppValidators.requiredField,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      if (_selectedRole == UserRole.cadre) ...[
                        AppTextField(
                          controller: _cadreNikCtrl,
                          label: 'NIK Petugas (16 Digit) atau ID Kader',
                          hintText: 'Contoh: 3204125508900088 / KDR-3204-0088',
                          leadingIcon: Symbols.badge,
                          validator: AppValidators.cadreIdentifier,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _cadrePositionCtrl,
                          label: 'Jabatan Tugas Posyandu',
                          hintText: 'Kader Meja 1-4 / Bidan Pembina',
                          leadingIcon: Symbols.assignment_ind,
                          validator: AppValidators.requiredField,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      AppTextField(
                        controller: _whatsappCtrl,
                        label: AppStrings.labelWhatsappPhone,
                        hintText: '0812xxxxxxxx',
                        leadingIcon: Symbols.phone_android,
                        keyboardType: TextInputType.phone,
                        validator: AppValidators.indonesianPhone,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        controller: _passwordCtrl,
                        label: 'Kata Sandi Akun (Min. 8 Karakter)',
                        hintText: 'Masukkan kata sandi',
                        validator: AppValidators.password,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Pemilih Posko Posyandu Referensi
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: AppRadius.mdBorder,
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Symbols.location_on,
                                size: 20,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Unit Posyandu Terdaftar',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.outline,
                                      ),
                                    ),
                                    Text(
                                      activeBaseText,
                                      style: AppTypography.labelMd,
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: _pickPosyandu,
                                child: Text(
                                  AppStrings.changeAction,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_selectedRole == UserRole.parent) ...[
                  const SizedBox(height: AppSpacing.gutter),
                  CocoonCard(
                    threadAnchor: SilkThreadAnchor.bottomLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Data Balita Pertama',
                          style: AppTypography.headlineSm,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _childNameCtrl,
                          label: AppStrings.labelChildFullName,
                          hintText: AppStrings.hintChildFullName,
                          leadingIcon: Symbols.child_care,
                          validator: AppValidators.requiredField,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _childBirthCtrl,
                          label: AppStrings.labelBirthDate,
                          readOnly: true,
                          onTap: _pickBirthDate,
                          validator: AppValidators.requiredField,
                          suffix: AppIconButton(
                            icon: Symbols.calendar_today,
                            iconSize: 20,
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
                          selectedValue: _childGender,
                          onChanged: (g) => setState(() => _childGender = g),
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
                ],

                if (authState.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer.withValues(alpha: 0.35),
                      borderRadius: AppRadius.mdBorder,
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        authState.errorMessage!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),
                PrimaryPillButton(
                  label: _selectedRole == UserRole.parent
                      ? 'Daftar & Masuk sebagai Orang Tua'
                      : 'Daftar & Masuk sebagai Kader',
                  leadingIcon: Symbols.how_to_reg,
                  minHeight: 54,
                  isLoading: authState.isLoading,
                  loadingLabel: AppStrings.saving,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: () {
                      context.go(
                        _selectedRole == UserRole.parent
                            ? AppRoutes.parentLogin
                            : AppRoutes.cadreLogin,
                      );
                    },
                    child: Text(
                      'Sudah punya akun? Masuk di sini',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

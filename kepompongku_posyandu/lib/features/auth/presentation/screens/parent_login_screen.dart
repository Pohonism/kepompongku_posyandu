import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/kepompong_logo.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../providers/auth_providers.dart';
import 'role_selection_screen.dart';

/// Layar #2 (`login_orang_tua`):
/// Login Orang Tua dengan nomor WhatsApp/HP Indonesia & kata sandi.
class ParentLoginScreen extends ConsumerStatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  ConsumerState<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends ConsumerState<ParentLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authSessionProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(authSessionProvider.notifier)
        .loginParent(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );
    if (ok && mounted) {
      context.go(AppRoutes.parentHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: tombol kembali + logo kepompong 40dp + tombol bantuan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  const KepompongLogo(size: 40),
                  AppIconButton(
                    icon: Symbols.help_outline,
                    iconSize: 22,
                    backgroundColor: AppColors.surfaceContainer.withValues(
                      alpha: 0.45,
                    ),
                    semanticLabel: AppStrings.semanticsHelp,
                    onPressed: () => showAuthHelpDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Lencana Ruang Ramah Keluarga + Sapaan Bunda / Ayah
              Align(
                alignment: Alignment.centerLeft,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh.withValues(
                      alpha: 0.65,
                    ),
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
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.tertiaryFixedDim,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.tertiaryFixedDim,
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.familySanctuaryBadge,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.parentLoginTitle,
                style: AppTypography.headlineMd,
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.parentLoginSubtitle,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Kartu Kepompong Form Login
              CocoonCard(
                threadAnchor: SilkThreadAnchor.topRight,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _phoneController,
                        label: AppStrings.labelWhatsappPhone,
                        trailingLabel: AppStrings.helperActiveInPosyandu,
                        hintText: AppStrings.hintPhoneExample,
                        leadingIcon: Symbols.phone_android,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        validator: AppValidators.indonesianPhone,
                        onChanged: (_) =>
                            ref.read(authSessionProvider.notifier).clearError(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        controller: _passwordController,
                        label: AppStrings.labelPassword,
                        hintText: AppStrings.hintPassword,
                        validator: AppValidators.password,
                        onChanged: (_) =>
                            ref.read(authSessionProvider.notifier).clearError(),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: AppCheckbox(
                              value: _rememberMe,
                              label: AppStrings.rememberMe,
                              onChanged: (val) =>
                                  setState(() => _rememberMe = val),
                            ),
                          ),
                          InkWell(
                            borderRadius: AppRadius.defaultBorder,
                            onTap: () => showForgotPasswordSheet(context),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSpacing.minTouchTarget,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                  ),
                                  child: Text(
                                    AppStrings.forgotPassword,
                                    style: AppTypography.labelMd.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (authState.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _AuthErrorBanner(message: authState.errorMessage!),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryPillButton(
                        label: AppStrings.signInButton,
                        trailingIcon: Symbols.arrow_forward,
                        isLoading: authState.isLoading,
                        loadingLabel: AppStrings.connecting,
                        minHeight: 56,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Informasi pendaftaran lewat Kader Posyandu
              Column(
                children: [
                  Text(
                    AppStrings.noAccountPrompt,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Material(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: AppRadius.pillBorder,
                    child: InkWell(
                      borderRadius: AppRadius.pillBorder,
                      onTap: () => _showRegisterViaCadreSheet(context),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.pillBorder,
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    AppStrings.registerViaCadre,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.labelMd.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Symbols.how_to_reg,
                                  size: 18,
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Catatan privasi
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Symbols.shield,
                        fill: 1,
                        size: 15,
                        color: AppColors.outline,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.privacyProtectedUpper.toUpperCase(),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.outline,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 310),
                    child: Text(
                      AppStrings.privacyProtectedDesc,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.outline,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRegisterViaCadreSheet(BuildContext context) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryContainer.withValues(alpha: 0.55),
                ),
                child: const Icon(
                  Symbols.how_to_reg,
                  color: AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.registerViaCadreSheetTitle,
                  style: AppTypography.headlineSm,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.registerViaCadreSheetBody,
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

void showForgotPasswordSheet(BuildContext context) {
  showCocoonBottomSheet<void>(
    context: context,
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryContainer.withValues(alpha: 0.55),
              ),
              child: const Icon(
                Symbols.lock_reset,
                color: AppColors.secondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppStrings.forgotPasswordSheetTitle,
                style: AppTypography.headlineSm,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.forgotPasswordSheetBody,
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

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.errorContainer.withValues(alpha: 0.35),
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Symbols.info, size: 18, color: AppColors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: AppTypography.caption.copyWith(
                  color: AppColors.onErrorContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../shared/models/posyandu.dart';
import '../providers/auth_providers.dart';
import '../widgets/posyandu_picker_sheet.dart';
import 'parent_login_screen.dart';
import 'role_selection_screen.dart';

/// Layar #3 (`login_kader_posyandu`):
/// Login Kader/Bidan dengan NIK petugas, kata sandi, dan pemilihan Pangkalan Aktif.
class CadreLoginScreen extends ConsumerStatefulWidget {
  const CadreLoginScreen({super.key});

  @override
  ConsumerState<CadreLoginScreen> createState() => _CadreLoginScreenState();
}

class _CadreLoginScreenState extends ConsumerState<CadreLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberOnPosko = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authSessionProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final posyanduId = ref.read(selectedPosyanduIdProvider);
    final ok = await ref
        .read(authSessionProvider.notifier)
        .loginCadre(
          identifier:
              AppValidators.normalizeCadreIdentifier(
                _identifierController.text,
              ) ??
              _identifierController.text.trim(),
          password: _passwordController.text,
          posyanduId: posyanduId,
          rememberMe: _rememberOnPosko,
        );
    if (ok && mounted) {
      context.go(AppRoutes.cadreQueue);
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar: Back + Lencana Portal Petugas & Bidan + Bantuan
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
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer.withValues(
                            alpha: 0.42,
                          ),
                          borderRadius: AppRadius.pillBorder,
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Symbols.medical_services,
                                fill: 1,
                                size: 15,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  AppStrings.cadrePortalBadge.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppIconButton(
                    icon: Symbols.help_outline,
                    iconColor: AppColors.onSurfaceVariant,
                    backgroundColor: AppColors.surfaceContainer.withValues(
                      alpha: 0.60,
                    ),
                    semanticLabel: AppStrings.semanticsHelp,
                    onPressed: () => showAuthHelpDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Emblem Perisai Petugas & Judul
              Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainerHigh.withValues(
                        alpha: 0.85,
                      ),
                      border: Border.all(color: AppColors.cocoonBorder),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.18),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Symbols.shield_person,
                      fill: 1,
                      size: 32,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.cadreLoginTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd,
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 296),
                    child: Text(
                      AppStrings.cadreLoginSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Kartu Kepompong Form Login Kader
              CocoonCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _identifierController,
                        label: AppStrings.labelCadreId,
                        trailingLabel: AppStrings.helperSipVerified,
                        hintText: AppStrings.hintCadreId,
                        leadingIcon: Symbols.badge,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.cadreIdentifier,
                        onChanged: (_) =>
                            ref.read(authSessionProvider.notifier).clearError(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        controller: _passwordController,
                        label: AppStrings.labelPassword,
                        trailingLabel: AppStrings.forgotPassword,
                        onTrailingLabelTap: () =>
                            showForgotPasswordSheet(context),
                        hintText: AppStrings.hintCadrePassword,
                        validator: AppValidators.password,
                        onChanged: (_) =>
                            ref.read(authSessionProvider.notifier).clearError(),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Indikator Pangkalan Posyandu Aktif + tombol Ubah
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
                                      AppStrings.labelActiveBase,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.outline,
                                      ),
                                    ),
                                    Text(
                                      activeBaseText,
                                      style: AppTypography.labelMd.copyWith(
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Material(
                                color: AppColors.surfaceContainerHighest
                                    .withValues(alpha: 0.85),
                                borderRadius: AppRadius.defaultBorder,
                                child: InkWell(
                                  borderRadius: AppRadius.defaultBorder,
                                  onTap: _pickPosyandu,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: AppSpacing.minTouchTarget,
                                      minHeight: AppSpacing.minTouchTarget,
                                    ),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          AppStrings.changeAction,
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.secondary,
                                            fontWeight: FontWeight.w600,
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
                      ),
                      const SizedBox(height: AppSpacing.xs),

                      AppCheckbox(
                        value: _rememberOnPosko,
                        label: AppStrings.rememberOnTablet,
                        onChanged: (val) =>
                            setState(() => _rememberOnPosko = val),
                      ),
                      if (authState.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Symbols.info,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.onErrorContainer,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryPillButton(
                        label: AppStrings.enterCadrePortal,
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

              // Kartu Bantuan Admin Puskesmas
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow.withValues(alpha: 0.55),
                  borderRadius: AppRadius.lgBorder,
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding: AppSpacing.compactCardPadding,
                  child: Column(
                    children: [
                      Text(
                        AppStrings.cadreTroublePrompt,
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.outline,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: AppColors.surfaceContainerHighest.withValues(
                          alpha: 0.75,
                        ),
                        borderRadius: AppRadius.pillBorder,
                        child: InkWell(
                          borderRadius: AppRadius.pillBorder,
                          onTap: () => showPuskesmasSupportSheet(
                            context,
                            ref,
                            activeBaseText,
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
                                  const Icon(
                                    Symbols.support_agent,
                                    size: 18,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      AppStrings.puskesmasAdminHelp,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.labelMd.copyWith(
                                        color: AppColors.secondary,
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
              ),
              const SizedBox(height: AppSpacing.md),

              // Kepatuhan SATUSEHAT & e-PPGBM
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Symbols.verified_user,
                    fill: 1,
                    size: 16,
                    color: AppColors.tertiaryFixedDim,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AppStrings.satusehatComplianceLine,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.outline,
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
}

void showPuskesmasSupportSheet(
  BuildContext context,
  WidgetRef ref,
  String posyanduLabel,
) {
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
                Symbols.support_agent,
                color: AppColors.secondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppStrings.puskesmasSupportSheetTitle,
                style: AppTypography.headlineSm,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.puskesmasSupportSheetBody,
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryPillButton(
          label: AppStrings.sendSupportRequest,
          leadingIcon: Symbols.support_agent,
          onPressed: () async {
            final msg = await ref
                .read(contactServiceProvider)
                .openPuskesmasAdminSupport(posyanduName: posyanduLabel);
            if (ctx.mounted) {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(ctx)
                  .showSnackBar(SnackBar(content: Text(msg)));
            }
          },
        ),
      ],
    ),
  );
}

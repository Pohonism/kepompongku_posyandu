import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/kepompong_logo.dart';

/// Layar #1 (`pilih_peran_kepompongku`):
/// Gerbang masuk aplikasi KepompongKu Posyandu untuk memilih peran
/// **Orang Tua** atau **Kader**.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        useSafeArea: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.margin,
                vertical: AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - (AppSpacing.md * 2))
                      .clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Baris atas: lencana Posyandu Ramah Ibu & Bayi + tombol bantuan
                    Row(
                      children: [
                        Flexible(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer.withValues(
                                alpha: 0.72,
                              ),
                              borderRadius: AppRadius.pillBorder,
                              border: Border.all(color: AppColors.cocoonBorder),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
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
                                      AppStrings.sanctuaryBadge,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppIconButton(
                          icon: Symbols.help_outline,
                          iconSize: 20,
                          iconColor: AppColors.secondary,
                          backgroundColor: AppColors.surfaceContainer
                              .withValues(alpha: 0.55),
                          semanticLabel: AppStrings.semanticsHelp,
                          onPressed: () => showAuthHelpDialog(context),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Titik fokus tengah: Emblem kepompong bercahaya + judul & tagline
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const KepompongLogo(size: 96, showOrbitEnclosure: true),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          AppStrings.appName,
                          textAlign: TextAlign.center,
                          style: AppTypography.displayLg.copyWith(
                            shadows: [
                              Shadow(
                                color: AppColors.textPrimary.withValues(
                                  alpha: 0.42,
                                ),
                                blurRadius: 16,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 276),
                          child: Text(
                            AppStrings.heroTagline,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMdMedium.copyWith(
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh.withValues(
                              alpha: 0.65,
                            ),
                            borderRadius: AppRadius.pillBorder,
                            border: Border.all(
                              color: AppColors.outlineVariant.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Symbols.child_care,
                                  size: 16,
                                  color: AppColors.tertiaryFixed,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    AppStrings.heroPillFeatures,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Bagian bawah: dua tombol peran & catatan versi Kemenkes
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 28,
                              height: 1,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    AppColors.outlineVariant,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                AppStrings.selectRoleGate.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.outline,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              width: 28,
                              height: 1,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.outlineVariant,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PrimaryPillButton(
                          label: AppStrings.enterAsParent,
                          leadingIcon: Symbols.favorite,
                          leadingIconFill: true,
                          leadingInCircleBadge: true,
                          trailingIcon: Symbols.arrow_forward,
                          minHeight: 56,
                          onPressed: () => context.push(AppRoutes.parentLogin),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        GhostPillButton(
                          label: AppStrings.enterAsCadre,
                          subtitle: AppStrings.cadreRoleSubtitle,
                          leadingIcon: Symbols.assignment_ind,
                          leadingIconFill: true,
                          leadingInCircleBadge: true,
                          trailingIcon: Symbols.chevron_right,
                          minHeight: 58,
                          onPressed: () => context.push(AppRoutes.cadreLogin),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          AppStrings.appVersionLine,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.outline,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppStrings.kemenkesPrivacyLine,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.outlineVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

void showAuthHelpDialog(BuildContext context) {
  showCocoonDialog<void>(
    context: context,
    icon: Symbols.help_outline,
    title: AppStrings.helpDialogTitle,
    message: AppStrings.helpDialogBody,
    actions: [
      PrimaryPillButton(
        label: AppStrings.closeAction,
        expand: false,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

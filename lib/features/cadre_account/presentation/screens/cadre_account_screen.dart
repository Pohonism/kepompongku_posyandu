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
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../core/widgets/device_notification_tester_card.dart';
import '../../../../core/widgets/selection_controls.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/summary_models.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/screens/cadre_login_screen.dart';
import '../../../auth/presentation/widgets/posyandu_picker_sheet.dart';
import '../providers/cadre_account_providers.dart';

/// Layar #10 (`akun_kader`):
/// Profil kader, posko aktif, Ringkasan Admin Posyandu (F5: total data master &
/// jumlah transaksi per 3 status), uji fitur perangkat notifikasi lokal & WA (F6),
/// serta menu kelola keluarga/balita & akun.
class CadreAccountScreen extends ConsumerWidget {
  const CadreAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final posyanduAsync = ref.watch(activePosyanduProvider);
    final summaryAsync = ref.watch(cadreMonthlySummaryProvider);
    final adminOverviewAsync = ref.watch(cadreAdminOverviewProvider);
    final notifAsync = ref.watch(cadreNotificationPrefProvider);

    final poskoLabel =
        posyanduAsync.asData?.value.fullPoskoLabel ??
        'Posyandu Balita Melati 03 (RW 05, Mekarwangi)';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppStackTopBar(
        title: AppStrings.titleCadreAccount,
        showActiveCadreChip: true,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.cadreQueue);
          }
        },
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
              // 1. Kartu Profil Kader & Posko Aktif
              CocoonCard(
                threadAnchor: SilkThreadAnchor.topRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AvatarCircle(
                          initials: user?.initials ?? 'SA',
                          radius: 32,
                          tone: AvatarTone.cocoonHalo,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.fullName ?? 'Bidan Siti Aminah',
                                style: AppTypography.headlineSm,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'NIK: ${user?.nik ?? '-'} • ${AppStrings.helperSipVerified}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(
                      color: AppColors.outlineVariant.withValues(alpha: 0.35),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 205),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.activePoskoUpper.toUpperCase(),
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.secondary,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                poskoLabel,
                                style: AppTypography.bodyMdMedium,
                              ),
                            ],
                          ),
                        ),
                        GhostPillButton(
                          label: AppStrings.changePoskoAction,
                          expand: false,
                          onPressed: () => _handleChangePosko(context, ref),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. Ringkasan Kinerja Bulan Ini (3 Kartu)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  AppStrings.monthlyPerformanceHeading,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AsyncStateView<CadreMonthlySummary>(
                value: summaryAsync,
                skeletonCount: 1,
                skeletonHeight: 102,
                onRetry: () => ref.invalidate(cadreMonthlySummaryProvider),
                dataBuilder: (summary) {
                  return Row(
                    children: [
                      Expanded(
                        child: _PerformanceTile(
                          value: '${summary.examinedCount}',
                          label: AppStrings.metricExaminedToddlers,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PerformanceTile(
                          value: '${summary.sessionsDone}',
                          label: AppStrings.metricSessionsDone,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PerformanceTile(
                          value: '${summary.syncPercent}%',
                          label: AppStrings.metricSyncEppgbm,
                          valueColor: AppColors.tertiaryFixed,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2B. F5 Ringkasan Admin: Total Data Master & Jumlah Transaksi per Status
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Ringkasan Admin Posyandu (Data & Status Transaksi)',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AsyncStateView<CadreAdminOverviewStats>(
                value: adminOverviewAsync,
                skeletonCount: 1,
                skeletonHeight: 168,
                onRetry: () => ref.invalidate(cadreAdminOverviewProvider),
                dataBuilder: (stats) {
                  return CocoonCard(
                    showThread: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'TOTAL DATA MASTER & REFERENSI',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.secondary,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.totalParents}',
                                label: 'Akun Orang Tua',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.totalChildren}',
                                label: 'Master Balita',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.totalSchedulesInMonth}',
                                label: 'Master Jadwal',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.totalVaccineReferences}',
                                label: 'Ref. Vaksin',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'TRANSAKSI KUNJUNGAN PER STATUS',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.secondary,
                                letterSpacing: 0.6,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Total: ${stats.totalQueueTransactions}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.tertiaryFixed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.waitingCount}',
                                label: '1. Menunggu',
                                accentColor: AppColors.statusTerdaftar,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.examiningCount}',
                                label: '2. Diperiksa',
                                accentColor: AppColors.statusDiperiksa,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AdminStatBox(
                                value: '${stats.doneCount}',
                                label: '3. Selesai',
                                accentColor: AppColors.statusSelesai,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. Menu Pengaturan Akun
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  AppStrings.accountSettingsHeading,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              CocoonCard(
                showThread: false,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsMenuRow(
                      icon: Symbols.person_add,
                      label: AppStrings.menuCreateParentAccount,
                      onTap: () => context.push(AppRoutes.parentRegistration),
                    ),
                    const Divider(height: 1),
                    _SettingsMenuRow(
                      icon: Symbols.family_restroom,
                      label: AppStrings.menuManageParentChildren,
                      onTap: () => context.push(AppRoutes.familyManagement),
                    ),
                    const Divider(height: 1),
                    _SettingsMenuRow(
                      icon: Symbols.person,
                      label: AppStrings.menuEditProfileWhatsapp,
                      onTap: () => _openEditProfileSheet(context, ref),
                    ),
                    const Divider(height: 1),
                    _SettingsMenuRow(
                      icon: Symbols.lock,
                      label: AppStrings.menuChangePassword,
                      onTap: () => _openChangePasswordSheet(context, ref),
                    ),
                    const Divider(height: 1),
                    ToggleRow(
                      label: AppStrings.menuNotificationReminder,
                      leadingIcon: Symbols.notifications_active,
                      leadingIconColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 6,
                      ),
                      value: notifAsync.asData?.value ?? true,
                      onChanged: (enabled) async {
                        final cadreId = user?.id ?? 'usr-cadre-01';
                        await ref
                            .read(cadreAccountRepositoryProvider)
                            .setSessionNotificationEnabled(
                              cadreId: cadreId,
                              enabled: enabled,
                            );
                        await ref
                            .read(notificationServiceProvider)
                            .setCadreSessionReminderEnabled(enabled);
                        ref.invalidate(cadreNotificationPrefProvider);
                      },
                    ),
                    const Divider(height: 1),
                    _SettingsMenuRow(
                      icon: Symbols.support_agent,
                      label: AppStrings.puskesmasAdminHelp,
                      onTap: () =>
                          showPuskesmasSupportSheet(context, ref, poskoLabel),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3B. Panel Uji Fitur Perangkat (F6: Notifikasi Lokal Pop-up & WhatsApp)
              DeviceNotificationTesterCard(
                roleLabel: 'Kader Posyandu',
                defaultWhatsapp: user?.phone ?? '081322004412',
                sampleSubjectName: poskoLabel,
              ),
              const SizedBox(height: AppSpacing.lg),

              // 4. Tombol Keluar dari Akun & Catatan Kepatuhan
              DangerPillButton(
                label: AppStrings.logoutButton,
                leadingIcon: Symbols.logout,
                onPressed: () => _confirmLogout(context, ref),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.shortSatusehatLine,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleChangePosko(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authSessionProvider).user;
    final currentId = user?.posyanduId ?? MockDataStore.defaultPosyanduId;
    final picked = await showPosyanduPickerSheet(
      context: context,
      currentPosyanduId: currentId,
    );
    if (picked != null) {
      final updatedUser = await ref
          .read(cadreAccountRepositoryProvider)
          .updateActivePosko(
            cadreId: user?.id ?? 'usr-cadre-01',
            posyanduId: picked.id,
          );
      ref.read(selectedPosyanduIdProvider.notifier).select(picked.id);
      ref.read(authSessionProvider.notifier).updateCurrentUser(updatedUser);
      ref.invalidate(activePosyanduProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Posko aktif diubah ke ${picked.name}.')),
        );
      }
    }
  }

  void _openEditProfileSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(authSessionProvider).user;
    final nameCtrl = TextEditingController(
      text: user?.fullName ?? 'Bidan Siti Aminah',
    );
    final phoneCtrl = TextEditingController(
      text: user?.phone ?? '081322004412',
    );
    final formKey = GlobalKey<FormState>();

    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.menuEditProfileWhatsapp,
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: nameCtrl,
              label: 'Nama Lengkap Petugas',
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
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final updated = await ref
                    .read(cadreAccountRepositoryProvider)
                    .updateProfileAndPhone(
                      cadreId: user?.id ?? 'usr-cadre-01',
                      fullName: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                    );
                ref
                    .read(authSessionProvider.notifier)
                    .updateCurrentUser(updated);
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Profil kader berhasil diperbarui.'),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openChangePasswordSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(authSessionProvider).user;
    final pwdCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.menuChangePassword,
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              controller: pwdCtrl,
              label: 'Kata Sandi Baru',
              validator: AppValidators.password,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryPillButton(
              label: AppStrings.saveAction,
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                await ref
                    .read(cadreAccountRepositoryProvider)
                    .changePassword(
                      cadreId: user?.id ?? 'usr-cadre-01',
                      newPassword: pwdCtrl.text,
                    );
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Kata sandi akun berhasil diperbarui.'),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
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
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    if (confirmed == true) {
      await ref.read(authSessionProvider.notifier).logout();
    }
  }
}

class _PerformanceTile extends StatelessWidget {
  const _PerformanceTile({
    required this.value,
    required this.label,
    this.valueColor = AppColors.textPrimary,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return CocoonCard(
      showThread: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppTypography.displayNumberSm.copyWith(color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

class _SettingsMenuRow extends StatelessWidget {
  const _SettingsMenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.secondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: AppTypography.bodyMdMedium)),
              const Icon(
                Symbols.chevron_right,
                size: 22,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminStatBox extends StatelessWidget {
  const _AdminStatBox({
    required this.value,
    required this.label,
    this.accentColor = AppColors.textPrimary,
  });

  final String value;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.65),
        borderRadius: AppRadius.mdBorder,
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: AppTypography.headlineSm.copyWith(color: accentColor),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                fontSize: 10.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

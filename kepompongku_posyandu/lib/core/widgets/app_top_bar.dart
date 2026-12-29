import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../shared/models/enums.dart';
import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'avatar_circle.dart';
import 'kepompong_logo.dart';
import 'status_chip.dart';

/// Top Bar untuk layar Orang Tua (Beranda & Perkembangan Anak):
/// Logo kecil + `"KEPOMPONGKU"` + judul layar + tombol lonceng + `AvatarCircle`.
class ParentTopBar extends StatelessWidget implements PreferredSizeWidget {
  const ParentTopBar({
    super.key,
    required this.title,
    this.onNotificationTap,
    this.onAvatarTap,
    this.userInitials,
  });

  final String title;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  final String? userInitials;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.topBarHeight);

  @override
  Widget build(BuildContext context) {
    return _BlurredTopBarContainer(
      child: Row(
        children: [
          const KepompongLogo(size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.appNameUpper,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.secondary,
                    letterSpacing: 1.0,
                    height: 1.1,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineSm.copyWith(height: 1.2),
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: Symbols.notifications,
            iconSize: 22,
            iconColor: AppColors.onSurfaceVariant,
            semanticLabel: AppStrings.semanticsNotifications,
            onPressed: onNotificationTap,
          ),
          AvatarCircle(initials: userInitials, onTap: onAvatarTap),
        ],
      ),
    );
  }
}

/// Top Bar untuk 3 tab utama Kader (Antrean, Jadwal, Riwayat):
/// Nama Posyandu + chip `"Kader Aktif"` + subjudul + tombol lonceng + `AvatarCircle`.
class CadreTopBar extends StatelessWidget implements PreferredSizeWidget {
  const CadreTopBar({
    super.key,
    required this.posyanduName,
    required this.subtitle,
    this.onNotificationTap,
    this.onAvatarTap,
    this.cadreInitials,
  });

  final String posyanduName;
  final String subtitle;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  final String? cadreInitials;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.topBarHeight);

  @override
  Widget build(BuildContext context) {
    return _BlurredTopBarContainer(
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        posyanduName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineSm.copyWith(height: 1.2),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          AppStrings.badgeActiveCadre,
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.secondary.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: Symbols.notifications,
            iconSize: 22,
            iconColor: AppColors.onSurfaceVariant,
            semanticLabel: AppStrings.semanticsNotifications,
            onPressed: onNotificationTap,
          ),
          AvatarCircle(initials: cadreInitials, onTap: onAvatarTap),
        ],
      ),
    );
  }
}

/// Top Bar untuk layar tumpukan (stack): Pemeriksaan Balita, Akun Kader,
/// Daftar Akun Orang Tua, atau Galeri Komponen.
class AppStackTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppStackTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.showActiveCadreChip = false,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final bool showActiveCadreChip;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.topBarHeight);

  @override
  Widget build(BuildContext context) {
    return _BlurredTopBarContainer(
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-8, 0),
            child: AppIconButton(
              icon: Symbols.arrow_back,
              iconColor: AppColors.onSurface,
              semanticLabel: AppStrings.semanticsBack,
              onPressed: onBack ?? () => Navigator.maybePop(context),
            ),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headlineSm,
            ),
          ),
          if (trailing != null)
            trailing!
          else if (showActiveCadreChip)
            const StatusChip(
              variant: StatusChipVariant.selesai,
              customLabel: AppStrings.badgeActiveCadre,
              leadingIcon: null,
            ),
        ],
      ),
    );
  }
}

class _BlurredTopBarContainer extends StatelessWidget {
  const _BlurredTopBarContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow.withValues(alpha: 0.96),
            border: Border(
              bottom: BorderSide(
                color: AppColors.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: AppSpacing.topBarHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.margin,
                ),
                child: child,
              ),
            ),
          ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cocoon_card.dart';
import '../../../../core/widgets/silk_thread.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';

/// Kartu Jadwal Sesi Posyandu (`SessionCard`) pada Layar #8:
/// Dilengkapi tombol CRUD `Ubah` & `Hapus` untuk pemenuhan F2 Master Data 2.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.onOpenQueue,
    required this.onSendNotification,
    this.onEdit,
    this.onDelete,
  });

  final PosyanduSession session;
  final VoidCallback onOpenQueue;
  final VoidCallback onSendNotification;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isActive = session.status == SessionStatus.active;
    final isUpcoming = session.status == SessionStatus.upcoming;

    final overlineLabel = isActive
        ? AppStrings.todaySessionUpper
        : (isUpcoming ? AppStrings.upcomingUpper : 'SELESAI');

    final countdown = AppDateUtils.formatCountdownLabel(
      targetDate: session.date,
      referenceDate: AppConfig.cadreReferenceDate,
    );

    return CocoonCard(
      threadAnchor: isActive
          ? SilkThreadAnchor.topRight
          : SilkThreadAnchor.bottomLeft,
      isActiveGlow: isActive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: AppSpacing.sm,
            runSpacing: 6,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 210),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      overlineLabel.toUpperCase(),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.secondary.withValues(alpha: 0.82),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(session.title, style: AppTypography.headlineSm),
                  ],
                ),
              ),
              if (isActive)
                const StatusChip(variant: StatusChipVariant.sedangAktif)
              else if (isUpcoming)
                StatusChip(
                  variant: StatusChipVariant.terdaftar,
                  customLabel: countdown,
                )
              else
                const StatusChip(variant: StatusChipVariant.selesai),
            ],
          ),
          const SizedBox(height: 12),

          // Tanggal & Jam
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Icon(
                isActive ? Symbols.schedule : Symbols.calendar_today,
                size: 19,
                color: AppColors.secondary,
              ),
              Text(
                AppDateUtils.formatFullDate(session.date),
                style: AppTypography.labelMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('•', style: AppTypography.caption),
              Text(
                session.timeRangeLabel,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Lokasi
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Symbols.location_on,
                  size: 19,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  session.location,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Kotak Layanan Posyandu
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow.withValues(alpha: 0.72),
              borderRadius: AppRadius.mdBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (isActive
                            ? AppStrings.scheduledPosyanduServiceUpper
                            : AppStrings.posyanduServiceUpper)
                        .toUpperCase(),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.secondary.withValues(alpha: 0.75),
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.servicesJoined,
                    style: AppTypography.labelMd.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (isActive || session.status == SessionStatus.finished) ...[
            // Progress Bar Kehadiran Balita
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Symbols.family_restroom,
                      size: 18,
                      color: AppColors.tertiaryFixedDim,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.toddlerAttendanceLabel,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                RichText(
                  text: TextSpan(
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text:
                            '${session.attendedCount} / ${session.targetCount} Balita ',
                      ),
                      TextSpan(
                        text: '(${session.attendancePercent}%)',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.tertiaryFixedDim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: AppRadius.pillBorder,
              child: LinearProgressIndicator(
                minHeight: 8,
                value: session.attendanceRatio,
                backgroundColor: AppColors.surfaceContainerHighest,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.tertiaryFixedDim,
                ),
              ),
            ),
            if (isActive) ...[
              const SizedBox(height: 14),
              PrimaryPillButton(
                label: AppStrings.openThisSessionQueue,
                leadingIcon: Symbols.sensor_occupied,
                minHeight: AppSpacing.minTouchTarget,
                onPressed: onOpenQueue,
              ),
            ],
          ] else ...[
            // Sesi Mendatang: jumlah orang tua terdaftar + Kirim Notif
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
                      Symbols.how_to_reg,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${session.registeredParentCount} Orang Tua Terdaftar',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  borderRadius: AppRadius.defaultBorder,
                  onTap: onSendNotification,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Symbols.forward_to_inbox,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.sendNotifAction,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Baris Aksi CRUD Master Jadwal (Ubah & Hapus — F2)
          if (onEdit != null || onDelete != null) ...[
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: AppColors.outlineVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (isActive)
                  TextButton.icon(
                    onPressed: onSendNotification,
                    icon: const Icon(
                      Symbols.notifications_active,
                      size: 16,
                      color: AppColors.tertiaryFixed,
                    ),
                    label: Text(
                      'Kirim Pengingat',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.tertiaryFixed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(
                      Symbols.edit_calendar,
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
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: onDelete,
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
        ],
      ),
    );
  }
}

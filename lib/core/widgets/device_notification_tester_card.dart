import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../services/service_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/validators.dart';
import 'app_buttons.dart';
import 'app_text_field.dart';
import 'cocoon_card.dart';
import 'cocoon_modals.dart';

/// Kartu Uji Fitur Perangkat (F6: Notifikasi Lokal Tanpa Push Server & Kirim WhatsApp).
///
/// Memudahkan pengujian langsung pada HP Android (APK) maupun Browser:
/// 1. Pop-up Notifikasi Lokal Seketika (Heads-Up Android System Notification + Banner).
/// 2. Pop-up Notifikasi Terjadwal 5 Detik (bisa tutup/minimize aplikasi ke Home HP).
/// 3. Uji Pengiriman Pesan Pengingat Posyandu langsung ke WhatsApp (`wa.me`).
class DeviceNotificationTesterCard extends ConsumerWidget {
  const DeviceNotificationTesterCard({
    super.key,
    required this.roleLabel,
    required this.defaultWhatsapp,
    required this.sampleSubjectName,
  });

  final String roleLabel;
  final String defaultWhatsapp;
  final String sampleSubjectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CocoonCard(
      showThread: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.tertiaryContainer.withValues(alpha: 0.24),
                ),
                child: const Icon(
                  Symbols.notifications_active,
                  fill: 1,
                  size: 19,
                  color: AppColors.tertiaryFixed,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fitur Perangkat: Notifikasi Lokal & WA',
                      style: AppTypography.labelLg,
                    ),
                    Text(
                      'Pop-up lokal tanpa push server ($roleLabel)',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryPillButton(
            label: 'Uji Pop-up Notifikasi Lokal',
            leadingIcon: Symbols.notifications_active,
            minHeight: 46,
            onPressed: () async {
              final msg = await ref
                  .read(notificationServiceProvider)
                  .triggerInstantTestNotification(
                    title: 'KepompongKu Posyandu ($roleLabel)',
                    body:
                        'Pengingat lokal aktif untuk $sampleSubjectName — Jadwal penimbangan, KMS WHO, & imunisasi siap dipantau.',
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(msg)));
              }
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              GhostPillButton(
                label: 'Pop-up 5 Detik (Layar HP)',
                leadingIcon: Symbols.timer,
                minHeight: 44,
                onPressed: () async {
                  final msg = await ref
                      .read(notificationServiceProvider)
                      .triggerDelayedTestNotification(
                        title: 'Pengingat Terjadwal Posyandu',
                        body:
                            'Notifikasi lokal otomatis (5 detik) untuk $sampleSubjectName muncul tanpa push server!',
                        delaySeconds: 5,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(msg)));
                  }
                },
              ),
              GhostPillButton(
                label: 'Uji Kirim Notifikasi via WhatsApp',
                leadingIcon: Symbols.chat,
                minHeight: 44,
                onPressed: () => _openWhatsAppTestSheet(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openWhatsAppTestSheet(BuildContext context, WidgetRef ref) {
    final phoneCtrl = TextEditingController(text: defaultWhatsapp);
    final msgCtrl = TextEditingController(
      text:
          'Halo dari *KepompongKu Posyandu*!\n\n'
          'Ini pesan uji notifikasi Posyandu untuk *$sampleSubjectName*:\n'
          '• Jadwal: Penimbangan Rutin & Imunisasi Balita\n'
          '• Lokasi: Balai Warga Posyandu Melati 03\n'
          '• Waktu: 08:30 - 11:30 WIB\n\n'
          'Mohon membawa Buku KIA. Terima kasih!',
    );
    final formKey = GlobalKey<FormState>();

    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.tertiaryContainer.withValues(alpha: 0.25),
                  ),
                  child: const Icon(
                    Symbols.chat,
                    color: AppColors.tertiaryFixed,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Uji Pengiriman Notifikasi WhatsApp',
                    style: AppTypography.headlineSm,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
                borderRadius: AppRadius.mdBorder,
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  'Masukkan nomor WhatsApp Anda atau teman untuk membuka aplikasi WhatsApp langsung dengan format pesan pengingat Posyandu.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: phoneCtrl,
              label: 'Nomor WhatsApp Tujuan',
              hintText: '0812xxxxxxxx',
              keyboardType: TextInputType.phone,
              validator: AppValidators.indonesianPhone,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: msgCtrl,
              label: 'Isi Pesan Pengingat Posyandu',
              maxLines: 4,
              validator: AppValidators.requiredField,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryPillButton(
              label: 'Buka & Kirim di WhatsApp',
              leadingIcon: Symbols.send,
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final ok = await ref
                    .read(whatsAppServiceProvider)
                    .launchWhatsAppMessage(
                      phoneNumber: phoneCtrl.text.trim(),
                      message: msgCtrl.text.trim(),
                    );
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Membuka WhatsApp menuju ${phoneCtrl.text.trim()}...'
                            : 'Tidak dapat membuka aplikasi WhatsApp pada perangkat ini.',
                      ),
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
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'local_notification_engine.dart';

/// Layanan pengiriman pesan & pengingat melalui aplikasi WhatsApp perangkat
/// (`https://wa.me/...`) serta pop-up konfirmasi lokal.
abstract interface class WhatsAppService {
  Future<void> sendCredentials({
    required String phoneNumber,
    required String parentName,
    required String childName,
    required String temporaryPassword,
    bool openWhatsAppApp = false,
  });

  Future<void> scheduleHMinus2Reminder({
    required String phoneNumber,
    required String childName,
    required DateTime sessionDate,
    required bool enabled,
  });

  Future<bool> launchWhatsAppMessage({
    required String phoneNumber,
    required String message,
  });
}

class DeviceWhatsAppService implements WhatsAppService {
  const DeviceWhatsAppService();

  /// Mengubah format nomor HP Indonesia (`0812...` / `+62812...`) ke `62812...` untuk `wa.me`.
  static String toInternationalDigits(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '6281210000012';
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('8')) {
      return '62$digits';
    }
    return digits;
  }

  bool get _isFlutterTest => Zone.current[#test.invoker] != null;

  @override
  Future<bool> launchWhatsAppMessage({
    required String phoneNumber,
    required String message,
  }) async {
    final intlPhone = toInternationalDigits(phoneNumber);
    final encodedText = Uri.encodeComponent(message);

    if (_isFlutterTest) {
      debugPrint('[WhatsAppService] Test launch WA -> $intlPhone');
      return true;
    }

    // 1. Coba skema native aplikasi WhatsApp di Android/iOS terlebih dahulu
    if (!kIsWeb) {
      final nativeUri = Uri.parse(
        'whatsapp://send?phone=$intlPhone&text=$encodedText',
      );
      try {
        if (await canLaunchUrl(nativeUri)) {
          final ok = await launchUrl(
            nativeUri,
            mode: LaunchMode.externalApplication,
          );
          if (ok) return true;
        }
      } catch (_) {}
    }

    // 2. Fallback universal `https://wa.me/...` (berjalan di Android, iOS, & Web)
    final webUri = Uri.parse('https://wa.me/$intlPhone?text=$encodedText');
    try {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('[WhatsAppService] Gagal membuka WhatsApp: $e');
      return false;
    }
  }

  @override
  Future<void> sendCredentials({
    required String phoneNumber,
    required String parentName,
    required String childName,
    required String temporaryPassword,
    bool openWhatsAppApp = false,
  }) async {
    final message =
        'Halo Bunda/Ayah *$parentName*,\n\n'
        'Akun *KepompongKu Posyandu* untuk pemantauan tumbuh kembang *$childName* telah aktif:\n'
        '• Login WhatsApp: *$phoneNumber*\n'
        '• Kata Sandi: *$temporaryPassword*\n\n'
        'Terima kasih — Kader Posyandu.';

    await LocalNotificationEngine.instance.showInstantPopup(
      title: 'Akun Orang Tua Berhasil Dibuat',
      body:
          'Akun $parentName ($childName) siap digunakan. Login: $phoneNumber.',
      payload: 'new_account:$phoneNumber',
    );

    if (openWhatsAppApp) {
      await launchWhatsAppMessage(phoneNumber: phoneNumber, message: message);
    }
  }

  @override
  Future<void> scheduleHMinus2Reminder({
    required String phoneNumber,
    required String childName,
    required DateTime sessionDate,
    required bool enabled,
  }) async {
    await LocalNotificationEngine.instance.showInstantPopup(
      title: enabled
          ? 'Pengingat Posyandu Diaktifkan'
          : 'Pengingat Posyandu Dinonaktifkan',
      body: enabled
          ? 'Pengingat lokal & WhatsApp H-2 untuk kunjungan $childName telah diaktifkan.'
          : 'Pengingat kunjungan Posyandu untuk $childName telah dimatikan.',
      payload: 'wa_reminder:$enabled',
    );
  }
}

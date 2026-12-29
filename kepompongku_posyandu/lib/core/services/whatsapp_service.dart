import 'package:flutter/foundation.dart';

/// Layanan pengiriman pesan WhatsApp untuk kredensial akun baru & pengingat jadwal H-2.
abstract interface class WhatsAppService {
  Future<void> sendCredentials({
    required String phoneNumber,
    required String parentName,
    required String childName,
    required String temporaryPassword,
  });

  Future<void> scheduleHMinus2Reminder({
    required String phoneNumber,
    required String childName,
    required DateTime sessionDate,
    required bool enabled,
  });
}

class StubWhatsAppService implements WhatsAppService {
  const StubWhatsAppService();

  @override
  Future<void> sendCredentials({
    required String phoneNumber,
    required String parentName,
    required String childName,
    required String temporaryPassword,
  }) async {
    // TODO(INTEGRATION): Hubungkan ke WhatsApp Business Cloud API / gateway resmi
    // Puskesmas untuk mengirim template pesan kredensial akun Orang Tua.
    await Future<void>.delayed(const Duration(milliseconds: 320));
    debugPrint(
      '[WhatsAppService] Kredensial akun $parentName ($childName) dikirim ke $phoneNumber',
    );
  }

  @override
  Future<void> scheduleHMinus2Reminder({
    required String phoneNumber,
    required String childName,
    required DateTime sessionDate,
    required bool enabled,
  }) async {
    // TODO(INTEGRATION): Daftarkan atau batalkan job terjadwal pengingat H-2
    // di backend worker untuk nomor WhatsApp Orang Tua.
    await Future<void>.delayed(const Duration(milliseconds: 280));
    debugPrint(
      '[WhatsAppService] Pengingat H-2 $childName ($phoneNumber) -> enabled=$enabled',
    );
  }
}

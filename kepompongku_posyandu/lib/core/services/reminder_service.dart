import 'package:flutter/foundation.dart';

/// Layanan pengingat jadwal imunisasi balita pada perangkat Orang Tua.
abstract interface class ReminderService {
  Future<String> scheduleImmunizationReminder({
    required String childName,
    required String vaccineName,
  });
}

class StubReminderService implements ReminderService {
  const StubReminderService();

  @override
  Future<String> scheduleImmunizationReminder({
    required String childName,
    required String vaccineName,
  }) async {
    // TODO(INTEGRATION): Hubungkan ke `flutter_local_notifications` / kalender perangkat
    // serta jadwal pengingat backend KIA.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    debugPrint(
      '[ReminderService] Pengingat imunisasi $vaccineName untuk $childName dipasang',
    );
    return 'Pengingat imunisasi $vaccineName untuk $childName berhasil diaktifkan.';
  }
}

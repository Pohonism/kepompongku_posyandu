import 'package:flutter/foundation.dart';

import 'local_notification_engine.dart';

/// Layanan pengingat lokal jadwal imunisasi balita pada perangkat Orang Tua.
abstract interface class ReminderService {
  Future<String> scheduleImmunizationReminder({
    required String childName,
    required String vaccineName,
  });
}

class LocalReminderService implements ReminderService {
  const LocalReminderService();

  @override
  Future<String> scheduleImmunizationReminder({
    required String childName,
    required String vaccineName,
  }) async {
    final msg =
        'Pengingat imunisasi $vaccineName untuk $childName berhasil diaktifkan.';
    await LocalNotificationEngine.instance.showInstantPopup(
      title: 'Pengingat Imunisasi $vaccineName',
      body:
          'Jadwal vaksinasi $vaccineName untuk $childName telah disimpan di pengingat lokal perangkat ini.',
      payload: 'immunization:$childName:$vaccineName',
    );
    debugPrint('[ReminderService] $msg');
    return msg;
  }
}

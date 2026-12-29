import 'package:flutter/foundation.dart';

import 'local_notification_engine.dart';

/// Layanan notifikasi lokal perangkat (F6: Notifikasi lokal tanpa push server)
/// untuk pengingat jadwal Posyandu, panggilan antrean, & hasil pemeriksaan.
abstract interface class NotificationService {
  Future<String> sendSessionBroadcast({
    required String sessionId,
    required String sessionTitle,
    required int recipientCount,
  });

  Future<void> setCadreSessionReminderEnabled(bool enabled);

  Future<String> triggerInstantTestNotification({
    required String title,
    required String body,
  });

  Future<String> triggerDelayedTestNotification({
    required String title,
    required String body,
    int delaySeconds = 5,
  });
}

class LocalDeviceNotificationService implements NotificationService {
  const LocalDeviceNotificationService();

  @override
  Future<String> sendSessionBroadcast({
    required String sessionId,
    required String sessionTitle,
    required int recipientCount,
  }) async {
    final msg =
        'Notifikasi jadwal "$sessionTitle" disiarkan untuk $recipientCount orang tua terdaftar.';
    await LocalNotificationEngine.instance.showInstantPopup(
      title: 'Pengingat Jadwal Posyandu',
      body:
          'Sesi "$sessionTitle" segera berlangsung. Pastikan buku KIA & jadwal imunisasi balita siap ($recipientCount keluarga terdaftar).',
      payload: 'session:$sessionId',
    );
    debugPrint('[NotificationService] $msg');
    return msg;
  }

  @override
  Future<void> setCadreSessionReminderEnabled(bool enabled) async {
    await LocalNotificationEngine.instance.showInstantPopup(
      title: enabled
          ? 'Pengingat Sesi Posyandu Aktif'
          : 'Pengingat Sesi Posyandu Dinonaktifkan',
      body: enabled
          ? 'Perangkat ini akan menampilkan pop-up notifikasi lokal H-1 & pagi hari pelaksanaan Posyandu.'
          : 'Pengingat lokal jadwal sesi Posyandu pada perangkat ini telah dimatikan.',
      payload: 'cadre_pref:$enabled',
    );
  }

  @override
  Future<String> triggerInstantTestNotification({
    required String title,
    required String body,
  }) async {
    await LocalNotificationEngine.instance.showInstantPopup(
      title: title,
      body: body,
      payload: 'test_instant',
    );
    return 'Pop-up notifikasi lokal berhasil ditampilkan pada perangkat.';
  }

  @override
  Future<String> triggerDelayedTestNotification({
    required String title,
    required String body,
    int delaySeconds = 5,
  }) async {
    await LocalNotificationEngine.instance.scheduleDelayedPopup(
      title: title,
      body: body,
      delaySeconds: delaySeconds,
      payload: 'test_delayed',
    );
    return 'Notifikasi lokal dijadwalkan muncul dalam $delaySeconds detik (silakan tekan tombol Home HP untuk menguji di layar utama).';
  }
}

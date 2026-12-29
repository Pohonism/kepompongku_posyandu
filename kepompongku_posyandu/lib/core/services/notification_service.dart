import 'package:flutter/foundation.dart';

/// Layanan push/local notification untuk siaran jadwal Posyandu & pengingat sesi.
abstract interface class NotificationService {
  Future<String> sendSessionBroadcast({
    required String sessionId,
    required String sessionTitle,
    required int recipientCount,
  });

  Future<void> setCadreSessionReminderEnabled(bool enabled);
}

class StubNotificationService implements NotificationService {
  const StubNotificationService();

  @override
  Future<String> sendSessionBroadcast({
    required String sessionId,
    required String sessionTitle,
    required int recipientCount,
  }) async {
    // TODO(INTEGRATION): Hubungkan dengan FCM / layanan notifikasi backend
    // untuk menyiarkan pengingat jadwal sesi Posyandu.
    await Future<void>.delayed(const Duration(milliseconds: 380));
    debugPrint(
      '[NotificationService] Broadcast sesi $sessionId ($sessionTitle) ke $recipientCount orang tua',
    );
    return 'Notifikasi jadwal "$sessionTitle" dikirim ke $recipientCount orang tua terdaftar.';
  }

  @override
  Future<void> setCadreSessionReminderEnabled(bool enabled) async {
    // TODO(INTEGRATION): Simpan topik langganan FCM & jadwal local notification perangkat.
    await Future<void>.delayed(const Duration(milliseconds: 220));
    debugPrint('[NotificationService] Pengingat sesi kader = $enabled');
  }
}

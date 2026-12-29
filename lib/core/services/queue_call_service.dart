import 'package:flutter/foundation.dart';

import 'local_notification_engine.dart';

/// Layanan pemanggilan nomor antrean Posyandu disertai pop-up notifikasi lokal.
abstract interface class QueueCallService {
  Future<String> callQueueEntry({
    required int queueNumber,
    required String childName,
    required String motherName,
  });
}

class LocalQueueCallService implements QueueCallService {
  const LocalQueueCallService();

  @override
  Future<String> callQueueEntry({
    required int queueNumber,
    required String childName,
    required String motherName,
  }) async {
    final msg =
        'Memanggil Antrean #$queueNumber — $childName (Ibu $motherName) menuju Meja Pemeriksaan.';
    await LocalNotificationEngine.instance.showInstantPopup(
      title: 'Panggilan Antrean Posyandu #$queueNumber',
      body:
          'Balita $childName (Orang Tua: $motherName) silakan menuju Meja Pemeriksaan & Penimbangan.',
      payload: 'queue_call:$queueNumber',
    );
    debugPrint('[QueueCallService] $msg');
    return msg;
  }
}

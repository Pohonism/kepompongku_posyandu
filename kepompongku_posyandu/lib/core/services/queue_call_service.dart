import 'package:flutter/foundation.dart';

/// Layanan pemanggilan nomor antrean Posyandu (layar ruang tunggu / pengeras suara / notifikasi ibu).
abstract interface class QueueCallService {
  Future<String> callQueueEntry({
    required int queueNumber,
    required String childName,
    required String motherName,
  });
}

class StubQueueCallService implements QueueCallService {
  const StubQueueCallService();

  @override
  Future<String> callQueueEntry({
    required int queueNumber,
    required String childName,
    required String motherName,
  }) async {
    // TODO(INTEGRATION): Trigger notifikasi push real-time ke ponsel Orang Tua
    // dan layar/audio pemanggil antrean Meja 2 Posyandu.
    await Future<void>.delayed(const Duration(milliseconds: 320));
    debugPrint(
      '[QueueCallService] Memanggil antrean #$queueNumber ($childName - Ibu $motherName)',
    );
    return 'Memanggil Antrean #$queueNumber — $childName (Ibu $motherName) menuju Meja Pemeriksaan.';
  }
}

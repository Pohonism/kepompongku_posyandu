import 'package:flutter/foundation.dart';

/// Layanan pemindai kode QR / barcode Buku KIA & kartu KMS balita.
abstract interface class QrScannerService {
  Future<String?> scanKmsCode();
}

class StubQrScannerService implements QrScannerService {
  const StubQrScannerService();

  @override
  Future<String?> scanKmsCode() async {
    // TODO(INTEGRATION): Integrasikan kamera pemindai QR (`mobile_scanner`)
    // untuk membaca ID unik balita / NIK pada stiker Buku KIA.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    debugPrint('[QrScannerService] Pemindai QR dibuka (simulasi Rayyan)');
    return 'Rayyan Al-Fatih';
  }
}

import 'package:flutter/foundation.dart';

/// Layanan ekspor / unduh rekam KMS & surat bukti pemeriksaan balita (PDF).
abstract interface class ExportService {
  Future<String> downloadKmsRecord({
    required String examinationId,
    required String childName,
  });
}

class StubExportService implements ExportService {
  const StubExportService();

  @override
  Future<String> downloadKmsRecord({
    required String examinationId,
    required String childName,
  }) async {
    // TODO(INTEGRATION): Hasilkan dokumen PDF KMS resmi atau unduh berkas
    // dari endpoint `/examinations/{id}/kms-pdf`.
    await Future<void>.delayed(const Duration(milliseconds: 360));
    debugPrint(
      '[ExportService] Mengunduh PDF rekam KMS $childName (exam=$examinationId)',
    );
    return 'Rekam KMS digital $childName siap diunduh (stub PDF).';
  }
}

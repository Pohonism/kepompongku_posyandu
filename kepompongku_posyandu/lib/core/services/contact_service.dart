import 'package:flutter/foundation.dart';

/// Layanan eksternal untuk membuka kanal konsultasi Bidan/Kader atau
/// menghubungi Admin Puskesmas.
abstract interface class ContactService {
  Future<String> openCadreConsultation({
    required String midwifeName,
    required String childName,
  });

  Future<String> openPuskesmasAdminSupport({required String posyanduName});
}

class StubContactService implements ContactService {
  @override
  Future<String> openCadreConsultation({
    required String midwifeName,
    required String childName,
  }) async {
    // TODO(INTEGRATION): Hubungkan dengan `url_launcher` ke tautan WhatsApp
    // resmi Bidan Pembina / ruang konsultasi KIA Puskesmas.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    debugPrint(
      '[ContactService] Konsultasi dibuka untuk $childName -> $midwifeName',
    );
    return 'Permintaan konsultasi dengan $midwifeName telah disiapkan.';
  }

  @override
  Future<String> openPuskesmasAdminSupport({
    required String posyanduName,
  }) async {
    // TODO(INTEGRATION): Hubungkan dengan meja bantuan SIP / WhatsApp Admin
    // Puskesmas setempat.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    debugPrint('[ContactService] Bantuan Admin Puskesmas untuk $posyanduName');
    return 'Permintaan bantuan ke Admin Puskesmas ($posyanduName) tercatat.';
  }
}

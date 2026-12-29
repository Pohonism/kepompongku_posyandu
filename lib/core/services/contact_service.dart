import 'whatsapp_service.dart';

/// Layanan eksternal untuk membuka kanal konsultasi WhatsApp Bidan/Kader atau
/// menghubungi Admin Puskesmas.
abstract interface class ContactService {
  Future<String> openCadreConsultation({
    required String midwifeName,
    required String childName,
    String midwifePhone = '081210000001',
  });

  Future<String> openPuskesmasAdminSupport({
    required String posyanduName,
    String adminPhone = '081210000012',
  });
}

class WhatsAppContactService implements ContactService {
  const WhatsAppContactService({required WhatsAppService whatsAppService})
    : _whatsAppService = whatsAppService;

  final WhatsAppService _whatsAppService;

  @override
  Future<String> openCadreConsultation({
    required String midwifeName,
    required String childName,
    String midwifePhone = '081210000001',
  }) async {
    final text =
        'Assalamualaikum/Halo *$midwifeName*,\n'
        'Saya orang tua dari balita *$childName* ingin berkonsultasi mengenai hasil tumbuh kembang & jadwal imunisasi di KepompongKu Posyandu.';
    await _whatsAppService.launchWhatsAppMessage(
      phoneNumber: midwifePhone,
      message: text,
    );
    return 'Membuka WhatsApp konsultasi dengan $midwifeName untuk $childName.';
  }

  @override
  Future<String> openPuskesmasAdminSupport({
    required String posyanduName,
    String adminPhone = '081210000012',
  }) async {
    final text =
        'Halo *Admin Puskesmas*,\n'
        'Mohon bantuan teknis terkait akun/sinkronisasi *KepompongKu Posyandu* pada *$posyanduName*.';
    await _whatsAppService.launchWhatsAppMessage(
      phoneNumber: adminPhone,
      message: text,
    );
    return 'Membuka WhatsApp bantuan Admin Puskesmas ($posyanduName).';
  }
}

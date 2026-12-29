import '../../../../shared/models/enums.dart';
import '../domain/parent_registration_repository.dart';

class RemoteParentRegistrationRepository
    implements ParentRegistrationRepository {
  const RemoteParentRegistrationRepository();

  @override
  Future<ParentRegistrationResult> registerParentAndChild({
    required String parentFullName,
    required String whatsappNumber,
    required String temporaryPassword,
    required String childFullName,
    required DateTime birthDate,
    required Gender gender,
    required String posyanduId,
    String? childNik,
  }) {
    // TODO(DB): Buat akun `users` (role='parent') dan baris `children` dalam satu
    // transaksi atomik di backend, lalu trigger pengiriman WhatsApp kredensial.
    throw UnimplementedError(
      'RemoteParentRegistrationRepository.registerParentAndChild belum diimplementasikan',
    );
  }
}

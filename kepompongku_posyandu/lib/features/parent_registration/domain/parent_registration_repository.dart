import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';

class ParentRegistrationResult {
  const ParentRegistrationResult({required this.parent, required this.child});

  final AppUser parent;
  final Child child;
}

/// Kontrak repository pendaftaran akun Orang Tua & data Balita oleh Kader.
abstract interface class ParentRegistrationRepository {
  Future<ParentRegistrationResult> registerParentAndChild({
    required String parentFullName,
    required String whatsappNumber,
    required String temporaryPassword,
    required String childFullName,
    required DateTime birthDate,
    required Gender gender,
    required String posyanduId,
    String? childNik,
  });
}

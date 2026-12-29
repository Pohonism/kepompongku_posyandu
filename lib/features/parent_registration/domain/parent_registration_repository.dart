import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';

/// Input data satu balita tambahan saat pendaftaran akun Orang Tua multi-anak.
class NewChildDraft {
  const NewChildDraft({
    required this.fullName,
    required this.birthDate,
    required this.gender,
    this.nik,
  });

  final String fullName;
  final DateTime birthDate;
  final Gender gender;
  final String? nik;
}

class ParentRegistrationResult {
  const ParentRegistrationResult({
    required this.parent,
    required this.child,
    List<Child>? allChildren,
  }) : allChildren = allChildren ?? const [];

  final AppUser parent;
  final Child child;
  final List<Child> allChildren;

  List<Child> get effectiveChildren =>
      allChildren.isNotEmpty ? allChildren : [child];
}

/// Kontrak repository pendaftaran akun Orang Tua & 1 atau lebih Balita oleh Kader.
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
    List<NewChildDraft> additionalChildren = const [],
  });
}

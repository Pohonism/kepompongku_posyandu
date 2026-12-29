import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/enums.dart';

/// Kontrak repository autentikasi (F1: Register, Login, & Logout dengan 2 Role).
abstract interface class AuthRepository {
  Future<AppUser?> restoreSession();

  Future<AppUser> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  });

  Future<AppUser> loginCadre({
    required String identifier,
    required String password,
    required String posyanduId,
    required bool rememberMe,
  });

  Future<AppUser> registerParent({
    required String fullName,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    required String childFullName,
    required DateTime childBirthDate,
    required Gender childGender,
    String? childNik,
  });

  Future<AppUser> registerCadre({
    required String fullName,
    required String nikOrCadreId,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    String jabatan = 'Kader Posyandu',
  });

  Future<void> logout();
}

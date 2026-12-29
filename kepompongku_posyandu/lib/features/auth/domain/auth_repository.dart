import '../../../../shared/models/app_user.dart';

/// Kontrak repository autentikasi Orang Tua & Kader/Bidan.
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

  Future<void> logout();
}

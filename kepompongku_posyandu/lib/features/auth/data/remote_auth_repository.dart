import '../../../../shared/models/app_user.dart';
import '../domain/auth_repository.dart';

/// Kerangka implementasi jaringan/database untuk `AuthRepository`.
class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository();

  @override
  Future<AppUser?> restoreSession() {
    // TODO(DB): Baca token dari SessionStorage dan validasi profil aktif ke endpoint `/auth/me`.
    throw UnimplementedError(
      'RemoteAuthRepository.restoreSession belum diimplementasikan',
    );
  }

  @override
  Future<AppUser> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  }) {
    // TODO(DB): Panggil endpoint `/auth/parent/login` dengan nomor telepon terstandar & hash sandi.
    throw UnimplementedError(
      'RemoteAuthRepository.loginParent belum diimplementasikan',
    );
  }

  @override
  Future<AppUser> loginCadre({
    required String identifier,
    required String password,
    required String posyanduId,
    required bool rememberMe,
  }) {
    // TODO(DB): Panggil endpoint `/auth/cadre/login` beserta penugasan `posyandu_id` aktif.
    throw UnimplementedError(
      'RemoteAuthRepository.loginCadre belum diimplementasikan',
    );
  }

  @override
  Future<void> logout() {
    // TODO(DB): Cabut sesi server (`/auth/logout`) dan bersihkan token lokal.
    throw UnimplementedError(
      'RemoteAuthRepository.logout belum diimplementasikan',
    );
  }
}

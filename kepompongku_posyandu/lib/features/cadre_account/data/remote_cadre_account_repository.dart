import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/cadre_account_repository.dart';

class RemoteCadreAccountRepository implements CadreAccountRepository {
  const RemoteCadreAccountRepository();

  @override
  Future<CadreMonthlySummary> getMonthlyPerformance(String cadreId) {
    // TODO(DB): Ambil ringkasan capaian kader bulanan dari endpoint `/cadres/{id}/summary`.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.getMonthlyPerformance belum diimplementasikan',
    );
  }

  @override
  Future<AppUser> updateActivePosko({
    required String cadreId,
    required String posyanduId,
  }) {
    // TODO(DB): Update `posyandu_id` aktif kader pada tabel `users` / `cadre_assignments`.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.updateActivePosko belum diimplementasikan',
    );
  }

  @override
  Future<AppUser> updateProfileAndPhone({
    required String cadreId,
    required String fullName,
    required String phone,
  }) {
    // TODO(DB): Update `full_name` dan `phone` kader di tabel `users`.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.updateProfileAndPhone belum diimplementasikan',
    );
  }

  @override
  Future<void> changePassword({
    required String cadreId,
    required String newPassword,
  }) {
    // TODO(DB): Panggil endpoint ganti sandi terautentikasi `/auth/change-password`.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.changePassword belum diimplementasikan',
    );
  }

  @override
  Future<bool> getSessionNotificationEnabled(String cadreId) {
    // TODO(DB): Baca preferensi pengingat sesi kader.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.getSessionNotificationEnabled belum diimplementasikan',
    );
  }

  @override
  Future<void> setSessionNotificationEnabled({
    required String cadreId,
    required bool enabled,
  }) {
    // TODO(DB): Update preferensi pengingat sesi kader.
    throw UnimplementedError(
      'RemoteCadreAccountRepository.setSessionNotificationEnabled belum diimplementasikan',
    );
  }
}

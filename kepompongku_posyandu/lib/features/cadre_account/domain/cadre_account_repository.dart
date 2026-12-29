import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/summary_models.dart';

/// Kontrak repository profil, kinerja bulanan, dan pengaturan Akun Kader.
abstract interface class CadreAccountRepository {
  Future<CadreMonthlySummary> getMonthlyPerformance(String cadreId);

  Future<AppUser> updateActivePosko({
    required String cadreId,
    required String posyanduId,
  });

  Future<AppUser> updateProfileAndPhone({
    required String cadreId,
    required String fullName,
    required String phone,
  });

  Future<void> changePassword({
    required String cadreId,
    required String newPassword,
  });

  Future<bool> getSessionNotificationEnabled(String cadreId);

  Future<void> setSessionNotificationEnabled({
    required String cadreId,
    required bool enabled,
  });
}

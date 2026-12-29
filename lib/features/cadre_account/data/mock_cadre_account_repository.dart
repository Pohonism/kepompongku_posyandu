import '../../../../core/error/app_exception.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/cadre_account_repository.dart';

class MockCadreAccountRepository implements CadreAccountRepository {
  MockCadreAccountRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<CadreMonthlySummary> getMonthlyPerformance(String cadreId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return CadreMonthlySummary(
      examinedCount: _store.mayHistorySummary.totalExamined,
      sessionsDone: _store.cadreMonthlySummary.sessionsDone,
      syncPercent: _store.cadreMonthlySummary.syncPercent,
    );
  }

  @override
  Future<AppUser> updateActivePosko({
    required String cadreId,
    required String posyanduId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    final idx = _store.users.indexWhere((u) => u.id == cadreId);
    if (idx == -1) {
      throw const NotFoundException('Akun kader tidak ditemukan.');
    }
    final updated = _store.users[idx].copyWith(posyanduId: posyanduId);
    _store.users[idx] = updated;
    return updated;
  }

  @override
  Future<AppUser> updateProfileAndPhone({
    required String cadreId,
    required String fullName,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final idx = _store.users.indexWhere((u) => u.id == cadreId);
    if (idx == -1) {
      throw const NotFoundException('Akun kader tidak ditemukan.');
    }
    final updated = _store.users[idx].copyWith(
      fullName: fullName,
      phone: phone,
    );
    _store.users[idx] = updated;
    return updated;
  }

  @override
  Future<void> changePassword({
    required String cadreId,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _store.userPasswords[cadreId] = newPassword;
  }

  @override
  Future<bool> getSessionNotificationEnabled(String cadreId) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return _store.cadreSessionNotificationPrefs[cadreId] ?? true;
  }

  @override
  Future<void> setSessionNotificationEnabled({
    required String cadreId,
    required bool enabled,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    _store.cadreSessionNotificationPrefs[cadreId] = enabled;
  }
}

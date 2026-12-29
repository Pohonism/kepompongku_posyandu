import '../../../../core/error/app_exception.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/session_storage.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/enums.dart';
import '../domain/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({required this._store, required this._sessionStorage});

  final MockDataStore _store;
  final SessionStorage _sessionStorage;

  @override
  Future<AppUser?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _sessionStorage.readSavedUser();
  }

  @override
  Future<AppUser> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final normalized = MockDataStore.normalizePhone(phone);

    AppUser? matched;
    for (final user in _store.users) {
      if (user.role == UserRole.parent &&
          MockDataStore.normalizePhone(user.phone) == normalized) {
        matched = user;
        break;
      }
    }

    if (matched == null || _store.userPasswords[matched.id] != password) {
      throw const AuthException(
        AppStrings.errParentCredentialsInvalid,
        code: 'invalid_parent_credentials',
      );
    }

    await _sessionStorage.saveSession(
      user: matched,
      rememberMe: rememberMe,
      accessToken: 'mock-parent-token-${matched.id}',
    );
    return matched;
  }

  @override
  Future<AppUser> loginCadre({
    required String identifier,
    required String password,
    required String posyanduId,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 480));
    final normalizedId = (AppValidators.normalizeCadreIdentifier(identifier) ??
            identifier.trim())
        .toLowerCase();

    AppUser? matched;
    for (final user in _store.users) {
      if (user.role != UserRole.cadre) continue;
      final codeMatch = user.cadreCode?.toLowerCase() == normalizedId;
      final nikMatch = user.nik?.toLowerCase() == normalizedId;
      if (codeMatch || nikMatch) {
        matched = user;
        break;
      }
    }

    if (matched == null || _store.userPasswords[matched.id] != password) {
      throw const AuthException(
        AppStrings.errCadreCredentialsInvalid,
        code: 'invalid_cadre_credentials',
      );
    }

    final updatedUser = matched.copyWith(posyanduId: posyanduId);
    final idx = _store.users.indexWhere((u) => u.id == updatedUser.id);
    if (idx != -1) {
      _store.users[idx] = updatedUser;
    }

    await _sessionStorage.saveSession(
      user: updatedUser,
      rememberMe: rememberMe,
      accessToken: 'mock-cadre-token-${updatedUser.id}',
    );
    return updatedUser;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await _sessionStorage.clearSession();
  }
}

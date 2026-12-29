import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/session_storage.dart';
import '../../../../core/utils/age_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({required this._store, required this._sessionStorage});

  final MockDataStore _store;
  final SessionStorage _sessionStorage;

  @override
  Future<AppUser?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return _sessionStorage.readSavedUser();
  }

  @override
  Future<AppUser> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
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
    await Future<void>.delayed(const Duration(milliseconds: 380));
    final normalizedNik =
        AppValidators.normalizeCadreIdentifier(identifier) ?? identifier.trim();

    AppUser? matched;
    for (final user in _store.users) {
      if (user.role != UserRole.cadre) continue;
      if (user.nik?.toUpperCase() == normalizedNik.toUpperCase()) {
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
  Future<AppUser> registerParent({
    required String fullName,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    required String childFullName,
    required DateTime childBirthDate,
    required Gender childGender,
    String? childNik,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 380));
    final normPhone = MockDataStore.normalizePhone(whatsappNumber);

    final exists = _store.users.any(
      (u) => MockDataStore.normalizePhone(u.phone) == normPhone,
    );
    if (exists) {
      throw ValidationException(
        'Nomor WhatsApp $normPhone sudah terdaftar. Silakan langsung masuk (Login).',
      );
    }

    final ts = DateTime.now().millisecondsSinceEpoch;
    final newUser = AppUser(
      id: 'usr-parent-$ts',
      role: UserRole.parent,
      fullName: fullName.trim(),
      phone: normPhone,
      posyanduId: posyanduId,
    );

    _store.users.add(newUser);
    _store.userPasswords[newUser.id] = password;
    _store.parentWhatsappReminderPrefs[newUser.id] = true;

    final cleanNik = (childNik != null && childNik.trim().isNotEmpty)
        ? childNik.trim()
        : null;

    final child = Child(
      id: 'child-$ts',
      parentId: newUser.id,
      motherName: newUser.fullName,
      fullName: childFullName.trim(),
      birthDate: childBirthDate,
      gender: childGender,
      nik: cleanNik,
      kmsStatus: GrowthStatus.garisHijau,
    );
    _store.children.add(child);

    final nextQueueNo = _store.nextQueueNumber(MockDataStore.todaySessionId);
    final ageMonths = AgeUtils.ageInMonths(
      birthDate: childBirthDate,
      referenceDate: AppConfig.mockCadreReferenceDate,
    );
    _store.queueEntries.add(
      QueueEntry(
        id: _store.nextQueueEntryId(MockDataStore.todaySessionId, nextQueueNo),
        sessionId: MockDataStore.todaySessionId,
        childId: child.id,
        childName: child.fullName,
        childGender: child.gender,
        childAgeMonths: ageMonths,
        childNikMasked: child.maskedNik,
        motherName: newUser.fullName,
        queueNumber: nextQueueNo,
        status: QueueStatus.menunggu,
        scheduledImmunization: 'Penimbangan Perdana',
        estimatedWait: 'Baru terdaftar',
      ),
    );
    _store.notifyQueueChanged();

    await _sessionStorage.saveSession(
      user: newUser,
      rememberMe: true,
      accessToken: 'mock-parent-token-${newUser.id}',
    );
    return newUser;
  }

  @override
  Future<AppUser> registerCadre({
    required String fullName,
    required String nikOrCadreId,
    required String whatsappNumber,
    required String password,
    required String posyanduId,
    String jabatan = 'Kader Posyandu',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 380));
    final normPhone = MockDataStore.normalizePhone(whatsappNumber);
    final normId =
        AppValidators.normalizeCadreIdentifier(nikOrCadreId) ??
        nikOrCadreId.trim().toUpperCase();

    final duplicateId = _store.users.any(
      (u) =>
          (u.nik?.toUpperCase() == normId.toUpperCase()) ||
          MockDataStore.normalizePhone(u.phone) == normPhone,
    );
    if (duplicateId) {
      throw const ValidationException(
        'NIK / ID Kader atau Nomor WhatsApp tersebut sudah terdaftar.',
      );
    }

    final ts = DateTime.now().millisecondsSinceEpoch;
    final newCadre = AppUser(
      id: 'usr-cadre-$ts',
      role: UserRole.cadre,
      fullName: fullName.trim(),
      phone: normPhone,
      nik: normId,
      posyanduId: posyanduId,
    );

    _store.users.add(newCadre);
    _store.userPasswords[newCadre.id] = password;

    await _sessionStorage.saveSession(
      user: newCadre,
      rememberMe: true,
      accessToken: 'mock-cadre-token-${newCadre.id}',
    );
    return newCadre;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    await _sessionStorage.clearSession();
  }
}

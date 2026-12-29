import '../../shared/models/app_user.dart';

/// Abstraksi penyimpanan sesi ringan untuk token & preferensi "Ingat saya".
abstract interface class SessionStorage {
  Future<void> saveSession({
    required AppUser user,
    required bool rememberMe,
    String? accessToken,
  });

  Future<AppUser?> readSavedUser();
  Future<bool> readRememberMe();
  Future<String?> readLastCadrePosyanduId();
  Future<void> saveLastCadrePosyanduId(String posyanduId);
  Future<void> clearSession();
}

/// Implementasi sementara berbasis memori (`InMemorySessionStorage`).
class InMemorySessionStorage implements SessionStorage {
  // TODO(INTEGRATION): Ganti implementasi ini dengan `flutter_secure_storage`
  // untuk menyimpan access/refresh token terenkripsi di Keystore/Keychain.
  AppUser? _savedUser;
  bool _rememberMe = false;
  String? _accessToken;
  String? _lastPosyanduId;

  String? get debugAccessToken => _accessToken;

  @override
  Future<void> saveSession({
    required AppUser user,
    required bool rememberMe,
    String? accessToken,
  }) async {
    _rememberMe = rememberMe;
    _savedUser = rememberMe ? user : null;
    _accessToken = rememberMe ? accessToken : null;
    if (user.posyanduId != null) {
      _lastPosyanduId = user.posyanduId;
    }
  }

  @override
  Future<AppUser?> readSavedUser() async => _rememberMe ? _savedUser : null;

  @override
  Future<bool> readRememberMe() async => _rememberMe;

  @override
  Future<String?> readLastCadrePosyanduId() async => _lastPosyanduId;

  @override
  Future<void> saveLastCadrePosyanduId(String posyanduId) async {
    _lastPosyanduId = posyanduId;
    if (_savedUser != null) {
      _savedUser = _savedUser!.copyWith(posyanduId: posyanduId);
    }
  }

  @override
  Future<void> clearSession() async {
    _savedUser = null;
    _accessToken = null;
    _rememberMe = false;
  }
}

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/error/app_exception.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/session_storage.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/enums.dart';
import '../domain/auth_repository.dart';

/// Repository Autentikasi Supabase menggunakan RPC `rpc_resolve_login_identifier`:
/// - Orang Tua : Login dengan Nomor WhatsApp (`0812...` / `+628...`) + Kata Sandi
/// - Kader     : Login dengan NIK Petugas 16 digit (atau ID Kader) + Kata Sandi
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    required sb.SupabaseClient client,
    required SessionStorage sessionStorage,
  }) : _client = client,
       _sessionStorage = sessionStorage;

  final sb.SupabaseClient _client;
  final SessionStorage _sessionStorage;

  Future<AppUser> _readProfile(String uid) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();

    if (data == null) {
      throw const AuthException(
        'Profil akun belum tersedia di Posyandu. Hubungi Kader atau Admin Puskesmas.',
        code: 'profile_missing',
      );
    }
    return SupabaseMappers.mapProfile(data);
  }

  @override
  Future<AppUser?> restoreSession() async {
    final current = _client.auth.currentUser;
    if (current == null) return null;
    try {
      return await _readProfile(current.id);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser> _loginWithIdentifier({
    required String identifier,
    required String password,
    required String expectedDbRole,
    required UserRole expectedAppRole,
    required String invalidMessage,
    required String invalidCode,
  }) async {
    try {
      final resolvedRaw = await _client.rpc(
        'rpc_resolve_login_identifier',
        params: {
          'p_identifier': identifier.trim(),
          'p_expected_role': expectedDbRole,
        },
      );

      final resolved = resolvedRaw is Map<String, dynamic>
          ? resolvedRaw
          : <String, dynamic>{};

      if (resolved['found'] != true || resolved['auth_email'] == null) {
        throw AuthException(invalidMessage, code: invalidCode);
      }

      final authRes = await _client.auth.signInWithPassword(
        email: resolved['auth_email'] as String,
        password: password,
      );

      final authUser = authRes.user;
      if (authUser == null) {
        throw AuthException(invalidMessage, code: invalidCode);
      }

      final profile = await _readProfile(authUser.id);
      if (profile.role != expectedAppRole) {
        await _client.auth.signOut();
        throw AuthException(invalidMessage, code: invalidCode);
      }

      return profile;
    } on AppException {
      rethrow;
    } on sb.AuthException {
      throw AuthException(invalidMessage, code: invalidCode);
    } catch (e) {
      throw DataSyncException(
        'Tidak dapat terhubung ke server Supabase. Periksa koneksi internet Anda. ($e)',
        code: 'network_error',
      );
    }
  }

  @override
  Future<AppUser> loginParent({
    required String phone,
    required String password,
    required bool rememberMe,
  }) async {
    final user = await _loginWithIdentifier(
      identifier: SupabaseMappers.normalizePhone(phone),
      password: password,
      expectedDbRole: 'orang_tua',
      expectedAppRole: UserRole.parent,
      invalidMessage: AppStrings.errParentCredentialsInvalid,
      invalidCode: 'invalid_parent_credentials',
    );

    await _sessionStorage.saveSession(
      user: user,
      rememberMe: rememberMe,
      accessToken: _client.auth.currentSession?.accessToken,
    );
    return user;
  }

  @override
  Future<AppUser> loginCadre({
    required String identifier,
    required String password,
    required String posyanduId,
    required bool rememberMe,
  }) async {
    final normalized =
        AppValidators.normalizeCadreIdentifier(identifier) ?? identifier.trim();

    var user = await _loginWithIdentifier(
      identifier: normalized,
      password: password,
      expectedDbRole: 'kader',
      expectedAppRole: UserRole.cadre,
      invalidMessage: AppStrings.errCadreCredentialsInvalid,
      invalidCode: 'invalid_cadre_credentials',
    );

    // Perbarui posko aktif bila posyanduId adalah UUID valid dari Supabase
    if (SupabaseMappers.isUuid(posyanduId) && posyanduId != user.posyanduId) {
      await _client
          .from('profiles')
          .update({'active_posyandu_id': posyanduId})
          .eq('id', user.id);
      user = user.copyWith(posyanduId: posyanduId);
    }

    await _sessionStorage.saveSession(
      user: user,
      rememberMe: rememberMe,
      accessToken: _client.auth.currentSession?.accessToken,
    );
    return user;
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
    await _sessionStorage.clearSession();
  }
}

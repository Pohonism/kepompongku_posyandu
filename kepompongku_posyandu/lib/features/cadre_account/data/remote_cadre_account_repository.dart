import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/error/app_exception.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/cadre_account_repository.dart';

class RemoteCadreAccountRepository implements CadreAccountRepository {
  RemoteCadreAccountRepository({required sb.SupabaseClient client})
    : _client = client;

  final sb.SupabaseClient _client;

  @override
  Future<CadreMonthlySummary> getMonthlyPerformance(String cadreId) async {
    String? posyanduId;
    if (SupabaseMappers.isUuid(cadreId)) {
      final profile = await _client
          .from('profiles')
          .select('active_posyandu_id')
          .eq('id', cadreId)
          .maybeSingle();
      posyanduId = profile?['active_posyandu_id'] as String?;
    }

    if (posyanduId == null) {
      final first = await _client
          .from('posyandu_units')
          .select('id')
          .eq('is_active', true)
          .limit(1)
          .maybeSingle();
      posyanduId = first?['id'] as String?;
    }

    if (posyanduId == null) {
      return const CadreMonthlySummary(
        examinedCount: 0,
        sessionsDone: 0,
        syncPercent: 100,
      );
    }

    final now = DateTime.now();
    final res = await _client.rpc(
      'rpc_rekap_bulanan_posyandu',
      params: {
        'p_posyandu_id': posyanduId,
        'p_tahun': now.year,
        'p_bulan': now.month,
      },
    );

    final data = res is Map<String, dynamic> ? res : <String, dynamic>{};
    return CadreMonthlySummary(
      examinedCount: (data['balita_diperiksa'] as num?)?.toInt() ?? 0,
      sessionsDone: (data['sesi_selesai'] as num?)?.toInt() ?? 0,
      syncPercent: (data['persen_sinkron_eppgbm'] as num?)?.toInt() ?? 100,
    );
  }

  @override
  Future<AppUser> updateActivePosko({
    required String cadreId,
    required String posyanduId,
  }) async {
    final updated = await _client
        .from('profiles')
        .update({'active_posyandu_id': posyanduId})
        .eq('id', cadreId)
        .select()
        .single();
    return SupabaseMappers.mapProfile(updated);
  }

  @override
  Future<AppUser> updateProfileAndPhone({
    required String cadreId,
    required String fullName,
    required String phone,
  }) async {
    final updated = await _client
        .from('profiles')
        .update({
          'nama_lengkap': fullName.trim(),
          'no_whatsapp': SupabaseMappers.normalizePhone(phone),
        })
        .eq('id', cadreId)
        .select()
        .single();
    return SupabaseMappers.mapProfile(updated);
  }

  @override
  Future<void> changePassword({
    required String cadreId,
    required String newPassword,
  }) async {
    try {
      await _client.auth.updateUser(sb.UserAttributes(password: newPassword));
    } on sb.AuthException catch (e) {
      throw AuthException(
        'Gagal memperbarui kata sandi: ${e.message}',
        code: 'password_update_failed',
      );
    }
  }

  @override
  Future<bool> getSessionNotificationEnabled(String cadreId) async {
    if (!SupabaseMappers.isUuid(cadreId)) return true;
    final row = await _client
        .from('profiles')
        .select('notif_sesi_aktif')
        .eq('id', cadreId)
        .maybeSingle();
    return (row?['notif_sesi_aktif'] as bool?) ?? true;
  }

  @override
  Future<void> setSessionNotificationEnabled({
    required String cadreId,
    required bool enabled,
  }) async {
    if (!SupabaseMappers.isUuid(cadreId)) return;
    await _client
        .from('profiles')
        .update({'notif_sesi_aktif': enabled})
        .eq('id', cadreId);
  }
}

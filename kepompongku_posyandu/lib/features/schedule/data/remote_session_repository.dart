import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../domain/session_repository.dart';

class RemoteSessionRepository implements SessionRepository {
  RemoteSessionRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<String?> _resolvePosyanduUuid(String posyanduId) async {
    if (SupabaseMappers.isUuid(posyanduId)) return posyanduId;
    final first = await _client
        .from('posyandu_units')
        .select('id')
        .eq('is_active', true)
        .order('nama')
        .limit(1)
        .maybeSingle();
    return first?['id'] as String?;
  }

  @override
  Future<List<PosyanduSession>> getSessionsByMonth({
    required String posyanduId,
    required int year,
    required int month,
  }) async {
    final resolvedId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedId == null) return const [];

    final start = DateFormat('yyyy-MM-dd').format(DateTime(year, month, 1));
    final end = DateFormat('yyyy-MM-dd').format(DateTime(year, month + 1, 1));

    final rows = await _client
        .from('v_jadwal_posyandu')
        .select()
        .eq('posyandu_id', resolvedId)
        .gte('tanggal_pelaksanaan', start)
        .lt('tanggal_pelaksanaan', end)
        .order('tanggal_pelaksanaan', ascending: true);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SupabaseMappers.mapSessionView)
        .toList();
  }

  @override
  Future<PosyanduSession?> getActiveOrNextSession(String posyanduId) async {
    final resolvedId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedId == null) return null;

    final rows = await _client
        .from('v_jadwal_posyandu')
        .select()
        .eq('posyandu_id', resolvedId)
        .inFilter('status_sesi', ['berlangsung', 'terjadwal'])
        .order('tanggal_pelaksanaan', ascending: true);

    final list = (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SupabaseMappers.mapSessionView)
        .toList();

    if (list.isEmpty) return null;
    final active = list.where((s) => s.status == SessionStatus.active);
    return active.isNotEmpty ? active.first : list.first;
  }

  @override
  Future<PosyanduSession> createSession(PosyanduSession session) async {
    final resolvedId =
        await _resolvePosyanduUuid(session.posyanduId) ?? session.posyanduId;
    final dbStatus = switch (session.status) {
      SessionStatus.active => 'berlangsung',
      SessionStatus.finished => 'selesai',
      SessionStatus.upcoming => 'terjadwal',
    };

    final inserted = await _client
        .from('posyandu_sessions')
        .insert({
          'posyandu_id': resolvedId,
          'judul_sesi': session.title,
          'tanggal_pelaksanaan': DateFormat('yyyy-MM-dd').format(session.date),
          'waktu_mulai': session.startTime,
          'waktu_selesai': session.endTime,
          'lokasi_detail': session.location,
          'layanan_terjadwal': session.servicesJoined,
          'target_sasaran': session.targetCount,
          'status_sesi': dbStatus,
          'pengingat_otomatis_h2': session.autoReminderEnabled,
          'created_by': _client.auth.currentUser?.id,
        })
        .select('id')
        .single();

    final viewRow = await _client
        .from('v_jadwal_posyandu')
        .select()
        .eq('session_id', inserted['id'] as String)
        .single();

    return SupabaseMappers.mapSessionView(viewRow);
  }
}

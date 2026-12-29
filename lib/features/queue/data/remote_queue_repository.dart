import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/queue_repository.dart';

class RemoteQueueRepository implements QueueRepository {
  RemoteQueueRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<String?> _resolveSessionUuid(String sessionId) async {
    if (SupabaseMappers.isUuid(sessionId)) return sessionId;

    // Cari sesi yang sedang berlangsung hari ini terlebih dahulu
    final active = await _client
        .from('posyandu_sessions')
        .select('id')
        .eq('status_sesi', 'berlangsung')
        .order('tanggal_pelaksanaan', ascending: false)
        .limit(1)
        .maybeSingle();
    if (active != null) return active['id'] as String;

    final upcoming = await _client
        .from('posyandu_sessions')
        .select('id')
        .eq('status_sesi', 'terjadwal')
        .order('tanggal_pelaksanaan', ascending: true)
        .limit(1)
        .maybeSingle();
    return upcoming?['id'] as String?;
  }

  @override
  Future<List<QueueEntry>> getQueue({required String sessionId}) async {
    final resolvedId = await _resolveSessionUuid(sessionId);
    if (resolvedId == null) return const [];

    final rows = await _client
        .from('v_antrean_balita')
        .select()
        .eq('session_id', resolvedId)
        .order('nomor_antrean', ascending: true);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SupabaseMappers.mapQueueView)
        .toList();
  }

  @override
  Stream<List<QueueEntry>> watchQueue(String sessionId) async* {
    final resolvedId = await _resolveSessionUuid(sessionId);
    if (resolvedId == null) {
      yield const [];
      return;
    }

    yield* _client
        .from('session_queues')
        .stream(primaryKey: const ['id'])
        .eq('session_id', resolvedId)
        .asyncMap((_) => getQueue(sessionId: resolvedId));
  }

  @override
  Future<QueueEntry?> getQueueEntryById(String queueEntryId) async {
    if (!SupabaseMappers.isUuid(queueEntryId)) return null;
    final row = await _client
        .from('v_antrean_balita')
        .select()
        .eq('queue_id', queueEntryId)
        .maybeSingle();
    return row != null ? SupabaseMappers.mapQueueView(row) : null;
  }

  @override
  Future<QueueEntry?> getChildQueueEntry({
    required String sessionId,
    required String childId,
  }) async {
    final resolvedId = await _resolveSessionUuid(sessionId);
    if (resolvedId == null || !SupabaseMappers.isUuid(childId)) return null;

    final row = await _client
        .from('v_antrean_balita')
        .select()
        .eq('session_id', resolvedId)
        .eq('child_id', childId)
        .maybeSingle();
    return row != null ? SupabaseMappers.mapQueueView(row) : null;
  }

  @override
  Future<void> callQueue(String queueEntryId) async {
    await _client.rpc(
      'rpc_panggil_antrean',
      params: {'p_queue_id': queueEntryId},
    );
  }

  @override
  Future<void> updateQueueStatus({
    required String queueEntryId,
    required QueueStatus status,
    String? resultSummary,
    GrowthStatus? kmsStatus,
  }) async {
    await _client
        .from('session_queues')
        .update({'status_antrean': status.jsonValue})
        .eq('id', queueEntryId);
  }
}

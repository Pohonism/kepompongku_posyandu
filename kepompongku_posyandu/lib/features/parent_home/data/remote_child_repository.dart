import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/child_repository.dart';

class RemoteChildRepository implements ChildRepository {
  RemoteChildRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<Child> _enrichChildRow(Map<String, dynamic> row) async {
    final childId = row['id'] as String;
    final parentMap = row['parent'] as Map<String, dynamic>?;
    final posyanduMap = row['posyandu'] as Map<String, dynamic>?;

    final examsRaw = await _client
        .from('examinations')
        .select()
        .eq('child_id', childId)
        .eq('status_pemeriksaan', 'selesai')
        .order('tanggal_periksa', ascending: false)
        .order('created_at', ascending: false)
        .limit(2);

    return SupabaseMappers.mapChild(
      row: row,
      motherName: (parentMap?['nama_lengkap'] as String?) ?? '',
      posyanduName: (posyanduMap?['nama'] as String?) ?? 'Posyandu Melati',
      latestExams: (examsRaw as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  static const String _childSelect =
      '*, parent:profiles!children_parent_id_fkey(nama_lengkap), '
      'posyandu:posyandu_units!children_posyandu_id_fkey(nama)';

  @override
  Future<List<Child>> getChildrenByParent(String parentId) async {
    final rows = await _client
        .from('children')
        .select(_childSelect)
        .eq('parent_id', parentId)
        .eq('is_active', true)
        .eq('status_anak', 'balita')
        .order('tanggal_lahir', ascending: true);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    final result = <Child>[];
    for (final r in list) {
      result.add(await _enrichChildRow(r));
    }
    return result;
  }

  @override
  Future<Child> getChildById(String childId) async {
    final row = await _client
        .from('children')
        .select(_childSelect)
        .eq('id', childId)
        .maybeSingle();

    if (row == null) {
      throw const NotFoundException('Data balita tidak ditemukan.');
    }
    return _enrichChildRow(row);
  }

  @override
  Future<bool> getWhatsappReminderEnabled(String parentId) async {
    if (!SupabaseMappers.isUuid(parentId)) return true;
    final row = await _client
        .from('profiles')
        .select('wa_pengingat_aktif')
        .eq('id', parentId)
        .maybeSingle();
    return (row?['wa_pengingat_aktif'] as bool?) ?? true;
  }

  @override
  Future<void> setWhatsappReminderEnabled({
    required String parentId,
    required bool enabled,
  }) async {
    if (!SupabaseMappers.isUuid(parentId)) return;
    await _client
        .from('profiles')
        .update({'wa_pengingat_aktif': enabled})
        .eq('id', parentId);
  }

  @override
  Future<QueueEntry> reRegisterNextVisit({
    required String childId,
    required String sessionId,
  }) async {
    await _client.rpc(
      'rpc_daftar_kunjungan_orang_tua',
      params: {
        'p_session_id': sessionId,
        'p_child_id': childId,
        'p_ingatkan_wa': true,
      },
    );

    final viewRow = await _client
        .from('v_antrean_balita')
        .select()
        .eq('session_id', sessionId)
        .eq('child_id', childId)
        .single();

    return SupabaseMappers.mapQueueView(viewRow);
  }
}

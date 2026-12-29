import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/history_repository.dart';

class RemoteHistoryRepository implements HistoryRepository {
  RemoteHistoryRepository({required SupabaseClient client}) : _client = client;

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
  Future<HistorySummary> getMonthlySummary(String posyanduId) async {
    final now = DateTime.now();
    final monthLabel = 'Bulan ${DateFormat('MMMM yyyy', 'id_ID').format(now)}';
    final resolvedId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedId == null) {
      return HistorySummary(
        totalExamined: 0,
        normalCount: 0,
        monitoringCount: 0,
        vaccineCount: 0,
        month: monthLabel,
      );
    }

    final res = await _client.rpc(
      'rpc_rekap_bulanan_posyandu',
      params: {
        'p_posyandu_id': resolvedId,
        'p_tahun': now.year,
        'p_bulan': now.month,
      },
    );

    final data = res is Map<String, dynamic> ? res : <String, dynamic>{};
    return HistorySummary(
      totalExamined: (data['balita_diperiksa'] as num?)?.toInt() ?? 0,
      normalCount: (data['gizi_normal'] as num?)?.toInt() ?? 0,
      monitoringCount: (data['perlu_pantauan'] as num?)?.toInt() ?? 0,
      vaccineCount: (data['vaksin_diberikan'] as num?)?.toInt() ?? 0,
      month: monthLabel,
    );
  }

  @override
  Future<List<Examination>> getExaminations({
    required String posyanduId,
    HistoryFilterOption filter = HistoryFilterOption.all,
    String query = '',
  }) async {
    final resolvedId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedId == null) return const [];

    final rows = await _client
        .from('v_riwayat_pemeriksaan')
        .select()
        .eq('posyandu_id', resolvedId)
        .eq('status_pemeriksaan', 'selesai')
        .order('tanggal_periksa', ascending: false);

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final prevMonth = DateTime(now.year, now.month - 1, 1);
    final q = query.trim().toLowerCase();

    final result = <Examination>[];
    for (final raw in (rows as List<dynamic>).cast<Map<String, dynamic>>()) {
      final exam = SupabaseMappers.mapExaminationView(raw);

      if (filter == HistoryFilterOption.todayMay16) {
        final examDay = DateFormat('yyyy-MM-dd').format(exam.sessionDate);
        if (examDay != todayStr) continue;
      } else if (filter == HistoryFilterOption.april2024) {
        if (exam.sessionDate.year != prevMonth.year ||
            exam.sessionDate.month != prevMonth.month) {
          continue;
        }
      } else if (filter == HistoryFilterOption.monitoringOnly) {
        if (exam.kmsStatus == GrowthStatus.garisHijau) continue;
      }

      if (q.isNotEmpty) {
        final nikRaw = ((raw['nik_balita'] as String?) ?? '').toLowerCase();
        final qrCode = ((raw['kode_kms_qr'] as String?) ?? '').toLowerCase();
        final match =
            exam.childName.toLowerCase().contains(q) ||
            exam.motherName.toLowerCase().contains(q) ||
            nikRaw.contains(q) ||
            qrCode.contains(q);
        if (!match) continue;
      }

      result.add(exam);
    }

    return result;
  }

  @override
  Future<List<Examination>> getExaminationsByChild(String childId) async {
    if (!SupabaseMappers.isUuid(childId)) return const [];

    final rows = await _client
        .from('v_riwayat_pemeriksaan')
        .select()
        .eq('child_id', childId)
        .eq('status_pemeriksaan', 'selesai')
        .order('tanggal_periksa', ascending: false);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SupabaseMappers.mapExaminationView)
        .toList();
  }
}

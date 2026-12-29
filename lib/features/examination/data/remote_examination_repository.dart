import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../domain/examination_repository.dart';

class RemoteExaminationRepository implements ExaminationRepository {
  RemoteExaminationRepository({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  @override
  Future<Examination?> getDraftOrExistingByQueueId(String queueEntryId) async {
    if (!SupabaseMappers.isUuid(queueEntryId)) return null;
    final row = await _client
        .from('v_riwayat_pemeriksaan')
        .select()
        .eq('queue_id', queueEntryId)
        .maybeSingle();

    return row != null ? SupabaseMappers.mapExaminationView(row) : null;
  }

  Future<String?> _resolveVaccineTypeId(String? vaccineLabel) async {
    final clean = vaccineLabel?.trim();
    if (clean == null ||
        clean.isEmpty ||
        clean.toLowerCase().contains('tidak ada imunisasi')) {
      return null;
    }

    // Cocokkan nama persis atau awalan nama vaksin (mis. "Campak Rubella Lanjutan (Usia 24 Bln)")
    final baseName = clean.split('(').first.trim();
    final rows = await _client
        .from('vaccine_types')
        .select('id, nama')
        .eq('is_active', true);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    for (final v in list) {
      final nama = (v['nama'] as String).toLowerCase();
      if (nama == clean.toLowerCase() ||
          clean.toLowerCase().startsWith(nama) ||
          (baseName.isNotEmpty && nama.contains(baseName.toLowerCase()))) {
        return v['id'] as String;
      }
    }
    return null;
  }

  @override
  Future<Examination> saveExamination(Examination exam) async {
    final childRow = await _client
        .from('children')
        .select('posyandu_id')
        .eq('id', exam.childId)
        .single();

    final posyanduId = childRow['posyandu_id'] as String;
    final vaccineTypeId = await _resolveVaccineTypeId(exam.immunizationGiven);
    final hasVitA = exam.supplements.contains(Supplement.vitaminA);
    final hasDeworm = exam.supplements.contains(Supplement.obatCacing);

    final payload = <String, dynamic>{
      'child_id': exam.childId,
      'posyandu_id': posyanduId,
      'session_id': SupabaseMappers.isUuid(exam.sessionId)
          ? exam.sessionId
          : null,
      'queue_id': SupabaseMappers.isUuid(exam.queueEntryId)
          ? exam.queueEntryId
          : null,
      'tanggal_periksa': DateFormat('yyyy-MM-dd').format(exam.sessionDate),
      'usia_bulan': exam.childAgeMonths,
      'berat_badan_kg': exam.weightKg > 0 ? exam.weightKg : null,
      'tinggi_badan_cm': exam.heightCm > 0 ? exam.heightCm : null,
      'lingkar_kepala_cm': exam.headCircumferenceCm > 0
          ? exam.headCircumferenceCm
          : null,
      'lila_cm': exam.upperArmCircumferenceCm > 0
          ? exam.upperArmCircumferenceCm
          : null,
      'vaccine_type_id': vaccineTypeId,
      'vitamin_a_diberikan': hasVitA,
      'obat_cacing_diberikan': hasDeworm,
      'catatan_kader': exam.cadreNotes,
      'perlu_rujukan':
          exam.recommendationNote != null &&
          exam.recommendationNote!.trim().isNotEmpty,
      'rekomendasi_rujukan': exam.recommendationNote,
      'status_pemeriksaan': exam.isDraft ? 'draft' : 'selesai',
      'examined_by': _client.auth.currentUser?.id,
      'eppgbm_synced': !exam.isDraft,
      'eppgbm_synced_at': !exam.isDraft
          ? DateTime.now().toUtc().toIso8601String()
          : null,
    };

    final saved = await _client
        .from('examinations')
        .upsert(payload, onConflict: 'queue_id')
        .select('id')
        .single();

    final viewRow = await _client
        .from('v_riwayat_pemeriksaan')
        .select()
        .eq('examination_id', saved['id'] as String)
        .single();

    return SupabaseMappers.mapExaminationView(viewRow);
  }
}

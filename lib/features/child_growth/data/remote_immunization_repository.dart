import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/immunization_record.dart';
import '../domain/immunization_repository.dart';

class RemoteImmunizationRepository implements ImmunizationRepository {
  RemoteImmunizationRepository({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  @override
  Future<List<ImmunizationRecord>> getImmunizationsByChild(
    String childId,
  ) async {
    if (!SupabaseMappers.isUuid(childId)) return const [];

    final rows = await _client
        .from('child_immunizations')
        .select('*, vaccine_types!inner(*)')
        .eq('child_id', childId)
        .eq('vaccine_types.is_wajib_checklist', true);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    list.sort((a, b) {
      final ua =
          ((a['vaccine_types'] as Map<String, dynamic>?)?['urutan'] as num?)
              ?.toInt() ??
          0;
      final ub =
          ((b['vaccine_types'] as Map<String, dynamic>?)?['urutan'] as num?)
              ?.toInt() ??
          0;
      return ua.compareTo(ub);
    });

    return list
        .map((r) => SupabaseMappers.mapImmunizationRow(r, childId: childId))
        .toList();
  }

  @override
  Future<ImmunizationRecord?> getNextUpcomingImmunization(
    String childId,
  ) async {
    final all = await getImmunizationsByChild(childId);
    for (final item in all) {
      if (item.status != ImmunizationStatus.selesai) return item;
    }
    return null;
  }

  @override
  Future<List<String>> getSessionVaccineOptions() async {
    final rows = await _client
        .from('vaccine_types')
        .select('nama')
        .eq('is_active', true)
        .order('urutan', ascending: true);

    return [
      for (final r in (rows as List<dynamic>).cast<Map<String, dynamic>>())
        r['nama'] as String,
      'Tidak Ada Imunisasi Hari Ini',
    ];
  }
}

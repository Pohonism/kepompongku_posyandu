import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/growth_models.dart';
import '../domain/growth_repository.dart';

class RemoteGrowthRepository implements GrowthRepository {
  RemoteGrowthRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<List<GrowthPoint>> _getChildMetricPoints({
    required String childId,
    required String examCol,
    required String birthCol,
  }) async {
    if (!SupabaseMappers.isUuid(childId)) return const [];

    final childRow = await _client
        .from('children')
        .select(birthCol)
        .eq('id', childId)
        .maybeSingle();

    final examRows = await _client
        .from('examinations')
        .select('usia_bulan, $examCol')
        .eq('child_id', childId)
        .eq('status_pemeriksaan', 'selesai')
        .lte('usia_bulan', 24)
        .not(examCol, 'is', null)
        .order('usia_bulan', ascending: true)
        .order('tanggal_periksa', ascending: true);

    final byAge = <int, double>{};
    final birthVal = (childRow?[birthCol] as num?)?.toDouble();
    if (birthVal != null && birthVal > 0) {
      byAge[0] = birthVal;
    }

    for (final r in (examRows as List<dynamic>).cast<Map<String, dynamic>>()) {
      final age = (r['usia_bulan'] as num).toInt();
      final val = (r[examCol] as num?)?.toDouble();
      if (val != null && val > 0) {
        byAge[age] = val;
      }
    }

    final ages = byAge.keys.toList()..sort();
    return [for (final a in ages) GrowthPoint(ageMonths: a, value: byAge[a]!)];
  }

  @override
  Future<List<GrowthPoint>> getWeightHistory(String childId) {
    return _getChildMetricPoints(
      childId: childId,
      examCol: 'berat_badan_kg',
      birthCol: 'berat_lahir_kg',
    );
  }

  @override
  Future<List<GrowthPoint>> getHeightHistory(String childId) {
    return _getChildMetricPoints(
      childId: childId,
      examCol: 'tinggi_badan_cm',
      birthCol: 'panjang_lahir_cm',
    );
  }

  Future<List<WhoBandPoint>> _getWhoBand({
    required Gender gender,
    required String metrik,
  }) async {
    final rows = await _client
        .from('who_growth_standards')
        .select('usia_bulan, sd_neg2, sd_pos2')
        .eq('metrik', metrik)
        .eq('jenis_kelamin', SupabaseMappers.toDbGender(gender))
        .lte('usia_bulan', 24)
        .order('usia_bulan', ascending: true);

    return (rows as List<dynamic>).cast<Map<String, dynamic>>().map((r) {
      return WhoBandPoint(
        ageMonths: (r['usia_bulan'] as num).toInt(),
        min: (r['sd_neg2'] as num).toDouble(),
        max: (r['sd_pos2'] as num).toDouble(),
      );
    }).toList();
  }

  @override
  Future<List<WhoBandPoint>> getWhoWeightBand(Gender gender) {
    return _getWhoBand(gender: gender, metrik: 'bb_u');
  }

  @override
  Future<List<WhoBandPoint>> getWhoHeightBand(Gender gender) {
    return _getWhoBand(gender: gender, metrik: 'tb_u');
  }
}

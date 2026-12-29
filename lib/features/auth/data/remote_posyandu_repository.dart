import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/posyandu.dart';
import '../domain/posyandu_repository.dart';

class RemotePosyanduRepository implements PosyanduRepository {
  const RemotePosyanduRepository({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  static const String _selectQuery =
      '*, pembina:profiles!posyandu_units_kader_pembina_id_fkey(nama_lengkap)';

  @override
  Future<List<Posyandu>> getPosyanduList() async {
    final rows = await _client
        .from('posyandu_units')
        .select(_selectQuery)
        .eq('is_active', true)
        .order('nama');

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(SupabaseMappers.mapPosyandu)
        .toList();
  }

  @override
  Future<Posyandu> getPosyanduById(String id) async {
    if (SupabaseMappers.isUuid(id)) {
      final row = await _client
          .from('posyandu_units')
          .select(_selectQuery)
          .eq('id', id)
          .maybeSingle();
      if (row != null) {
        return SupabaseMappers.mapPosyandu(row);
      }
    }

    // Fallback aman ke posko aktif pertama bila ID masih berupa placeholder awal
    final list = await getPosyanduList();
    if (list.isEmpty) {
      throw const NotFoundException('Belum ada unit Posyandu aktif di database.');
    }
    return list.first;
  }
}

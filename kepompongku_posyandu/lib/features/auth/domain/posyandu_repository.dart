import '../../../../shared/models/posyandu.dart';

/// Kontrak repository daftar unit pangkalan Posyandu.
abstract interface class PosyanduRepository {
  Future<List<Posyandu>> getPosyanduList();
  Future<Posyandu> getPosyanduById(String id);
}

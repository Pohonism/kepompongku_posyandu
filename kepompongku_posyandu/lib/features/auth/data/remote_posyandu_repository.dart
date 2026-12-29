import '../../../../shared/models/posyandu.dart';
import '../domain/posyandu_repository.dart';

/// Kerangka implementasi database untuk `PosyanduRepository`.
class RemotePosyanduRepository implements PosyanduRepository {
  const RemotePosyanduRepository();

  @override
  Future<List<Posyandu>> getPosyanduList() {
    // TODO(DB): Ambil daftar pangkalan Posyandu aktif dari tabel/koleksi `posyandu`.
    throw UnimplementedError(
      'RemotePosyanduRepository.getPosyanduList belum diimplementasikan',
    );
  }

  @override
  Future<Posyandu> getPosyanduById(String id) {
    // TODO(DB): Ambil detail pangkalan Posyandu berdasarkan `id`.
    throw UnimplementedError(
      'RemotePosyanduRepository.getPosyanduById belum diimplementasikan',
    );
  }
}

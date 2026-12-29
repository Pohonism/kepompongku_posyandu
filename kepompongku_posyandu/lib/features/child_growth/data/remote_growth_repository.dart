import '../../../../shared/models/enums.dart';
import '../../../../shared/models/growth_models.dart';
import '../domain/growth_repository.dart';

class RemoteGrowthRepository implements GrowthRepository {
  const RemoteGrowthRepository();

  @override
  Future<List<GrowthPoint>> getWeightHistory(String childId) {
    // TODO(DB): Ambil deret waktu `weight_kg` per usia bulan dari tabel `examinations`.
    throw UnimplementedError(
      'RemoteGrowthRepository.getWeightHistory belum diimplementasikan',
    );
  }

  @override
  Future<List<GrowthPoint>> getHeightHistory(String childId) {
    // TODO(DB): Ambil deret waktu `height_cm` per usia bulan dari tabel `examinations`.
    throw UnimplementedError(
      'RemoteGrowthRepository.getHeightHistory belum diimplementasikan',
    );
  }

  @override
  Future<List<WhoBandPoint>> getWhoWeightBand(Gender gender) {
    // TODO(DB): Ambil tabel referensi koridor WHO `BB/U` berdasarkan `gender`.
    throw UnimplementedError(
      'RemoteGrowthRepository.getWhoWeightBand belum diimplementasikan',
    );
  }

  @override
  Future<List<WhoBandPoint>> getWhoHeightBand(Gender gender) {
    // TODO(DB): Ambil tabel referensi koridor WHO `PB/U` & `TB/U` berdasarkan `gender`.
    throw UnimplementedError(
      'RemoteGrowthRepository.getWhoHeightBand belum diimplementasikan',
    );
  }
}

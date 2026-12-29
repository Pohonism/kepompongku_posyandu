import '../../../../shared/models/enums.dart';
import '../../../../shared/models/growth_models.dart';

/// Kontrak repository data kurva pertumbuhan anak & pita referensi WHO.
abstract interface class GrowthRepository {
  Future<List<GrowthPoint>> getWeightHistory(String childId);
  Future<List<GrowthPoint>> getHeightHistory(String childId);
  Future<List<WhoBandPoint>> getWhoWeightBand(Gender gender);
  Future<List<WhoBandPoint>> getWhoHeightBand(Gender gender);
}

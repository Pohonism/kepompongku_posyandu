import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/growth_models.dart';
import '../domain/growth_repository.dart';

class MockGrowthRepository implements GrowthRepository {
  MockGrowthRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<GrowthPoint>> getWeightHistory(String childId) async {
    await Future<void>.delayed(const Duration(milliseconds: 340));
    return List<GrowthPoint>.unmodifiable(
      _store.weightHistoryByChild[childId] ?? const [],
    );
  }

  @override
  Future<List<GrowthPoint>> getHeightHistory(String childId) async {
    await Future<void>.delayed(const Duration(milliseconds: 340));
    return List<GrowthPoint>.unmodifiable(
      _store.heightHistoryByChild[childId] ?? const [],
    );
  }

  @override
  Future<List<WhoBandPoint>> getWhoWeightBand(Gender gender) async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    return List<WhoBandPoint>.unmodifiable(
      _store.whoWeightBands[gender] ?? const [],
    );
  }

  @override
  Future<List<WhoBandPoint>> getWhoHeightBand(Gender gender) async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    return List<WhoBandPoint>.unmodifiable(
      _store.whoHeightBands[gender] ?? const [],
    );
  }
}

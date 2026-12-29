import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/immunization_record.dart';
import '../domain/immunization_repository.dart';

class MockImmunizationRepository implements ImmunizationRepository {
  MockImmunizationRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<ImmunizationRecord>> getImmunizationsByChild(
    String childId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return List<ImmunizationRecord>.unmodifiable(
      _store.immunizationsByChild[childId] ?? const [],
    );
  }

  @override
  Future<ImmunizationRecord?> getNextUpcomingImmunization(
    String childId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final records = _store.immunizationsByChild[childId] ?? const [];
    for (final item in records) {
      if (item.status != ImmunizationStatus.selesai) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<List<String>> getSessionVaccineOptions() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return MockDataStore.sessionVaccineOptions;
  }
}

import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/history_repository.dart';

class MockHistoryRepository implements HistoryRepository {
  MockHistoryRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<HistorySummary> getMonthlySummary(String posyanduId) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    return _store.mayHistorySummary;
  }

  @override
  Future<List<Examination>> getExaminations({
    required String posyanduId,
    HistoryFilterOption filter = HistoryFilterOption.all,
    String query = '',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalizedQuery = query.trim().toLowerCase();

    final list = _store.examinations.where((exam) {
      if (exam.isDraft) return false;

      final matchesFilter = switch (filter) {
        HistoryFilterOption.all => true,
        HistoryFilterOption.todayMay16 =>
          exam.sessionDate.year == 2024 &&
              exam.sessionDate.month == 5 &&
              exam.sessionDate.day == 16,
        HistoryFilterOption.april2024 =>
          exam.sessionDate.year == 2024 && exam.sessionDate.month == 4,
        HistoryFilterOption.monitoringOnly =>
          exam.kmsStatus != GrowthStatus.garisHijau,
      };
      if (!matchesFilter) return false;

      if (normalizedQuery.isEmpty) return true;
      return exam.childName.toLowerCase().contains(normalizedQuery) ||
          exam.motherName.toLowerCase().contains(normalizedQuery) ||
          (exam.childNikMasked?.toLowerCase().contains(normalizedQuery) ??
              false);
    }).toList()..sort((a, b) => b.sessionDate.compareTo(a.sessionDate));

    return list;
  }

  @override
  Future<List<Examination>> getExaminationsByChild(String childId) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final list =
        _store.examinations
            .where((exam) => !exam.isDraft && exam.childId == childId)
            .toList()
          ..sort((a, b) => b.sessionDate.compareTo(a.sessionDate));
    return list;
  }
}

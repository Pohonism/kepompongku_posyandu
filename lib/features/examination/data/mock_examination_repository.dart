import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/examination.dart';
import '../../../../shared/models/growth_models.dart';
import '../domain/examination_repository.dart';

class MockExaminationRepository implements ExaminationRepository {
  MockExaminationRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<Examination?> getDraftOrExistingByQueueId(String queueEntryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final draft = _store.draftExaminationsByQueueId[queueEntryId];
    if (draft != null) return draft;

    for (final exam in _store.examinations) {
      if (exam.queueEntryId == queueEntryId) return exam;
    }
    return null;
  }

  @override
  Future<Examination> saveExamination(Examination examination) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    if (examination.isDraft) {
      _store.draftExaminationsByQueueId[examination.queueEntryId] = examination;
      return examination;
    }

    _store.draftExaminationsByQueueId.remove(examination.queueEntryId);

    final existingIndex = _store.examinations.indexWhere(
      (e) => e.queueEntryId == examination.queueEntryId,
    );
    if (existingIndex != -1) {
      _store.examinations[existingIndex] = examination;
    } else {
      _store.examinations.insert(0, examination);
      _store.mayHistorySummary = _store.mayHistorySummary.copyWith(
        totalExamined: _store.mayHistorySummary.totalExamined + 1,
        normalCount: examination.kmsStatus == GrowthStatus.garisHijau
            ? _store.mayHistorySummary.normalCount + 1
            : _store.mayHistorySummary.normalCount,
        monitoringCount: examination.kmsStatus != GrowthStatus.garisHijau
            ? _store.mayHistorySummary.monitoringCount + 1
            : _store.mayHistorySummary.monitoringCount,
        vaccineCount:
            (examination.immunizationGiven != null &&
                examination.immunizationGiven!.isNotEmpty)
            ? _store.mayHistorySummary.vaccineCount + 1
            : _store.mayHistorySummary.vaccineCount,
      );
    }

    // Catat imunisasi yang diberikan ke timeline imunisasi anak
    _store.recordImmunizationGiven(
      childId: examination.childId,
      immunizationGiven: examination.immunizationGiven,
      date: examination.sessionDate,
    );

    // Perbarui status antrean menjadi `selesai`
    final qIdx = _store.queueEntries.indexWhere(
      (q) => q.id == examination.queueEntryId,
    );
    if (qIdx != -1) {
      final summary =
          'BB ${examination.weightKg.toStringAsFixed(1)} kg • '
          'TB ${examination.heightCm.toStringAsFixed(1)} cm';
      _store.queueEntries[qIdx] = _store.queueEntries[qIdx].copyWith(
        status: QueueStatus.selesai,
        resultSummary: summary,
        kmsStatus: examination.kmsStatus,
      );
      _store.notifyQueueChanged();
    }

    // Perbarui snapshot anak & kurva bila anak terdaftar di daftar profil
    final cIdx = _store.children.indexWhere((c) => c.id == examination.childId);
    if (cIdx != -1) {
      final current = _store.children[cIdx];
      _store.children[cIdx] = current.copyWith(
        prevWeightKg: current.lastWeightKg,
        lastWeightKg: examination.weightKg,
        prevHeightCm: current.lastHeightCm,
        lastHeightCm: examination.heightCm,
        prevHeadCircumferenceCm: current.lastHeadCircumferenceCm,
        lastHeadCircumferenceCm: examination.headCircumferenceCm,
        lastUpperArmCircumferenceCm: examination.upperArmCircumferenceCm,
        lastExaminedAt: examination.sessionDate,
        kmsStatus: examination.kmsStatus,
      );

      final wList = List<GrowthPoint>.from(
        _store.weightHistoryByChild[examination.childId] ?? const [],
      );
      wList.removeWhere((p) => p.ageMonths == examination.childAgeMonths);
      wList.add(
        GrowthPoint(
          ageMonths: examination.childAgeMonths,
          value: examination.weightKg,
        ),
      );
      wList.sort((a, b) => a.ageMonths.compareTo(b.ageMonths));
      _store.weightHistoryByChild[examination.childId] = wList;

      final hList = List<GrowthPoint>.from(
        _store.heightHistoryByChild[examination.childId] ?? const [],
      );
      hList.removeWhere((p) => p.ageMonths == examination.childAgeMonths);
      hList.add(
        GrowthPoint(
          ageMonths: examination.childAgeMonths,
          value: examination.heightCm,
        ),
      );
      hList.sort((a, b) => a.ageMonths.compareTo(b.ageMonths));
      _store.heightHistoryByChild[examination.childId] = hList;
    }

    return examination;
  }
}

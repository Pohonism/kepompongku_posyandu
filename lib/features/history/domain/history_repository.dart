import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';

enum HistoryFilterOption { all, todayMay16, april2024, monitoringOnly }

/// Kontrak repository rekapitulasi & riwayat pemeriksaan balita (F3: Riwayat Transaksi).
abstract interface class HistoryRepository {
  Future<HistorySummary> getMonthlySummary(String posyanduId);

  Future<List<Examination>> getExaminations({
    required String posyanduId,
    HistoryFilterOption filter = HistoryFilterOption.all,
    String query = '',
  });

  Future<List<Examination>> getExaminationsByChild(String childId);
}

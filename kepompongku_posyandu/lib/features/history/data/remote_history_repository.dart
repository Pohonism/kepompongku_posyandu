import '../../../../shared/models/examination.dart';
import '../../../../shared/models/summary_models.dart';
import '../domain/history_repository.dart';

class RemoteHistoryRepository implements HistoryRepository {
  const RemoteHistoryRepository();

  @override
  Future<HistorySummary> getMonthlySummary(String posyanduId) {
    // TODO(DB): Agregasi metrik bulanan `examinations` untuk `posyandu_id`.
    throw UnimplementedError(
      'RemoteHistoryRepository.getMonthlySummary belum diimplementasikan',
    );
  }

  @override
  Future<List<Examination>> getExaminations({
    required String posyanduId,
    HistoryFilterOption filter = HistoryFilterOption.all,
    String query = '',
  }) {
    // TODO(DB): Query riwayat `examinations` dengan filter periode/status dan pencarian nama/NIK.
    throw UnimplementedError(
      'RemoteHistoryRepository.getExaminations belum diimplementasikan',
    );
  }
}

import '../../../../shared/models/examination.dart';
import '../domain/examination_repository.dart';

class RemoteExaminationRepository implements ExaminationRepository {
  const RemoteExaminationRepository();

  @override
  Future<Examination?> getDraftOrExistingByQueueId(String queueEntryId) {
    // TODO(DB): Ambil catatan pemeriksaan berdasarkan `queue_entry_id` dari tabel `examinations`.
    throw UnimplementedError(
      'RemoteExaminationRepository.getDraftOrExistingByQueueId belum diimplementasikan',
    );
  }

  @override
  Future<Examination> saveExamination(Examination examination) {
    // TODO(DB): Upsert `examinations` dalam transaksi bersama update `queue_entries.status = 'selesai'`
    // serta antrekan payload sinkronisasi e-PPGBM.
    throw UnimplementedError(
      'RemoteExaminationRepository.saveExamination belum diimplementasikan',
    );
  }
}

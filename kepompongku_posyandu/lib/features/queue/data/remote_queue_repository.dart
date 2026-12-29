import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/queue_repository.dart';

class RemoteQueueRepository implements QueueRepository {
  const RemoteQueueRepository();

  @override
  Future<List<QueueEntry>> getQueue({required String sessionId}) {
    // TODO(DB): Query `queue_entries` join ringkasan `children` untuk `session_id`.
    throw UnimplementedError(
      'RemoteQueueRepository.getQueue belum diimplementasikan',
    );
  }

  @override
  Stream<List<QueueEntry>> watchQueue(String sessionId) {
    // TODO(DB): Pasang realtime listener / stream WebSocket untuk `queue_entries`.
    throw UnimplementedError(
      'RemoteQueueRepository.watchQueue belum diimplementasikan',
    );
  }

  @override
  Future<QueueEntry?> getQueueEntryById(String queueEntryId) {
    // TODO(DB): Ambil satu baris `queue_entries` berdasarkan `id`.
    throw UnimplementedError(
      'RemoteQueueRepository.getQueueEntryById belum diimplementasikan',
    );
  }

  @override
  Future<QueueEntry?> getChildQueueEntry({
    required String sessionId,
    required String childId,
  }) {
    // TODO(DB): Ambil status antrean seorang anak untuk `session_id`.
    throw UnimplementedError(
      'RemoteQueueRepository.getChildQueueEntry belum diimplementasikan',
    );
  }

  @override
  Future<void> callQueue(String queueEntryId) {
    // TODO(DB): Update `status = 'diperiksa'` + trigger push notification ke Orang Tua.
    throw UnimplementedError(
      'RemoteQueueRepository.callQueue belum diimplementasikan',
    );
  }

  @override
  Future<void> updateQueueStatus({
    required String queueEntryId,
    required QueueStatus status,
    String? resultSummary,
    GrowthStatus? kmsStatus,
  }) {
    // TODO(DB): Update `status`, `result_summary`, dan `kms_status` pada `queue_entries`.
    throw UnimplementedError(
      'RemoteQueueRepository.updateQueueStatus belum diimplementasikan',
    );
  }
}

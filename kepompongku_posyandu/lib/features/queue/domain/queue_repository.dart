import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';

/// Kontrak repository antrean balita per sesi Posyandu.
abstract interface class QueueRepository {
  Future<List<QueueEntry>> getQueue({required String sessionId});
  Stream<List<QueueEntry>> watchQueue(String sessionId);
  Future<QueueEntry?> getQueueEntryById(String queueEntryId);
  Future<QueueEntry?> getChildQueueEntry({
    required String sessionId,
    required String childId,
  });
  Future<void> callQueue(String queueEntryId);
  Future<void> updateQueueStatus({
    required String queueEntryId,
    required QueueStatus status,
    String? resultSummary,
    GrowthStatus? kmsStatus,
  });
}

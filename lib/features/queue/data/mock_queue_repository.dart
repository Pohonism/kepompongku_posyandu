import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/queue_repository.dart';

class MockQueueRepository implements QueueRepository {
  MockQueueRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<QueueEntry>> getQueue({required String sessionId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 380));
    return _store.queueEntries.where((e) => e.sessionId == sessionId).toList();
  }

  @override
  Stream<List<QueueEntry>> watchQueue(String sessionId) {
    return _store.watchQueueForSession(sessionId);
  }

  @override
  Future<QueueEntry?> getQueueEntryById(String queueEntryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    for (final entry in _store.queueEntries) {
      if (entry.id == queueEntryId) return entry;
    }
    return null;
  }

  @override
  Future<QueueEntry?> getChildQueueEntry({
    required String sessionId,
    required String childId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    for (final entry in _store.queueEntries) {
      if (entry.sessionId == sessionId && entry.childId == childId) {
        return entry;
      }
    }
    return null;
  }

  @override
  Future<void> callQueue(String queueEntryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    final index = _store.queueEntries.indexWhere((e) => e.id == queueEntryId);
    if (index != -1) {
      _store.queueEntries[index] = _store.queueEntries[index].copyWith(
        status: QueueStatus.diperiksa,
      );
      _store.notifyQueueChanged();
    }
  }

  @override
  Future<void> updateQueueStatus({
    required String queueEntryId,
    required QueueStatus status,
    String? resultSummary,
    GrowthStatus? kmsStatus,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    final index = _store.queueEntries.indexWhere((e) => e.id == queueEntryId);
    if (index != -1) {
      _store.queueEntries[index] = _store.queueEntries[index].copyWith(
        status: status,
        resultSummary: resultSummary,
        kmsStatus: kmsStatus,
      );
      _store.notifyQueueChanged();
    }
  }
}

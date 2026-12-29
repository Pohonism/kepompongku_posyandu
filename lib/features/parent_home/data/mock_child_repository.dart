import '../../../../core/error/app_exception.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/child_repository.dart';

class MockChildRepository implements ChildRepository {
  MockChildRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<Child>> getChildrenByParent(String parentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 360));
    return _store.children.where((c) => c.parentId == parentId).toList();
  }

  @override
  Future<Child> getChildById(String childId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final child in _store.children) {
      if (child.id == childId) return child;
    }
    throw const NotFoundException('Data profil anak tidak ditemukan.');
  }

  @override
  Future<bool> getWhatsappReminderEnabled(String parentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    return _store.parentWhatsappReminderPrefs[parentId] ?? true;
  }

  @override
  Future<void> setWhatsappReminderEnabled({
    required String parentId,
    required bool enabled,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _store.parentWhatsappReminderPrefs[parentId] = enabled;
  }

  @override
  Future<QueueEntry> reRegisterNextVisit({
    required String childId,
    required String sessionId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
    for (final entry in _store.queueEntries) {
      if (entry.sessionId == sessionId && entry.childId == childId) {
        return entry;
      }
    }
    final child = await getChildById(childId);
    final nextNumber = _store.nextQueueNumber(sessionId);
    final created = QueueEntry(
      id: _store.nextQueueEntryId(sessionId, nextNumber),
      sessionId: sessionId,
      childId: child.id,
      childName: child.fullName,
      childGender: child.gender,
      childAgeMonths: 6,
      motherName: child.motherName,
      queueNumber: nextNumber,
      status: QueueStatus.menunggu,
      lastWeightKg: child.lastWeightKg,
      lastLengthCm: child.lastHeightCm,
      estimatedWait: 'Estimasi jam 09:45 WIB',
    );
    _store.queueEntries.add(created);
    _store.notifyQueueChanged();
    return created;
  }
}

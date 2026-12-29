import '../../../../shared/models/child.dart';
import '../../../../shared/models/queue_entry.dart';

/// Kontrak repository data anak & preferensi kunjungan Orang Tua.
abstract interface class ChildRepository {
  Future<List<Child>> getChildrenByParent(String parentId);
  Future<Child> getChildById(String childId);
  Future<bool> getWhatsappReminderEnabled(String parentId);
  Future<void> setWhatsappReminderEnabled({
    required String parentId,
    required bool enabled,
  });
  Future<QueueEntry> reRegisterNextVisit({
    required String childId,
    required String sessionId,
  });
}

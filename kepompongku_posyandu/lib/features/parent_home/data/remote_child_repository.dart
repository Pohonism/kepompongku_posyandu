import '../../../../shared/models/child.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/child_repository.dart';

class RemoteChildRepository implements ChildRepository {
  const RemoteChildRepository();

  @override
  Future<List<Child>> getChildrenByParent(String parentId) {
    // TODO(DB): Query tabel `children` dengan filter `parent_id = parentId` (RLS aktif).
    throw UnimplementedError(
      'RemoteChildRepository.getChildrenByParent belum diimplementasikan',
    );
  }

  @override
  Future<Child> getChildById(String childId) {
    // TODO(DB): Ambil satu baris `children` berdasarkan `id`.
    throw UnimplementedError(
      'RemoteChildRepository.getChildById belum diimplementasikan',
    );
  }

  @override
  Future<bool> getWhatsappReminderEnabled(String parentId) {
    // TODO(DB): Baca kolom `whatsapp_reminder_enabled` pada profil orang tua.
    throw UnimplementedError(
      'RemoteChildRepository.getWhatsappReminderEnabled belum diimplementasikan',
    );
  }

  @override
  Future<void> setWhatsappReminderEnabled({
    required String parentId,
    required bool enabled,
  }) {
    // TODO(DB): Update kolom `whatsapp_reminder_enabled` di tabel `users` / `notification_preferences`.
    throw UnimplementedError(
      'RemoteChildRepository.setWhatsappReminderEnabled belum diimplementasikan',
    );
  }

  @override
  Future<QueueEntry> reRegisterNextVisit({
    required String childId,
    required String sessionId,
  }) {
    // TODO(DB): Upsert entri `queue_entries` untuk `session_id` dan `child_id`.
    throw UnimplementedError(
      'RemoteChildRepository.reRegisterNextVisit belum diimplementasikan',
    );
  }
}

import '../../../../shared/models/posyandu_session.dart';
import '../domain/session_repository.dart';

class RemoteSessionRepository implements SessionRepository {
  const RemoteSessionRepository();

  @override
  Future<List<PosyanduSession>> getSessionsByMonth({
    required String posyanduId,
    required int year,
    required int month,
  }) {
    // TODO(DB): Query tabel `posyandu_sessions` berdasarkan `posyandu_id` dan rentang bulan.
    throw UnimplementedError(
      'RemoteSessionRepository.getSessionsByMonth belum diimplementasikan',
    );
  }

  @override
  Future<PosyanduSession?> getActiveOrNextSession(String posyanduId) {
    // TODO(DB): Ambil sesi terdekat dengan `status IN ('active', 'upcoming')` urut `date ASC`.
    throw UnimplementedError(
      'RemoteSessionRepository.getActiveOrNextSession belum diimplementasikan',
    );
  }

  @override
  Future<PosyanduSession> createSession(PosyanduSession session) {
    // TODO(DB): Insert baris baru ke tabel `posyandu_sessions` dan jadwalkan pengingat H-2.
    throw UnimplementedError(
      'RemoteSessionRepository.createSession belum diimplementasikan',
    );
  }
}

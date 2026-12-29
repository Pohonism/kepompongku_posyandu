import '../../../../shared/models/posyandu_session.dart';

/// Kontrak repository jadwal sesi Posyandu (F2 Master Data 2: CRUD Lengkap).
abstract interface class SessionRepository {
  Future<List<PosyanduSession>> getSessionsByMonth({
    required String posyanduId,
    required int year,
    required int month,
  });

  Future<PosyanduSession?> getActiveOrNextSession(String posyanduId);

  Future<PosyanduSession> createSession(PosyanduSession session);

  Future<PosyanduSession> updateSession(PosyanduSession session);

  Future<void> deleteSession(String sessionId);
}

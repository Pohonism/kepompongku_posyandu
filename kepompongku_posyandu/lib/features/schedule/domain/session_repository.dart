import '../../../../shared/models/posyandu_session.dart';

/// Kontrak repository jadwal sesi Posyandu (hari ini & mendatang).
abstract interface class SessionRepository {
  Future<List<PosyanduSession>> getSessionsByMonth({
    required String posyanduId,
    required int year,
    required int month,
  });

  Future<PosyanduSession?> getActiveOrNextSession(String posyanduId);

  Future<PosyanduSession> createSession(PosyanduSession session);
}

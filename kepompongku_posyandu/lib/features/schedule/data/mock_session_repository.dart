import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/posyandu_session.dart';
import '../domain/session_repository.dart';

class MockSessionRepository implements SessionRepository {
  MockSessionRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<PosyanduSession>> getSessionsByMonth({
    required String posyanduId,
    required int year,
    required int month,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 360));
    final filtered =
        _store.sessions
            .where((s) => s.date.year == year && s.date.month == month)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return filtered;
  }

  @override
  Future<PosyanduSession?> getActiveOrNextSession(String posyanduId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final s in _store.sessions) {
      if (s.status == SessionStatus.active) return s;
    }
    for (final s in _store.sessions) {
      if (s.status == SessionStatus.upcoming) return s;
    }
    return null;
  }

  @override
  Future<PosyanduSession> createSession(PosyanduSession session) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    _store.sessions.add(session);
    return session;
  }
}

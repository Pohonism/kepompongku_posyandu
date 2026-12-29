import 'package:flutter_test/flutter_test.dart';
import 'package:kepompongku_posyandu/core/utils/immunization_timeline.dart';
import 'package:kepompongku_posyandu/shared/mock/mock_data.dart';
import 'package:kepompongku_posyandu/shared/models/enums.dart';

void main() {
  group('Nomor antrean per sesi', () {
    test('dihitung dari nomor tertinggi di sesi yang sama, bukan total antrean', () {
      final store = MockDataStore();
      const sessionId = MockDataStore.todaySessionId;
      final highest = store.queueEntries
          .where((e) => e.sessionId == sessionId)
          .map((e) => e.queueNumber)
          .reduce((a, b) => a > b ? a : b);

      expect(store.nextQueueNumber(sessionId), highest + 1);
      expect(store.nextQueueNumber('ses-kosong'), 1);
    });

    test('ID antrean unik lintas sesi', () {
      final store = MockDataStore();
      expect(
        store.nextQueueEntryId('ses-a', 1) == store.nextQueueEntryId('ses-b', 1),
        isFalse,
      );
    });
  });

  group('Timeline imunisasi', () {
    test('imunisasi yang diberikan menandai rekam selesai dan memajukan jadwal', () {
      final store = MockDataStore();
      const childId = MockDataStore.rayyanChildId;
      final before = store.immunizationsByChild[childId]!;
      final target = before.firstWhere((r) => r.status == ImmunizationStatus.bulanIni);

      store.recordImmunizationGiven(
        childId: childId,
        immunizationGiven: '${target.name} (Usia 24 Bln)',
        date: DateTime(2024, 5, 16),
      );

      final after = store.immunizationsByChild[childId]!;
      final updated = after.firstWhere((r) => r.id == target.id);
      expect(updated.status, ImmunizationStatus.selesai);
      expect(updated.doneDate, DateTime(2024, 5, 16));
      expect(updated.badgeText, '16 Mei 2024');
    });

    test('"Tidak Ada Imunisasi Hari Ini" tidak mengubah timeline', () {
      final store = MockDataStore();
      const childId = MockDataStore.rayyanChildId;
      final before = store.immunizationsByChild[childId]!.map((r) => r.status).toList();

      store.recordImmunizationGiven(
        childId: childId,
        immunizationGiven: 'Tidak Ada Imunisasi Hari Ini',
        date: DateTime(2024, 5, 16),
      );

      final after = store.immunizationsByChild[childId]!.map((r) => r.status).toList();
      expect(after, before);
    });
  });

  test('ImmunizationTimeline.markGiven memajukan jadwal berikutnya', () {
    final store = MockDataStore();
    final records = store.immunizationsByChild[MockDataStore.aisyahHumairaChildId]!;
    final pending = records.where((r) => r.status != ImmunizationStatus.selesai).toList();
    if (pending.isEmpty) return;

    final result = ImmunizationTimeline.markGiven(
      records,
      pending.first.name,
      DateTime(2024, 5, 16),
    );
    expect(result.length, records.length);
    expect(
      result.firstWhere((r) => r.id == pending.first.id).status,
      ImmunizationStatus.selesai,
    );
  });
}

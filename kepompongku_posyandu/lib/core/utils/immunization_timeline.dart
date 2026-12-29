import '../../shared/models/enums.dart';
import '../../shared/models/immunization_record.dart';

/// Logika murni untuk memajukan timeline imunisasi (dipakai mock dan Firestore).
abstract final class ImmunizationTimeline {
  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Mengembalikan daftar baru dengan panjang & urutan sama. Rekam yang cocok
  /// dengan [given] menjadi `selesai`; jadwal `mendatang` berikutnya naik
  /// menjadi `bulanIni` bila belum ada yang `bulanIni`.
  static List<ImmunizationRecord> markGiven(
    List<ImmunizationRecord> records,
    String? given,
    DateTime date,
  ) {
    final text = given?.trim().toLowerCase() ?? '';
    if (text.isEmpty || text.startsWith('tidak ada')) return records;

    final result = List<ImmunizationRecord>.from(records);
    final idx = result.indexWhere(
      (r) =>
          r.status != ImmunizationStatus.selesai &&
          text.contains(r.name.toLowerCase()),
    );
    if (idx == -1) return records;

    final r = result[idx];
    result[idx] = ImmunizationRecord(
      id: r.id,
      childId: r.childId,
      name: r.name,
      description: r.description,
      recommendedAgeMonths: r.recommendedAgeMonths,
      doneDate: date,
      badgeText: '${date.day} ${_shortMonths[date.month - 1]} ${date.year}',
      status: ImmunizationStatus.selesai,
    );

    if (!result.any((e) => e.status == ImmunizationStatus.bulanIni)) {
      final next = result.indexWhere((e) => e.status == ImmunizationStatus.mendatang);
      if (next != -1) {
        final n = result[next];
        result[next] = ImmunizationRecord(
          id: n.id,
          childId: n.childId,
          name: n.name,
          description: n.description,
          recommendedAgeMonths: n.recommendedAgeMonths,
          badgeText: 'Bulan Ini',
          upcomingScheduleNote: n.upcomingScheduleNote,
          status: ImmunizationStatus.bulanIni,
        );
      }
    }
    return result;
  }
}

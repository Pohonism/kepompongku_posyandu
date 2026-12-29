/// Utilitas perhitungan usia balita dalam bulan & label tampilan ramah orang tua.
abstract final class AgeUtils {
  /// Menghitung usia penuh dalam satuan bulan dari `birthDate` hingga `referenceDate`.
  static int ageInMonths({
    required DateTime birthDate,
    required DateTime referenceDate,
  }) {
    int months =
        (referenceDate.year - birthDate.year) * 12 +
        (referenceDate.month - birthDate.month);
    if (referenceDate.day < birthDate.day) {
      months -= 1;
    }
    return months < 0 ? 0 : months;
  }

  /// Format label Kader, contoh: `"24 Bulan"` atau `"24 Bln"`.
  static String formatMonthsLabel(int totalMonths, {bool abbreviated = false}) {
    final unit = abbreviated ? 'Bln' : 'Bulan';
    return '$totalMonths $unit';
  }

  /// Format label Orang Tua di Beranda, contoh: `"2 thn 0 bln"` atau `"6 bln"`.
  static String formatYearsMonthsCompact(int totalMonths) {
    if (totalMonths < 12) {
      return '$totalMonths bln';
    }
    final years = totalMonths ~/ 12;
    final remainingMonths = totalMonths % 12;
    if (remainingMonths == 0) {
      return '$years thn';
    }
    return '$years thn $remainingMonths bln';
  }
}

import 'package:intl/intl.dart';

import '../l10n/app_strings.dart';

/// Utilitas pemformatan tanggal `id_ID`, sapaan berbasis jam, dan kalkulasi
/// hitung mundur sesi Posyandu (tanpa hardcode string selisih hari).
abstract final class AppDateUtils {
  static const String localeId = 'id_ID';

  /// Format contoh: `"Kamis, 16 Mei 2024"`.
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', localeId).format(date);
  }

  /// Format contoh: `"16 Mei 2024"`.
  static String formatMediumDate(DateTime date) {
    return DateFormat('d MMMM yyyy', localeId).format(date);
  }

  /// Format contoh: `"12 Feb 2022"`.
  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM yyyy', localeId).format(date);
  }

  /// Format contoh: `"Mei 2024"`.
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', localeId).format(date);
  }

  /// Format khusus formulir tanggal lahir Indonesia: `"dd/MM/yyyy"`.
  static String formatInputDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', localeId).format(date);
  }

  /// Mengembalikan sapaan hangat sesuai jam perangkat/referensi.
  static String greetingForTime([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour >= 4 && hour < 11) {
      return AppStrings.greetingMorning;
    } else if (hour >= 11 && hour < 15) {
      return AppStrings.greetingAfternoon;
    } else if (hour >= 15 && hour < 18) {
      return AppStrings.greetingEvening;
    }
    return AppStrings.greetingNight;
  }

  /// Menghitung selisih hari kalender antara `referenceDate` dan `targetDate`.
  static int daysUntil({
    required DateTime targetDate,
    required DateTime referenceDate,
  }) {
    final start = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final end = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return end.difference(start).inDays;
  }

  /// Menghasilkan label hitung mundur dinamis, mis. `"2 Hari Lagi"`,
  /// `"12 Hari Lagi"`, `"Hari Ini"`, atau `"Besok"`.
  static String formatCountdownLabel({
    required DateTime targetDate,
    required DateTime referenceDate,
  }) {
    final diff = daysUntil(
      targetDate: targetDate,
      referenceDate: referenceDate,
    );
    if (diff < 0) {
      return 'Selesai';
    }
    if (diff == 0) {
      return 'Hari Ini';
    }
    if (diff == 1) {
      return 'Besok';
    }
    return '$diff Hari Lagi';
  }
}

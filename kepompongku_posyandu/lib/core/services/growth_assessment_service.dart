import '../../shared/models/enums.dart';
import '../../shared/models/growth_models.dart';

/// Kontrak penilaian status pertumbuhan/KMS balita (`BB/U`, `TB/U`, `LK/U`, `LiLA`).
///
/// Seam ini memisahkan UI pemeriksaan dari rumus antropometri sehingga nantinya
/// dapat diganti penuh dengan tabel referensi z-score WHO Antro resmi.
abstract interface class GrowthAssessmentService {
  GrowthAssessmentResult assess({
    required int ageMonths,
    required Gender gender,
    required double? weightKg,
    required double? prevWeightKg,
    required double? heightCm,
    required double? prevHeightCm,
    required double? headCircumferenceCm,
    required double? upperArmCircumferenceCm,
  });
}

/// ============================================================================
/// PLACEHOLDER — bukan perhitungan z-score WHO resmi.
/// ============================================================================
/// Implementasi sementara berbasis ambang sederhana untuk kebutuhan prototipe UI
/// dan umpan balik otomatis formulir pemeriksaan. Wajib diganti dengan tabel LMS
/// & perhitungan SD/z-score standar pertumbuhan anak WHO (Permenkes No. 2/2020)
/// sebelum digunakan untuk keputusan klinis sesungguhnya.
class PlaceholderGrowthAssessmentService implements GrowthAssessmentService {
  const PlaceholderGrowthAssessmentService();

  // TODO(INTEGRATION): Ganti metode ini dengan lookup tabel LMS z-score WHO
  // resmi (`BB/U`, `PB/U` atau `TB/U`, `BB/TB`, `LK/U`) sesuai jenis kelamin & usia hari/bulan.
  @override
  GrowthAssessmentResult assess({
    required int ageMonths,
    required Gender gender,
    required double? weightKg,
    required double? prevWeightKg,
    required double? heightCm,
    required double? prevHeightCm,
    required double? headCircumferenceCm,
    required double? upperArmCircumferenceCm,
  }) {
    final (minIdeal, maxIdeal) = _approximateIdealWeightRange(
      ageMonths: ageMonths,
      gender: gender,
    );

    double? weightDiff;
    if (weightKg != null && prevWeightKg != null) {
      weightDiff = double.parse((weightKg - prevWeightKg).toStringAsFixed(1));
    }

    double? heightDiff;
    if (heightCm != null && prevHeightCm != null) {
      heightDiff = double.parse((heightCm - prevHeightCm).toStringAsFixed(1));
    }

    GrowthStatus kmsStatus = GrowthStatus.garisHijau;
    String weightBadgeLabel = 'Belum diisi';

    if (weightKg != null) {
      if (weightKg < minIdeal * 0.88) {
        kmsStatus = GrowthStatus.perluPerhatian;
      } else if (weightKg < minIdeal ||
          (weightDiff != null && weightDiff < 0)) {
        kmsStatus = GrowthStatus.garisKuning;
      } else {
        kmsStatus = GrowthStatus.garisHijau;
      }

      final statusWord = switch (kmsStatus) {
        GrowthStatus.garisHijau => 'Normal',
        GrowthStatus.garisKuning =>
          (weightDiff != null && weightDiff < 0) ? 'Turun' : 'Pantauan',
        GrowthStatus.perluPerhatian => 'Perhatian',
      };

      if (weightDiff != null) {
        final sign = weightDiff >= 0 ? '+' : '';
        weightBadgeLabel =
            '$sign${weightDiff.toStringAsFixed(1)} kg ($statusWord)';
      } else {
        weightBadgeLabel = statusWord;
      }
    }

    String heightBadgeLabel = 'Sesuai Usia';
    if (heightDiff != null) {
      final sign = heightDiff >= 0 ? '+' : '';
      heightBadgeLabel = '$sign${heightDiff.toStringAsFixed(1)} cm';
    }

    HeadCircumferenceStatus lkStatus = HeadCircumferenceStatus.normosefal;
    if (headCircumferenceCm != null) {
      if (headCircumferenceCm < 33.0) {
        lkStatus = HeadCircumferenceStatus.mikrosefal;
      } else if (headCircumferenceCm > 53.5) {
        lkStatus = HeadCircumferenceStatus.makrosefal;
      }
    }

    LilaStatus lilaStatus = LilaStatus.pitaHijau;
    if (upperArmCircumferenceCm != null) {
      if (upperArmCircumferenceCm < 11.5) {
        lilaStatus = LilaStatus.pitaMerah;
      } else if (upperArmCircumferenceCm < 12.5) {
        lilaStatus = LilaStatus.pitaKuning;
      }
    }

    return GrowthAssessmentResult(
      idealWeightMinKg: minIdeal,
      idealWeightMaxKg: maxIdeal,
      kmsStatus: kmsStatus,
      weightBadgeLabel: weightBadgeLabel,
      heightBadgeLabel: heightBadgeLabel,
      lkStatus: lkStatus,
      lilaStatus: lilaStatus,
      weightDiffKg: weightDiff,
      heightDiffCm: heightDiff,
    );
  }

  (double, double) _approximateIdealWeightRange({
    required int ageMonths,
    required Gender gender,
  }) {
    // PLACEHOLDER — aproksimasi koridor hijau untuk pratinjau UI (usia 24 bln L = 10.6 - 14.8 kg).
    if (ageMonths >= 22 && ageMonths <= 26 && gender == Gender.male) {
      return (10.6, 14.8);
    }
    final offset = gender == Gender.male ? 0.3 : 0.0;
    final median = 3.3 + (ageMonths * 0.38) + offset;
    final min = double.parse((median * 0.84).toStringAsFixed(1));
    final max = double.parse((median * 1.18).toStringAsFixed(1));
    return (min, max);
  }
}

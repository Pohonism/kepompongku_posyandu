import 'enums.dart';

/// Titik pertumbuhan anak pada sumbu usia bulan (`GrowthPoint`).
class GrowthPoint {
  const GrowthPoint({required this.ageMonths, required this.value});

  final int ageMonths;
  final double value;

  factory GrowthPoint.fromJson(Map<String, dynamic> json) {
    return GrowthPoint(
      ageMonths: json['age_months'] as int,
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'age_months': ageMonths, 'value': value};
  }
}

/// Koridor area normal standar WHO (`WhoBandPoint`) dari usia 0–24 bulan.
class WhoBandPoint {
  const WhoBandPoint({
    required this.ageMonths,
    required this.min,
    required this.max,
  });

  final int ageMonths;
  final double min;
  final double max;

  factory WhoBandPoint.fromJson(Map<String, dynamic> json) {
    return WhoBandPoint(
      ageMonths: json['age_months'] as int,
      min: (json['min'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'age_months': ageMonths, 'min': min, 'max': max};
  }
}

/// Hasil kalkulasi real-time `GrowthAssessmentService`.
class GrowthAssessmentResult {
  const GrowthAssessmentResult({
    required this.idealWeightMinKg,
    required this.idealWeightMaxKg,
    required this.kmsStatus,
    required this.weightBadgeLabel,
    required this.heightBadgeLabel,
    required this.lkStatus,
    required this.lilaStatus,
    this.weightDiffKg,
    this.heightDiffCm,
  });

  final double idealWeightMinKg;
  final double idealWeightMaxKg;
  final GrowthStatus kmsStatus;
  final String weightBadgeLabel;
  final String heightBadgeLabel;
  final HeadCircumferenceStatus lkStatus;
  final LilaStatus lilaStatus;
  final double? weightDiffKg;
  final double? heightDiffCm;
}

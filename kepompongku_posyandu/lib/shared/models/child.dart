import '../../core/utils/age_utils.dart';
import 'enums.dart';

/// Entity data anak/balita (`Child`) dengan key JSON `snake_case`.
class Child {
  const Child({
    required this.id,
    required this.parentId,
    required this.motherName,
    required this.fullName,
    required this.birthDate,
    required this.gender,
    this.nik,
    this.photoUrl,
    this.lastWeightKg,
    this.prevWeightKg,
    this.lastHeightCm,
    this.prevHeightCm,
    this.lastHeadCircumferenceCm,
    this.prevHeadCircumferenceCm,
    this.lastUpperArmCircumferenceCm,
    this.lastExaminedAt,
    this.lastExaminedPosyandu = 'Posyandu Melati',
    this.kmsStatus = GrowthStatus.garisHijau,
    this.growthAffirmationTitle = 'Pertumbuhan Berada di Jalur Emas',
    this.growthAffirmationBody = 'Kenaikan berat badan konsisten mengikuti kurva hijau standar WHO. Dekapan nutrisi dan ASI Ibu bekerja dengan sangat baik.',
  });

  final String id;
  final String parentId;
  final String motherName;
  final String fullName;
  final DateTime birthDate;
  final Gender gender;
  final String? nik;
  final String? photoUrl;
  final double? lastWeightKg;
  final double? prevWeightKg;
  final double? lastHeightCm;
  final double? prevHeightCm;
  final double? lastHeadCircumferenceCm;
  final double? prevHeadCircumferenceCm;
  final double? lastUpperArmCircumferenceCm;
  final DateTime? lastExaminedAt;
  final String lastExaminedPosyandu;
  final GrowthStatus kmsStatus;
  final String growthAffirmationTitle;
  final String growthAffirmationBody;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  int ageInMonthsAt(DateTime referenceDate) {
    return AgeUtils.ageInMonths(
      birthDate: birthDate,
      referenceDate: referenceDate,
    );
  }

  double? get weightDeltaKg {
    if (lastWeightKg == null || prevWeightKg == null) return null;
    return double.parse((lastWeightKg! - prevWeightKg!).toStringAsFixed(1));
  }

  double? get heightDeltaCm {
    if (lastHeightCm == null || prevHeightCm == null) return null;
    return double.parse((lastHeightCm! - prevHeightCm!).toStringAsFixed(1));
  }

  String? get maskedNik {
    final raw = nik?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.length < 10) return raw;
    return '${raw.substring(0, 6)}••••••${raw.substring(raw.length - 4)}';
  }

  Child copyWith({
    String? id,
    String? parentId,
    String? motherName,
    String? fullName,
    DateTime? birthDate,
    Gender? gender,
    String? nik,
    String? photoUrl,
    double? lastWeightKg,
    double? prevWeightKg,
    double? lastHeightCm,
    double? prevHeightCm,
    double? lastHeadCircumferenceCm,
    double? prevHeadCircumferenceCm,
    double? lastUpperArmCircumferenceCm,
    DateTime? lastExaminedAt,
    String? lastExaminedPosyandu,
    GrowthStatus? kmsStatus,
    String? growthAffirmationTitle,
    String? growthAffirmationBody,
  }) {
    return Child(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      motherName: motherName ?? this.motherName,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      nik: nik ?? this.nik,
      photoUrl: photoUrl ?? this.photoUrl,
      lastWeightKg: lastWeightKg ?? this.lastWeightKg,
      prevWeightKg: prevWeightKg ?? this.prevWeightKg,
      lastHeightCm: lastHeightCm ?? this.lastHeightCm,
      prevHeightCm: prevHeightCm ?? this.prevHeightCm,
      lastHeadCircumferenceCm:
          lastHeadCircumferenceCm ?? this.lastHeadCircumferenceCm,
      prevHeadCircumferenceCm:
          prevHeadCircumferenceCm ?? this.prevHeadCircumferenceCm,
      lastUpperArmCircumferenceCm:
          lastUpperArmCircumferenceCm ?? this.lastUpperArmCircumferenceCm,
      lastExaminedAt: lastExaminedAt ?? this.lastExaminedAt,
      lastExaminedPosyandu: lastExaminedPosyandu ?? this.lastExaminedPosyandu,
      kmsStatus: kmsStatus ?? this.kmsStatus,
      growthAffirmationTitle:
          growthAffirmationTitle ?? this.growthAffirmationTitle,
      growthAffirmationBody:
          growthAffirmationBody ?? this.growthAffirmationBody,
    );
  }

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] as String,
      parentId: json['parent_id'] as String,
      motherName: (json['mother_name'] as String?) ?? '',
      fullName: json['full_name'] as String,
      birthDate: DateTime.parse(json['birth_date'] as String),
      gender: Gender.fromJson(json['gender'] as String),
      nik: json['nik'] as String?,
      photoUrl: json['photo_url'] as String?,
      lastWeightKg: (json['last_weight_kg'] as num?)?.toDouble(),
      prevWeightKg: (json['prev_weight_kg'] as num?)?.toDouble(),
      lastHeightCm: (json['last_height_cm'] as num?)?.toDouble(),
      prevHeightCm: (json['prev_height_cm'] as num?)?.toDouble(),
      lastHeadCircumferenceCm: (json['last_head_circumference_cm'] as num?)
          ?.toDouble(),
      prevHeadCircumferenceCm: (json['prev_head_circumference_cm'] as num?)
          ?.toDouble(),
      lastUpperArmCircumferenceCm:
          (json['last_upper_arm_circumference_cm'] as num?)?.toDouble(),
      lastExaminedAt: json['last_examined_at'] != null
          ? DateTime.parse(json['last_examined_at'] as String)
          : null,
      lastExaminedPosyandu:
          (json['last_examined_posyandu'] as String?) ?? 'Posyandu Melati',
      kmsStatus: json['kms_status'] != null
          ? GrowthStatus.fromJson(json['kms_status'] as String)
          : GrowthStatus.garisHijau,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'mother_name': motherName,
      'full_name': fullName,
      'birth_date': birthDate.toIso8601String(),
      'gender': gender.jsonValue,
      'nik': nik,
      'photo_url': photoUrl,
      'last_weight_kg': lastWeightKg,
      'prev_weight_kg': prevWeightKg,
      'last_height_cm': lastHeightCm,
      'prev_height_cm': prevHeightCm,
      'last_head_circumference_cm': lastHeadCircumferenceCm,
      'prev_head_circumference_cm': prevHeadCircumferenceCm,
      'last_upper_arm_circumference_cm': lastUpperArmCircumferenceCm,
      'last_examined_at': lastExaminedAt?.toIso8601String(),
      'last_examined_posyandu': lastExaminedPosyandu,
      'kms_status': kmsStatus.jsonValue,
    };
  }
}

import 'enums.dart';

/// Entity hasil pemeriksaan antropometri, imunisasi, & konseling balita (`Examination`).
class Examination {
  const Examination({
    required this.id,
    required this.childId,
    required this.childName,
    required this.childAgeMonths,
    required this.motherName,
    required this.sessionId,
    required this.sessionDate,
    required this.queueEntryId,
    required this.weightKg,
    required this.heightCm,
    required this.headCircumferenceCm,
    required this.upperArmCircumferenceCm,
    required this.supplements,
    required this.cadreNotes,
    required this.kmsStatus,
    required this.examinedBy,
    required this.isDraft,
    required this.createdAt,
    this.childNikMasked,
    this.prevWeightKg,
    this.prevHeightCm,
    this.immunizationGiven,
    this.recommendationNote,
    this.lkStatus = HeadCircumferenceStatus.normosefal,
    this.lilaStatus = LilaStatus.pitaHijau,
    this.isArchivedCompact = false,
  });

  final String id;
  final String childId;
  final String childName;
  final int childAgeMonths;
  final String motherName;
  final String? childNikMasked;
  final String sessionId;
  final DateTime sessionDate;
  final String queueEntryId;
  final double weightKg;
  final double? prevWeightKg;
  final double heightCm;
  final double? prevHeightCm;
  final double headCircumferenceCm;
  final double upperArmCircumferenceCm;
  final String? immunizationGiven;
  final List<Supplement> supplements;
  final String cadreNotes;
  final String? recommendationNote;
  final GrowthStatus kmsStatus;
  final HeadCircumferenceStatus lkStatus;
  final LilaStatus lilaStatus;
  final List<String> examinedBy;
  final bool isDraft;
  final DateTime createdAt;
  final bool isArchivedCompact;

  double? get weightDiffKg {
    if (prevWeightKg == null) return null;
    return double.parse((weightKg - prevWeightKg!).toStringAsFixed(1));
  }

  double? get heightDiffCm {
    if (prevHeightCm == null) return null;
    return double.parse((heightCm - prevHeightCm!).toStringAsFixed(1));
  }

  String get examinedByJoined => examinedBy.join(' & ');

  Examination copyWith({
    String? id,
    String? childId,
    String? childName,
    int? childAgeMonths,
    String? motherName,
    String? childNikMasked,
    String? sessionId,
    DateTime? sessionDate,
    String? queueEntryId,
    double? weightKg,
    double? prevWeightKg,
    double? heightCm,
    double? prevHeightCm,
    double? headCircumferenceCm,
    double? upperArmCircumferenceCm,
    String? immunizationGiven,
    List<Supplement>? supplements,
    String? cadreNotes,
    String? recommendationNote,
    GrowthStatus? kmsStatus,
    HeadCircumferenceStatus? lkStatus,
    LilaStatus? lilaStatus,
    List<String>? examinedBy,
    bool? isDraft,
    DateTime? createdAt,
    bool? isArchivedCompact,
  }) {
    return Examination(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      childAgeMonths: childAgeMonths ?? this.childAgeMonths,
      motherName: motherName ?? this.motherName,
      childNikMasked: childNikMasked ?? this.childNikMasked,
      sessionId: sessionId ?? this.sessionId,
      sessionDate: sessionDate ?? this.sessionDate,
      queueEntryId: queueEntryId ?? this.queueEntryId,
      weightKg: weightKg ?? this.weightKg,
      prevWeightKg: prevWeightKg ?? this.prevWeightKg,
      heightCm: heightCm ?? this.heightCm,
      prevHeightCm: prevHeightCm ?? this.prevHeightCm,
      headCircumferenceCm: headCircumferenceCm ?? this.headCircumferenceCm,
      upperArmCircumferenceCm:
          upperArmCircumferenceCm ?? this.upperArmCircumferenceCm,
      immunizationGiven: immunizationGiven ?? this.immunizationGiven,
      supplements: supplements ?? this.supplements,
      cadreNotes: cadreNotes ?? this.cadreNotes,
      recommendationNote: recommendationNote ?? this.recommendationNote,
      kmsStatus: kmsStatus ?? this.kmsStatus,
      lkStatus: lkStatus ?? this.lkStatus,
      lilaStatus: lilaStatus ?? this.lilaStatus,
      examinedBy: examinedBy ?? this.examinedBy,
      isDraft: isDraft ?? this.isDraft,
      createdAt: createdAt ?? this.createdAt,
      isArchivedCompact: isArchivedCompact ?? this.isArchivedCompact,
    );
  }

  factory Examination.fromJson(Map<String, dynamic> json) {
    return Examination(
      id: json['id'] as String,
      childId: json['child_id'] as String,
      childName: (json['child_name'] as String?) ?? '',
      childAgeMonths: (json['child_age_months'] as int?) ?? 0,
      motherName: (json['mother_name'] as String?) ?? '',
      childNikMasked: json['child_nik_masked'] as String?,
      sessionId: json['session_id'] as String,
      sessionDate: DateTime.parse(json['session_date'] as String),
      queueEntryId: json['queue_entry_id'] as String,
      weightKg: (json['weight_kg'] as num).toDouble(),
      prevWeightKg: (json['prev_weight_kg'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num).toDouble(),
      prevHeightCm: (json['prev_height_cm'] as num?)?.toDouble(),
      headCircumferenceCm: (json['head_circumference_cm'] as num).toDouble(),
      upperArmCircumferenceCm: (json['upper_arm_circumference_cm'] as num)
          .toDouble(),
      immunizationGiven: json['immunization_given'] as String?,
      supplements: (json['supplements'] as List<dynamic>? ?? const [])
          .map((e) => Supplement.fromJson(e as String))
          .toList(),
      cadreNotes: (json['cadre_notes'] as String?) ?? '',
      recommendationNote: json['recommendation_note'] as String?,
      kmsStatus: GrowthStatus.fromJson(json['kms_status'] as String),
      lkStatus: json['lk_status'] != null
          ? HeadCircumferenceStatus.fromJson(json['lk_status'] as String)
          : HeadCircumferenceStatus.normosefal,
      lilaStatus: json['lila_status'] != null
          ? LilaStatus.fromJson(json['lila_status'] as String)
          : LilaStatus.pitaHijau,
      examinedBy: (json['examined_by'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      isDraft: (json['is_draft'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'child_name': childName,
      'child_age_months': childAgeMonths,
      'mother_name': motherName,
      'child_nik_masked': childNikMasked,
      'session_id': sessionId,
      'session_date': sessionDate.toIso8601String(),
      'queue_entry_id': queueEntryId,
      'weight_kg': weightKg,
      'prev_weight_kg': prevWeightKg,
      'height_cm': heightCm,
      'prev_height_cm': prevHeightCm,
      'head_circumference_cm': headCircumferenceCm,
      'upper_arm_circumference_cm': upperArmCircumferenceCm,
      'immunization_given': immunizationGiven,
      'supplements': supplements.map((e) => e.jsonValue).toList(),
      'cadre_notes': cadreNotes,
      'recommendation_note': recommendationNote,
      'kms_status': kmsStatus.jsonValue,
      'lk_status': lkStatus.jsonValue,
      'lila_status': lilaStatus.jsonValue,
      'examined_by': examinedBy,
      'is_draft': isDraft,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

import 'enums.dart';

/// Entity rekam imunisasi wajib balita (`ImmunizationRecord`).
class ImmunizationRecord {
  const ImmunizationRecord({
    required this.id,
    required this.childId,
    required this.name,
    required this.description,
    required this.recommendedAgeMonths,
    required this.status,
    this.doneDate,
    this.badgeText,
    this.upcomingScheduleNote,
  });

  final String id;
  final String childId;
  final String name;
  final String description;
  final int recommendedAgeMonths;
  final DateTime? doneDate;
  final String? badgeText;
  final String? upcomingScheduleNote;
  final ImmunizationStatus status;

  ImmunizationRecord copyWith({
    String? id,
    String? childId,
    String? name,
    String? description,
    int? recommendedAgeMonths,
    DateTime? doneDate,
    String? badgeText,
    String? upcomingScheduleNote,
    ImmunizationStatus? status,
  }) {
    return ImmunizationRecord(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      name: name ?? this.name,
      description: description ?? this.description,
      recommendedAgeMonths: recommendedAgeMonths ?? this.recommendedAgeMonths,
      doneDate: doneDate ?? this.doneDate,
      badgeText: badgeText ?? this.badgeText,
      upcomingScheduleNote: upcomingScheduleNote ?? this.upcomingScheduleNote,
      status: status ?? this.status,
    );
  }

  factory ImmunizationRecord.fromJson(Map<String, dynamic> json) {
    return ImmunizationRecord(
      id: json['id'] as String,
      childId: json['child_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      recommendedAgeMonths: json['recommended_age_months'] as int,
      doneDate: json['done_date'] != null
          ? DateTime.parse(json['done_date'] as String)
          : null,
      badgeText: json['badge_text'] as String?,
      upcomingScheduleNote: json['upcoming_schedule_note'] as String?,
      status: ImmunizationStatus.fromJson(json['status'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'name': name,
      'description': description,
      'recommended_age_months': recommendedAgeMonths,
      'done_date': doneDate?.toIso8601String(),
      'badge_text': badgeText,
      'upcoming_schedule_note': upcomingScheduleNote,
      'status': status.jsonValue,
    };
  }
}

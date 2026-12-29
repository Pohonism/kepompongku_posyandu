import 'enums.dart';

/// Entity antrean balita per sesi Posyandu (`QueueEntry`).
class QueueEntry {
  const QueueEntry({
    required this.id,
    required this.sessionId,
    required this.childId,
    required this.childName,
    required this.childGender,
    required this.childAgeMonths,
    required this.motherName,
    required this.queueNumber,
    required this.status,
    this.childNikMasked,
    this.lastWeightKg,
    this.lastLengthCm,
    this.lastHeadCircumferenceCm,
    this.scheduledService,
    this.scheduledImmunization,
    this.estimatedWait,
    this.arrivalTime,
    this.resultSummary,
    this.kmsStatus,
  });

  final String id;
  final String sessionId;
  final String childId;
  final String childName;
  final Gender childGender;
  final int childAgeMonths;
  final String motherName;
  final int queueNumber;
  final QueueStatus status;
  final String? childNikMasked;
  final double? lastWeightKg;
  final double? lastLengthCm;
  final double? lastHeadCircumferenceCm;
  final String? scheduledService;
  final String? scheduledImmunization;
  final String? estimatedWait;
  final String? arrivalTime;
  final String? resultSummary;
  final GrowthStatus? kmsStatus;

  String get queueLabel => '#$queueNumber';

  QueueEntry copyWith({
    String? id,
    String? sessionId,
    String? childId,
    String? childName,
    Gender? childGender,
    int? childAgeMonths,
    String? motherName,
    int? queueNumber,
    QueueStatus? status,
    String? childNikMasked,
    double? lastWeightKg,
    double? lastLengthCm,
    double? lastHeadCircumferenceCm,
    String? scheduledService,
    String? scheduledImmunization,
    String? estimatedWait,
    String? arrivalTime,
    String? resultSummary,
    GrowthStatus? kmsStatus,
  }) {
    return QueueEntry(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      childGender: childGender ?? this.childGender,
      childAgeMonths: childAgeMonths ?? this.childAgeMonths,
      motherName: motherName ?? this.motherName,
      queueNumber: queueNumber ?? this.queueNumber,
      status: status ?? this.status,
      childNikMasked: childNikMasked ?? this.childNikMasked,
      lastWeightKg: lastWeightKg ?? this.lastWeightKg,
      lastLengthCm: lastLengthCm ?? this.lastLengthCm,
      lastHeadCircumferenceCm:
          lastHeadCircumferenceCm ?? this.lastHeadCircumferenceCm,
      scheduledService: scheduledService ?? this.scheduledService,
      scheduledImmunization:
          scheduledImmunization ?? this.scheduledImmunization,
      estimatedWait: estimatedWait ?? this.estimatedWait,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      resultSummary: resultSummary ?? this.resultSummary,
      kmsStatus: kmsStatus ?? this.kmsStatus,
    );
  }

  factory QueueEntry.fromJson(Map<String, dynamic> json) {
    return QueueEntry(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      childId: json['child_id'] as String,
      childName: json['child_name'] as String,
      childGender: Gender.fromJson(json['child_gender'] as String),
      childAgeMonths: json['child_age_months'] as int,
      motherName: json['mother_name'] as String,
      queueNumber: json['queue_number'] as int,
      status: QueueStatus.fromJson(json['status'] as String),
      childNikMasked: json['child_nik_masked'] as String?,
      lastWeightKg: (json['last_weight_kg'] as num?)?.toDouble(),
      lastLengthCm: (json['last_length_cm'] as num?)?.toDouble(),
      lastHeadCircumferenceCm: (json['last_head_circumference_cm'] as num?)
          ?.toDouble(),
      scheduledService: json['scheduled_service'] as String?,
      scheduledImmunization: json['scheduled_immunization'] as String?,
      estimatedWait: json['estimated_wait'] as String?,
      arrivalTime: json['arrival_time'] as String?,
      resultSummary: json['result_summary'] as String?,
      kmsStatus: json['kms_status'] != null
          ? GrowthStatus.fromJson(json['kms_status'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'child_id': childId,
      'child_name': childName,
      'child_gender': childGender.jsonValue,
      'child_age_months': childAgeMonths,
      'mother_name': motherName,
      'queue_number': queueNumber,
      'status': status.jsonValue,
      'child_nik_masked': childNikMasked,
      'last_weight_kg': lastWeightKg,
      'last_length_cm': lastLengthCm,
      'last_head_circumference_cm': lastHeadCircumferenceCm,
      'scheduled_service': scheduledService,
      'scheduled_immunization': scheduledImmunization,
      'estimated_wait': estimatedWait,
      'arrival_time': arrivalTime,
      'result_summary': resultSummary,
      'kms_status': kmsStatus?.jsonValue,
    };
  }
}

import 'enums.dart';

/// Entity jadwal sesi pelayanan Posyandu (`PosyanduSession`).
class PosyanduSession {
  const PosyanduSession({
    required this.id,
    required this.posyanduId,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.services,
    required this.status,
    required this.targetCount,
    required this.attendedCount,
    required this.registeredParentCount,
    this.autoReminderEnabled = true,
    this.onDutyCadres = 'Bidan Siti & Kader Nita',
    this.bannerTitle = 'Sesi Pagi Posyandu',
  });

  final String id;
  final String posyanduId;
  final String title;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String location;
  final List<String> services;
  final SessionStatus status;
  final int targetCount;
  final int attendedCount;
  final int registeredParentCount;
  final bool autoReminderEnabled;
  final String onDutyCadres;
  final String bannerTitle;

  String get timeRangeLabel => '$startTime - $endTime WIB';
  String get servicesJoined => services.join(', ');

  double get attendanceRatio {
    if (targetCount <= 0) return 0;
    return (attendedCount / targetCount).clamp(0.0, 1.0);
  }

  int get attendancePercent => (attendanceRatio * 100).round();

  PosyanduSession copyWith({
    String? id,
    String? posyanduId,
    String? title,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? location,
    List<String>? services,
    SessionStatus? status,
    int? targetCount,
    int? attendedCount,
    int? registeredParentCount,
    bool? autoReminderEnabled,
    String? onDutyCadres,
    String? bannerTitle,
  }) {
    return PosyanduSession(
      id: id ?? this.id,
      posyanduId: posyanduId ?? this.posyanduId,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      services: services ?? this.services,
      status: status ?? this.status,
      targetCount: targetCount ?? this.targetCount,
      attendedCount: attendedCount ?? this.attendedCount,
      registeredParentCount:
          registeredParentCount ?? this.registeredParentCount,
      autoReminderEnabled: autoReminderEnabled ?? this.autoReminderEnabled,
      onDutyCadres: onDutyCadres ?? this.onDutyCadres,
      bannerTitle: bannerTitle ?? this.bannerTitle,
    );
  }

  factory PosyanduSession.fromJson(Map<String, dynamic> json) {
    return PosyanduSession(
      id: json['id'] as String,
      posyanduId: json['posyandu_id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      location: json['location'] as String,
      services: (json['services'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      status: SessionStatus.fromJson(json['status'] as String),
      targetCount: json['target_count'] as int,
      attendedCount: json['attended_count'] as int,
      registeredParentCount: json['registered_parent_count'] as int,
      autoReminderEnabled: (json['auto_reminder_enabled'] as bool?) ?? true,
      onDutyCadres:
          (json['on_duty_cadres'] as String?) ?? 'Bidan Siti & Kader Nita',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'posyandu_id': posyanduId,
      'title': title,
      'date': date.toIso8601String(),
      'start_time': startTime,
      'end_time': endTime,
      'location': location,
      'services': services,
      'status': status.jsonValue,
      'target_count': targetCount,
      'attended_count': attendedCount,
      'registered_parent_count': registeredParentCount,
      'auto_reminder_enabled': autoReminderEnabled,
      'on_duty_cadres': onDutyCadres,
    };
  }
}

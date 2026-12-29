import 'enums.dart';

/// Ringkasan kinerja bulanan Kader pada Layar #10 (`CadreMonthlySummary`).
class CadreMonthlySummary {
  const CadreMonthlySummary({
    required this.examinedCount,
    required this.sessionsDone,
    required this.syncPercent,
  });

  final int examinedCount;
  final int sessionsDone;
  final int syncPercent;

  factory CadreMonthlySummary.fromJson(Map<String, dynamic> json) {
    return CadreMonthlySummary(
      examinedCount: json['examined_count'] as int,
      sessionsDone: json['sessions_done'] as int,
      syncPercent: json['sync_percent'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'examined_count': examinedCount,
      'sessions_done': sessionsDone,
      'sync_percent': syncPercent,
    };
  }
}

/// Ringkasan rekapitulasi pemeriksaan bulanan pada Layar #9 (`HistorySummary`).
class HistorySummary {
  const HistorySummary({
    required this.totalExamined,
    required this.normalCount,
    required this.monitoringCount,
    required this.vaccineCount,
    required this.month,
  });

  final int totalExamined;
  final int normalCount;
  final int monitoringCount;
  final int vaccineCount;
  final String month;

  HistorySummary copyWith({
    int? totalExamined,
    int? normalCount,
    int? monitoringCount,
    int? vaccineCount,
    String? month,
  }) {
    return HistorySummary(
      totalExamined: totalExamined ?? this.totalExamined,
      normalCount: normalCount ?? this.normalCount,
      monitoringCount: monitoringCount ?? this.monitoringCount,
      vaccineCount: vaccineCount ?? this.vaccineCount,
      month: month ?? this.month,
    );
  }

  factory HistorySummary.fromJson(Map<String, dynamic> json) {
    return HistorySummary(
      totalExamined: json['total_examined'] as int,
      normalCount: json['normal_count'] as int,
      monitoringCount: json['monitoring_count'] as int,
      vaccineCount: json['vaccine_count'] as int,
      month: json['month'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_examined': totalExamined,
      'normal_count': normalCount,
      'monitoring_count': monitoringCount,
      'vaccine_count': vaccineCount,
      'month': month,
    };
  }
}

/// Status sinkronisasi e-PPGBM Kementerian Kesehatan (`SyncStatus`).
class SyncStatus {
  const SyncStatus({
    required this.lastSyncedAt,
    required this.state,
    this.syncTimeLabel = 'Hari ini, 11:42 WIB (Otomatis)',
  });

  final DateTime lastSyncedAt;
  final SyncState state;
  final String syncTimeLabel;

  SyncStatus copyWith({
    DateTime? lastSyncedAt,
    SyncState? state,
    String? syncTimeLabel,
  }) {
    return SyncStatus(
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      state: state ?? this.state,
      syncTimeLabel: syncTimeLabel ?? this.syncTimeLabel,
    );
  }

  factory SyncStatus.fromJson(Map<String, dynamic> json) {
    return SyncStatus(
      lastSyncedAt: DateTime.parse(json['last_synced_at'] as String),
      state: SyncState.fromJson(json['state'] as String),
      syncTimeLabel: (json['sync_time_label'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'last_synced_at': lastSyncedAt.toIso8601String(),
      'state': state.jsonValue,
      'sync_time_label': syncTimeLabel,
    };
  }
}

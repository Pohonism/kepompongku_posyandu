import 'package:intl/intl.dart';

import '../../shared/models/app_user.dart';
import '../../shared/models/child.dart';
import '../../shared/models/enums.dart';
import '../../shared/models/examination.dart';
import '../../shared/models/immunization_record.dart';
import '../../shared/models/posyandu.dart';
import '../../shared/models/posyandu_session.dart';
import '../../shared/models/queue_entry.dart';

/// Utilitas pemetaan baris PostgreSQL/Views Supabase ke model domain Flutter.
abstract final class SupabaseMappers {
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static bool isUuid(String? raw) =>
      raw != null && _uuidRegex.hasMatch(raw.trim());

  static String? maskNik(String? nik) {
    final clean = nik?.trim();
    if (clean == null || clean.isEmpty) return null;
    if (clean.length < 10) return clean;
    return '${clean.substring(0, 6)}••••••${clean.substring(clean.length - 4)}';
  }

  static String normalizePhone(String raw) {
    final digits = raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+62')) return '0${digits.substring(3)}';
    if (digits.startsWith('62')) return '0${digits.substring(2)}';
    if (digits.startsWith('8')) return '0$digits';
    return digits;
  }

  static Gender mapGender(String? dbGender) {
    return dbGender == 'P' || dbGender == 'female'
        ? Gender.female
        : Gender.male;
  }

  static String toDbGender(Gender gender) =>
      gender == Gender.female ? 'P' : 'L';

  static GrowthStatus mapGrowthStatus(String? dbKms, [String? dbGizi]) {
    if (dbKms == 'bawah_garis_merah' || dbGizi == 'gizi_buruk') {
      return GrowthStatus.perluPerhatian;
    }
    if (dbKms == 'garis_kuning' ||
        dbKms == 'atas_garis_kuning' ||
        dbGizi == 'pantauan_gizi' ||
        dbGizi == 'gizi_kurang') {
      return GrowthStatus.garisKuning;
    }
    return GrowthStatus.garisHijau;
  }

  static String toDbKmsStatus(GrowthStatus status) {
    return switch (status) {
      GrowthStatus.garisHijau => 'garis_hijau',
      GrowthStatus.garisKuning => 'garis_kuning',
      GrowthStatus.perluPerhatian => 'bawah_garis_merah',
    };
  }

  static AppUser mapProfile(Map<String, dynamic> row) {
    final rawRole = (row['role'] as String?) ?? 'orang_tua';
    final role = (rawRole == 'kader' || rawRole == 'admin_puskesmas')
        ? UserRole.cadre
        : UserRole.parent;

    return AppUser(
      id: row['id'] as String,
      role: role,
      fullName: (row['nama_lengkap'] as String?) ?? 'Pengguna KepompongKu',
      phone: (row['no_whatsapp'] as String?) ?? '',
      cadreCode: row['id_kader'] as String?,
      nik: row['nik'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      posyanduId: row['active_posyandu_id'] as String?,
      isSipVerified: (row['is_sip_verified'] as bool?) ?? false,
    );
  }

  static Posyandu mapPosyandu(Map<String, dynamic> row) {
    final rawRw = ((row['rw'] as String?) ?? '05').trim();
    final formattedRw =
        rawRw.toUpperCase().startsWith('RW') ? rawRw : 'RW $rawRw';

    String midwife = 'Bidan Siti Fatimah, Amd.Keb';
    final pembina = row['pembina'];
    if (pembina is Map<String, dynamic> && pembina['nama_lengkap'] is String) {
      midwife = pembina['nama_lengkap'] as String;
    }

    return Posyandu(
      id: row['id'] as String,
      name: (row['nama'] as String?) ?? 'Posyandu Balita Melati 03',
      address: (row['alamat_lokasi'] as String?) ?? '',
      rw: formattedRw,
      kelurahan: (row['kelurahan'] as String?) ?? '',
      assignedMidwifeName: midwife,
    );
  }

  static Child mapChild({
    required Map<String, dynamic> row,
    String motherName = '',
    String posyanduName = 'Posyandu Melati',
    List<Map<String, dynamic>> latestExams = const [],
  }) {
    final birthRaw =
        (row['tanggal_lahir'] as String?) ?? (row['estimasi_hpl'] as String?);
    final birthDate = birthRaw != null ? DateTime.parse(birthRaw) : DateTime.now();

    final latest = latestExams.isNotEmpty ? latestExams.first : null;
    final previous = latestExams.length > 1 ? latestExams[1] : null;

    final lastBb = (latest?['berat_badan_kg'] as num?)?.toDouble();
    final deltaBb = (latest?['perubahan_bb_kg'] as num?)?.toDouble();
    final prevBb = (previous?['berat_badan_kg'] as num?)?.toDouble() ??
        (lastBb != null && deltaBb != null
            ? double.parse((lastBb - deltaBb).toStringAsFixed(2))
            : null);

    final lastTb = (latest?['tinggi_badan_cm'] as num?)?.toDouble();
    final deltaTb = (latest?['perubahan_tb_cm'] as num?)?.toDouble();
    final prevTb = (previous?['tinggi_badan_cm'] as num?)?.toDouble() ??
        (lastTb != null && deltaTb != null
            ? double.parse((lastTb - deltaTb).toStringAsFixed(2))
            : null);

    final kms = mapGrowthStatus(
      latest?['status_kms'] as String?,
      latest?['status_gizi'] as String?,
    );

    return Child(
      id: row['id'] as String,
      parentId: row['parent_id'] as String,
      motherName: motherName,
      fullName: (row['nama_lengkap'] as String?) ?? '',
      birthDate: birthDate,
      gender: mapGender(row['jenis_kelamin'] as String?),
      nik: row['nik'] as String?,
      photoUrl: row['avatar_url'] as String?,
      lastWeightKg: lastBb ?? (row['berat_lahir_kg'] as num?)?.toDouble(),
      prevWeightKg: prevBb,
      lastHeightCm: lastTb ?? (row['panjang_lahir_cm'] as num?)?.toDouble(),
      prevHeightCm: prevTb,
      lastHeadCircumferenceCm:
          (latest?['lingkar_kepala_cm'] as num?)?.toDouble(),
      prevHeadCircumferenceCm:
          (previous?['lingkar_kepala_cm'] as num?)?.toDouble(),
      lastUpperArmCircumferenceCm: (latest?['lila_cm'] as num?)?.toDouble(),
      lastExaminedAt: latest?['tanggal_periksa'] != null
          ? DateTime.parse(latest!['tanggal_periksa'] as String)
          : null,
      lastExaminedPosyandu: posyanduName,
      kmsStatus: kms,
    );
  }

  static String _trimTime(String? rawTime, String fallback) {
    if (rawTime == null || rawTime.isEmpty) return fallback;
    final parts = rawTime.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return rawTime;
  }

  static PosyanduSession mapSessionView(Map<String, dynamic> row) {
    final dbStatus = (row['status_sesi'] as String?) ?? 'terjadwal';
    final status = switch (dbStatus) {
      'berlangsung' => SessionStatus.active,
      'selesai' => SessionStatus.finished,
      _ => SessionStatus.upcoming,
    };

    final rawServices = (row['layanan_terjadwal'] as String?) ?? '';
    final services = rawServices
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final duty = ((row['kader_bertugas'] as String?) ?? '').trim();
    final totalRegistered = (row['total_terdaftar'] as num?)?.toInt() ?? 0;
    final totalHadir = (row['total_hadir'] as num?)?.toInt() ?? 0;

    return PosyanduSession(
      id: (row['session_id'] ?? row['id']) as String,
      posyanduId: row['posyandu_id'] as String,
      title: (row['judul_sesi'] as String?) ?? 'Sesi Posyandu',
      date: DateTime.parse(row['tanggal_pelaksanaan'] as String),
      startTime: _trimTime(row['waktu_mulai'] as String?, '08:30'),
      endTime: _trimTime(row['waktu_selesai'] as String?, '11:30'),
      location: (row['lokasi_detail'] as String?) ?? '',
      services: services.isEmpty ? const ['Penimbangan rutin'] : services,
      status: status,
      targetCount: (row['target_sasaran'] as num?)?.toInt() ?? 35,
      attendedCount: totalHadir > 0 ? totalHadir : totalRegistered,
      registeredParentCount: totalRegistered,
      autoReminderEnabled: (row['pengingat_otomatis_h2'] as bool?) ?? true,
      onDutyCadres: duty.isEmpty ? 'Bidan Siti & Kader Nita' : duty,
      bannerTitle: (row['judul_sesi'] as String?) ?? 'Sesi Pagi Posyandu',
    );
  }

  static QueueEntry mapQueueView(Map<String, dynamic> row) {
    final dbStatus = (row['status_antrean'] as String?) ?? 'menunggu';
    final status = switch (dbStatus) {
      'diperiksa' => QueueStatus.diperiksa,
      'selesai' => QueueStatus.selesai,
      _ => QueueStatus.menunggu,
    };

    String? arrivalLabel;
    if (row['waktu_kedatangan'] != null) {
      final dt = DateTime.parse(row['waktu_kedatangan'] as String).toLocal();
      arrivalLabel = '${DateFormat('HH:mm').format(dt)} WIB';
    }

    String? waitLabel;
    final waitMin = (row['estimasi_tunggu_menit'] as num?)?.toInt();
    if (status == QueueStatus.menunggu && waitMin != null) {
      waitLabel = '$waitMin-${waitMin + 5} mnt';
    }

    final bbToday = (row['bb_hari_ini_kg'] as num?)?.toDouble();
    final tbToday = (row['tb_hari_ini_cm'] as num?)?.toDouble();
    final summary = (status == QueueStatus.selesai && bbToday != null)
        ? 'BB ${bbToday.toStringAsFixed(1)} kg'
              '${tbToday != null ? ' • TB ${tbToday.toStringAsFixed(0)} cm' : ''}'
        : null;

    return QueueEntry(
      id: (row['queue_id'] ?? row['id']) as String,
      sessionId: row['session_id'] as String,
      childId: row['child_id'] as String,
      childName: (row['nama_balita'] as String?) ?? '',
      childGender: mapGender(row['jenis_kelamin'] as String?),
      childAgeMonths: (row['usia_bulan'] as num?)?.toInt() ?? 0,
      motherName: (row['nama_orang_tua'] as String?) ?? '',
      queueNumber: (row['nomor_antrean'] as num?)?.toInt() ?? 1,
      status: status,
      childNikMasked: maskNik(row['nik_balita'] as String?),
      lastWeightKg: (row['bb_sebelumnya_kg'] as num?)?.toDouble(),
      lastLengthCm: (row['tb_sebelumnya_cm'] as num?)?.toDouble(),
      scheduledService: row['layanan_direncanakan'] as String?,
      scheduledImmunization: row['jadwal_imunisasi_berikutnya'] as String?,
      estimatedWait: waitLabel,
      arrivalTime: arrivalLabel,
      resultSummary: summary,
      kmsStatus: row['status_kms_hari_ini'] != null
          ? mapGrowthStatus(
              row['status_kms_hari_ini'] as String?,
              row['status_gizi_hari_ini'] as String?,
            )
          : null,
    );
  }

  static Examination mapExaminationView(Map<String, dynamic> row) {
    final bb = (row['berat_badan_kg'] as num?)?.toDouble() ?? 0.0;
    final deltaBb = (row['perubahan_bb_kg'] as num?)?.toDouble();
    final prevBb = deltaBb != null
        ? double.parse((bb - deltaBb).toStringAsFixed(2))
        : null;

    final tb = (row['tinggi_badan_cm'] as num?)?.toDouble() ?? 0.0;
    final deltaTb = (row['perubahan_tb_cm'] as num?)?.toDouble();
    final prevTb = deltaTb != null
        ? double.parse((tb - deltaTb).toStringAsFixed(2))
        : null;

    final supplements = <Supplement>[
      if (row['vitamin_a_diberikan'] == true) Supplement.vitaminA,
      if (row['obat_cacing_diberikan'] == true) Supplement.obatCacing,
    ];

    final examiner = (row['nama_pemeriksa'] as String?)?.trim();
    final dateStr = (row['tanggal_periksa'] as String?) ??
        DateTime.now().toIso8601String();
    final parsedDate = DateTime.parse(dateStr);

    return Examination(
      id: (row['examination_id'] ?? row['id']) as String,
      childId: row['child_id'] as String,
      childName: (row['nama_balita'] as String?) ?? '',
      childAgeMonths: (row['usia_bulan'] as num?)?.toInt() ?? 0,
      motherName: (row['nama_ibu'] as String?) ?? '',
      childNikMasked: (row['nik_balita_masked'] as String?) ??
          maskNik(row['nik_balita'] as String?),
      sessionId: (row['session_id'] as String?) ?? '',
      sessionDate: parsedDate,
      queueEntryId: (row['queue_id'] as String?) ?? '',
      weightKg: bb,
      prevWeightKg: prevBb,
      heightCm: tb,
      prevHeightCm: prevTb,
      headCircumferenceCm: (row['lingkar_kepala_cm'] as num?)?.toDouble() ?? 0,
      upperArmCircumferenceCm: (row['lila_cm'] as num?)?.toDouble() ?? 0,
      immunizationGiven: row['nama_imunisasi'] as String?,
      supplements: supplements,
      cadreNotes: (row['catatan_kader'] as String?) ?? '',
      recommendationNote: row['rekomendasi_rujukan'] as String?,
      kmsStatus: mapGrowthStatus(
        row['status_kms'] as String?,
        row['status_gizi'] as String?,
      ),
      lkStatus: row['status_lingkar_kepala'] != null
          ? HeadCircumferenceStatus.fromJson(
              row['status_lingkar_kepala'] as String,
            )
          : HeadCircumferenceStatus.normosefal,
      lilaStatus: row['status_lila'] != null
          ? LilaStatus.fromJson(row['status_lila'] as String)
          : LilaStatus.pitaHijau,
      examinedBy: examiner != null && examiner.isNotEmpty
          ? [examiner]
          : const ['Bidan Siti', 'Kader Nita'],
      isDraft: row['status_pemeriksaan'] == 'draft',
      createdAt: parsedDate,
    );
  }

  static ImmunizationRecord mapImmunizationRow(
    Map<String, dynamic> row, {
    required String childId,
  }) {
    final vt = (row['vaccine_types'] as Map<String, dynamic>?) ?? row;
    final dbStatus = (row['status_imunisasi'] as String?) ?? 'belum';
    final doneRaw = row['tanggal_diberikan'] as String?;
    final doneDate = doneRaw != null ? DateTime.parse(doneRaw) : null;

    final status = switch (dbStatus) {
      'selesai' => ImmunizationStatus.selesai,
      'terjadwal' => ImmunizationStatus.bulanIni,
      _ => ImmunizationStatus.mendatang,
    };

    String badgeText;
    if (status == ImmunizationStatus.selesai) {
      badgeText = doneDate != null
          ? DateFormat('dd MMM yyyy', 'id_ID').format(doneDate)
          : 'Lengkap';
    } else if (status == ImmunizationStatus.bulanIni) {
      badgeText = 'Bulan Ini';
    } else {
      badgeText = 'Mendatang';
    }

    final labelUsia = (vt['label_usia'] as String?) ??
        'Usia ${(vt['usia_rekomendasi_bulan'] as num?)?.toInt() ?? 0} Bulan';
    final manfaat = (vt['deskripsi_manfaat'] as String?) ?? '';
    final desc = manfaat.isNotEmpty ? '$labelUsia • $manfaat' : labelUsia;

    return ImmunizationRecord(
      id: (row['id'] ?? row['immunization_id']) as String,
      childId: childId,
      name: (vt['nama'] as String?) ?? '',
      description: desc,
      recommendedAgeMonths:
          (vt['usia_rekomendasi_bulan'] as num?)?.toInt() ?? 0,
      doneDate: doneDate,
      badgeText: badgeText,
      upcomingScheduleNote: 'Jadwal: $labelUsia',
      status: status,
    );
  }
}

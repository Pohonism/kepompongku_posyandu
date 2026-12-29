import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/child.dart';
import '../models/enums.dart';
import '../models/examination.dart';
import '../models/growth_models.dart';
import '../models/immunization_record.dart';
import '../models/posyandu.dart';
import '../models/posyandu_session.dart';
import '../models/queue_entry.dart';
import '../models/summary_models.dart';

/// Satu sumber data dummy terpusat (`MockDataStore`) untuk seluruh 11 layar.
///
/// Kredensial login mock (hanya didokumentasikan di komentar kode, BUKAN di UI):
/// - Orang Tua : `081234567890` / `rahasia123`
/// - Kader     : NIK `3204125508900012` / `kader123`
class MockDataStore {
  MockDataStore() {
    _seedInitialData();
  }

  static const String defaultPosyanduId = 'psy-melati-03';
  static const String todaySessionId = 'ses-2024-05-16';
  static const String rayyanChildId = 'child-rayyan-01';
  static const String aisyahHumairaChildId = 'child-aisyah-02';

  final List<Posyandu> posyanduList = [];
  final List<AppUser> users = [];
  final Map<String, String> userPasswords = {};
  final Map<String, bool> parentWhatsappReminderPrefs = {};
  final Map<String, bool> cadreSessionNotificationPrefs = {};

  final List<Child> children = [];
  final Map<String, List<GrowthPoint>> weightHistoryByChild = {};
  final Map<String, List<GrowthPoint>> heightHistoryByChild = {};
  final Map<Gender, List<WhoBandPoint>> whoWeightBands = {};
  final Map<Gender, List<WhoBandPoint>> whoHeightBands = {};
  final Map<String, List<ImmunizationRecord>> immunizationsByChild = {};

  final List<PosyanduSession> sessions = [];
  final List<QueueEntry> queueEntries = [];
  final Map<String, Examination> draftExaminationsByQueueId = {};
  final List<Examination> examinations = [];

  HistorySummary mayHistorySummary = const HistorySummary(
    totalExamined: 142,
    normalCount: 128,
    monitoringCount: 14,
    vaccineCount: 45,
    month: 'Bulan Mei 2024',
  );

  CadreMonthlySummary cadreMonthlySummary = const CadreMonthlySummary(
    examinedCount: 142,
    sessionsDone: 2,
    syncPercent: 100,
  );

  static const List<String> sessionVaccineOptions = [
    'Campak Rubella Lanjutan (Usia 24 Bln)',
    'DPT-HB-Hib Lanjutan (18-24 Bln)',
    'PCV 3',
    'Tidak Ada Imunisasi Hari Ini',
  ];

  final StreamController<List<QueueEntry>> _queueStreamController =
      StreamController<List<QueueEntry>>.broadcast();

  Stream<List<QueueEntry>> watchQueueForSession(String sessionId) async* {
    yield queueEntries.where((e) => e.sessionId == sessionId).toList();
    yield* _queueStreamController.stream.map(
      (all) => all.where((e) => e.sessionId == sessionId).toList(),
    );
  }

  /// Nomor antrean berikutnya **per sesi** (ERD: KUNJUNGAN.no_antrean unik per JADWAL_POSYANDU).
  int nextQueueNumber(String sessionId) {
    var highest = 0;
    for (final entry in queueEntries) {
      if (entry.sessionId == sessionId && entry.queueNumber > highest) {
        highest = entry.queueNumber;
      }
    }
    return highest + 1;
  }

  /// ID antrean unik lintas sesi.
  String nextQueueEntryId(String sessionId, int queueNumber) =>
      'q-$sessionId-$queueNumber';

  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Mencatat imunisasi yang diberikan pada pemeriksaan final ke rekam/timeline
  /// imunisasi anak (ERD: PEMBERIAN_IMUNISASI -> MASTER_IMUNISASI), lalu
  /// memajukan jadwal berikutnya menjadi `bulanIni`.
  void recordImmunizationGiven({
    required String childId,
    required String? immunizationGiven,
    required DateTime date,
  }) {
    final given = immunizationGiven?.trim().toLowerCase() ?? '';
    if (given.isEmpty || given.startsWith('tidak ada')) return;

    final records = List<ImmunizationRecord>.from(
      immunizationsByChild[childId] ?? const [],
    );
    final idx = records.indexWhere(
      (r) =>
          r.status != ImmunizationStatus.selesai &&
          given.contains(r.name.toLowerCase()),
    );
    if (idx == -1) return;

    final r = records[idx];
    records[idx] = ImmunizationRecord(
      id: r.id,
      childId: r.childId,
      name: r.name,
      description: r.description,
      recommendedAgeMonths: r.recommendedAgeMonths,
      doneDate: date,
      badgeText: '${date.day} ${_shortMonths[date.month - 1]} ${date.year}',
      status: ImmunizationStatus.selesai,
    );

    final hasCurrent = records.any((e) => e.status == ImmunizationStatus.bulanIni);
    if (!hasCurrent) {
      final next = records.indexWhere((e) => e.status == ImmunizationStatus.mendatang);
      if (next != -1) {
        final n = records[next];
        records[next] = ImmunizationRecord(
          id: n.id,
          childId: n.childId,
          name: n.name,
          description: n.description,
          recommendedAgeMonths: n.recommendedAgeMonths,
          badgeText: 'Bulan Ini',
          upcomingScheduleNote: n.upcomingScheduleNote,
          status: ImmunizationStatus.bulanIni,
        );
      }
    }
    immunizationsByChild[childId] = records;
  }

  void notifyQueueChanged() {
    if (!_queueStreamController.isClosed) {
      _queueStreamController.add(List<QueueEntry>.unmodifiable(queueEntries));
    }
  }

  void dispose() {
    _queueStreamController.close();
  }

  void _seedInitialData() {
    // 1. Posyandu Units
    posyanduList.addAll(const [
      Posyandu(
        id: 'psy-melati-03',
        name: 'Posyandu Balita Melati 03',
        address: 'Balai Warga RW 05, Kel. Mekarwangi',
        rw: 'RW 05',
        kelurahan: 'Mekarwangi',
        assignedMidwifeName: 'Bidan Siti Fatimah, Amd.Keb',
      ),
      Posyandu(
        id: 'psy-mawar-01',
        name: 'Posyandu Balita Mawar 01',
        address: 'Aula Warga RW 01, Kel. Mekarwangi',
        rw: 'RW 01',
        kelurahan: 'Mekarwangi',
        assignedMidwifeName: 'Bidan Rina Kartika, Amd.Keb',
      ),
      Posyandu(
        id: 'psy-poskesdes',
        name: 'Poskesdes Mekarwangi',
        address: 'Jl. Desa Mekarwangi No. 12, RW 03',
        rw: 'RW 03',
        kelurahan: 'Mekarwangi',
        assignedMidwifeName: 'Bidan Siti Aminah, S.Tr.Keb',
      ),
    ]);

    // 2. Users (Parent & Cadre)
    const parentNurul = AppUser(
      id: 'usr-parent-01',
      role: UserRole.parent,
      fullName: 'Ibu Nurul Aini',
      phone: '081234567890',
      posyanduId: defaultPosyanduId,
    );

    const cadreSiti = AppUser(
      id: 'usr-cadre-01',
      role: UserRole.cadre,
      fullName: 'Bidan Siti Aminah',
      phone: '081322004412',
      cadreCode: 'KDR-3204-0012',
      nik: '3204125508900012',
      posyanduId: defaultPosyanduId,
      isSipVerified: true,
    );

    users.addAll([parentNurul, cadreSiti]);
    userPasswords[parentNurul.id] = 'rahasia123';
    userPasswords[cadreSiti.id] = 'kader123';
    parentWhatsappReminderPrefs[parentNurul.id] = true;
    cadreSessionNotificationPrefs[cadreSiti.id] = true;

    // 3. Children (Minimal 2 anak untuk akun Ibu Nurul agar dropdown ganti anak bekerja)
    children.addAll([
      Child(
        id: rayyanChildId,
        parentId: parentNurul.id,
        motherName: 'Nurul Aini',
        fullName: 'Rayyan Al-Fatih',
        birthDate: DateTime(2022, 5, 14), // 24 Bulan pada Mei 2024
        gender: Gender.male,
        nik: '3204121405220021',
        lastWeightKg: 12.4,
        prevWeightKg: 12.1,
        lastHeightCm: 88.5,
        prevHeightCm: 87.5,
        lastHeadCircumferenceCm: 48.2,
        prevHeadCircumferenceCm: 47.8,
        lastUpperArmCircumferenceCm: 15.0,
        lastExaminedAt: DateTime(2024, 5, 12),
        lastExaminedPosyandu: 'Posyandu Melati',
        kmsStatus: GrowthStatus.garisHijau,
        growthAffirmationTitle: 'Pertumbuhan Rayyan Berada di Jalur Emas',
        growthAffirmationBody: 'Kenaikan berat badan konsisten mengikuti kurva hijau standar WHO. Dekapan nutrisi dan ASI Ibu bekerja dengan sangat baik.',
      ),
      Child(
        id: aisyahHumairaChildId,
        parentId: parentNurul.id,
        motherName: 'Nurul Aini',
        fullName: 'Aisyah Humaira',
        birthDate: DateTime(2023, 11, 10), // 6 Bulan pada Mei 2024
        gender: Gender.female,
        nik: '3204121011230038',
        lastWeightKg: 7.4,
        prevWeightKg: 6.9,
        lastHeightCm: 65.8,
        prevHeightCm: 63.8,
        lastHeadCircumferenceCm: 42.4,
        prevHeadCircumferenceCm: 41.6,
        lastUpperArmCircumferenceCm: 14.1,
        lastExaminedAt: DateTime(2024, 5, 12),
        lastExaminedPosyandu: 'Posyandu Melati',
        kmsStatus: GrowthStatus.garisHijau,
        growthAffirmationTitle: 'Tumbuh Kembang Aisyah Sangat Optimal',
        growthAffirmationBody: 'Pertumbuhan usia 6 bulan berada tepat di pita hijau WHO. Siap memulai MPASI bergizi seimbang bersama ASI.',
      ),
    ]);

    // 4. WHO Normal Bands & Growth Histories (0 - 24 Bulan)
    whoWeightBands[Gender.male] = const [
      WhoBandPoint(ageMonths: 0, min: 2.5, max: 4.4),
      WhoBandPoint(ageMonths: 6, min: 6.4, max: 9.8),
      WhoBandPoint(ageMonths: 12, min: 7.7, max: 12.0),
      WhoBandPoint(ageMonths: 18, min: 8.8, max: 13.7),
      WhoBandPoint(ageMonths: 24, min: 9.7, max: 15.3),
    ];
    whoWeightBands[Gender.female] = const [
      WhoBandPoint(ageMonths: 0, min: 2.4, max: 4.2),
      WhoBandPoint(ageMonths: 6, min: 5.7, max: 9.3),
      WhoBandPoint(ageMonths: 12, min: 7.0, max: 11.5),
      WhoBandPoint(ageMonths: 18, min: 8.1, max: 13.2),
      WhoBandPoint(ageMonths: 24, min: 9.0, max: 14.8),
    ];
    whoHeightBands[Gender.male] = const [
      WhoBandPoint(ageMonths: 0, min: 46.1, max: 53.7),
      WhoBandPoint(ageMonths: 6, min: 63.3, max: 71.9),
      WhoBandPoint(ageMonths: 12, min: 71.0, max: 80.5),
      WhoBandPoint(ageMonths: 18, min: 76.9, max: 87.7),
      WhoBandPoint(ageMonths: 24, min: 81.7, max: 93.9),
    ];
    whoHeightBands[Gender.female] = const [
      WhoBandPoint(ageMonths: 0, min: 45.4, max: 52.9),
      WhoBandPoint(ageMonths: 6, min: 61.2, max: 70.3),
      WhoBandPoint(ageMonths: 12, min: 68.9, max: 79.2),
      WhoBandPoint(ageMonths: 18, min: 74.9, max: 86.5),
      WhoBandPoint(ageMonths: 24, min: 80.0, max: 92.9),
    ];

    weightHistoryByChild[rayyanChildId] = const [
      GrowthPoint(ageMonths: 0, value: 3.3),
      GrowthPoint(ageMonths: 6, value: 7.9),
      GrowthPoint(ageMonths: 12, value: 9.9),
      GrowthPoint(ageMonths: 18, value: 11.3),
      GrowthPoint(ageMonths: 24, value: 12.4),
    ];
    heightHistoryByChild[rayyanChildId] = const [
      GrowthPoint(ageMonths: 0, value: 49.8),
      GrowthPoint(ageMonths: 6, value: 67.6),
      GrowthPoint(ageMonths: 12, value: 76.0),
      GrowthPoint(ageMonths: 18, value: 82.6),
      GrowthPoint(ageMonths: 24, value: 88.5),
    ];

    weightHistoryByChild[aisyahHumairaChildId] = const [
      GrowthPoint(ageMonths: 0, value: 3.1),
      GrowthPoint(ageMonths: 2, value: 5.1),
      GrowthPoint(ageMonths: 4, value: 6.4),
      GrowthPoint(ageMonths: 6, value: 7.4),
    ];
    heightHistoryByChild[aisyahHumairaChildId] = const [
      GrowthPoint(ageMonths: 0, value: 49.0),
      GrowthPoint(ageMonths: 2, value: 57.1),
      GrowthPoint(ageMonths: 4, value: 62.0),
      GrowthPoint(ageMonths: 6, value: 65.8),
    ];

    // 5. Immunization Timeline ("5 dari 6 Terpenuhi" untuk Rayyan)
    immunizationsByChild[rayyanChildId] = [
      ImmunizationRecord(
        id: 'imm-rayyan-1',
        childId: rayyanChildId,
        name: 'Hepatitis B (HB-0)',
        description: 'Usia 0 Bulan • Dosis Pertama',
        recommendedAgeMonths: 0,
        doneDate: DateTime(2022, 2, 12),
        badgeText: '12 Feb 2022',
        status: ImmunizationStatus.selesai,
      ),
      ImmunizationRecord(
        id: 'imm-rayyan-2',
        childId: rayyanChildId,
        name: 'BCG & Polio 1',
        description: 'Usia 1 Bulan • Perlindungan Paru',
        recommendedAgeMonths: 1,
        doneDate: DateTime(2022, 3, 15),
        badgeText: '15 Mar 2022',
        status: ImmunizationStatus.selesai,
      ),
      const ImmunizationRecord(
        id: 'imm-rayyan-3',
        childId: rayyanChildId,
        name: 'DPT-HB-Hib 1, 2, 3',
        description: 'Usia 2–4 Bulan • Polio Tetes 2,3,4',
        recommendedAgeMonths: 4,
        badgeText: 'Lengkap',
        status: ImmunizationStatus.selesai,
      ),
      ImmunizationRecord(
        id: 'imm-rayyan-4',
        childId: rayyanChildId,
        name: 'Campak / MR',
        description: 'Usia 9 Bulan • Perlindungan Campak',
        recommendedAgeMonths: 9,
        doneDate: DateTime(2022, 11, 18),
        badgeText: '18 Nov 2022',
        status: ImmunizationStatus.selesai,
      ),
      ImmunizationRecord(
        id: 'imm-rayyan-5',
        childId: rayyanChildId,
        name: 'DPT-HB-Hib Lanjutan',
        description: 'Usia 18 Bulan • Booster Balita',
        recommendedAgeMonths: 18,
        doneDate: DateTime(2023, 8, 20),
        badgeText: '20 Agu 2023',
        status: ImmunizationStatus.selesai,
      ),
      const ImmunizationRecord(
        id: 'imm-rayyan-6',
        childId: rayyanChildId,
        name: 'Campak Rubella Lanjutan',
        description: 'Usia 24 Bulan • Rekomendasi Posyandu',
        recommendedAgeMonths: 24,
        badgeText: 'Bulan Ini',
        upcomingScheduleNote: 'Jadwal: Usia 24 Bulan (Bulan Depan)',
        status: ImmunizationStatus.bulanIni,
      ),
    ];

    immunizationsByChild[aisyahHumairaChildId] = [
      ImmunizationRecord(
        id: 'imm-aisyah-1',
        childId: aisyahHumairaChildId,
        name: 'Hepatitis B (HB-0)',
        description: 'Usia 0 Bulan • Dosis Pertama',
        recommendedAgeMonths: 0,
        doneDate: DateTime(2023, 11, 10),
        badgeText: '10 Nov 2023',
        status: ImmunizationStatus.selesai,
      ),
      ImmunizationRecord(
        id: 'imm-aisyah-2',
        childId: aisyahHumairaChildId,
        name: 'BCG & Polio 1',
        description: 'Usia 1 Bulan • Perlindungan Paru',
        recommendedAgeMonths: 1,
        doneDate: DateTime(2023, 12, 14),
        badgeText: '14 Des 2023',
        status: ImmunizationStatus.selesai,
      ),
      ImmunizationRecord(
        id: 'imm-aisyah-3',
        childId: aisyahHumairaChildId,
        name: 'DPT-HB-Hib 1 & 2',
        description: 'Usia 2–3 Bulan • Polio Tetes 2 & 3',
        recommendedAgeMonths: 3,
        doneDate: DateTime(2024, 2, 15),
        badgeText: '15 Feb 2024',
        status: ImmunizationStatus.selesai,
      ),
      const ImmunizationRecord(
        id: 'imm-aisyah-4',
        childId: aisyahHumairaChildId,
        name: 'DPT-HB-Hib 3 & Polio 4',
        description: 'Usia 4–6 Bulan • Dosis Lengkap Dasar',
        recommendedAgeMonths: 6,
        badgeText: 'Bulan Ini',
        upcomingScheduleNote: 'Jadwal: Usia 6 Bulan (Sesi Berikutnya)',
        status: ImmunizationStatus.bulanIni,
      ),
      const ImmunizationRecord(
        id: 'imm-aisyah-5',
        childId: aisyahHumairaChildId,
        name: 'Campak / MR',
        description: 'Usia 9 Bulan • Perlindungan Campak',
        recommendedAgeMonths: 9,
        badgeText: 'Mendatang',
        status: ImmunizationStatus.mendatang,
      ),
      const ImmunizationRecord(
        id: 'imm-aisyah-6',
        childId: aisyahHumairaChildId,
        name: 'DPT-HB-Hib Lanjutan',
        description: 'Usia 18 Bulan • Booster Balita',
        recommendedAgeMonths: 18,
        badgeText: 'Mendatang',
        status: ImmunizationStatus.mendatang,
      ),
    ];

    // 6. Posyandu Sessions (April, Mei [Hari Ini & Mendatang], Juni 2024)
    sessions.addAll([
      PosyanduSession(
        id: 'ses-2024-04-18',
        posyanduId: defaultPosyanduId,
        title: 'Posyandu Balita Melati 03',
        date: DateTime(2024, 4, 18),
        startTime: '08:30',
        endTime: '11:30',
        location: 'Balai Warga RW 05, Mekarwangi',
        services: const ['Penimbangan rutin', 'Konseling ASI & MPASI'],
        status: SessionStatus.finished,
        targetCount: 32,
        attendedCount: 28,
        registeredParentCount: 28,
      ),
      PosyanduSession(
        id: todaySessionId,
        posyanduId: defaultPosyanduId,
        title: 'Posyandu Balita Melati 03',
        date: DateTime(2024, 5, 16),
        startTime: '08:30',
        endTime: '11:30',
        location: 'Balai Warga RW 05, Mekarwangi',
        services: const [
          'Penimbangan rutin',
          'Imunisasi DPT & Campak',
          'Pembagian PMT Puding Kelor',
        ],
        status: SessionStatus.active,
        targetCount: 35,
        attendedCount: 24,
        registeredParentCount: 24,
        onDutyCadres: 'Bidan Siti & Kader Nita',
      ),
      PosyanduSession(
        id: 'ses-2024-05-28',
        posyanduId: defaultPosyanduId,
        title: 'Posyandu Bayi Baru Lahir & Ibu Hamil',
        date: DateTime(2024, 5, 28),
        startTime: '09:00',
        endTime: '12:00',
        location: 'Poskesdes Mekarwangi',
        services: const [
          'Pemeriksaan kehamilan oleh Bidan Desa & Imunisasi HB-0',
        ],
        status: SessionStatus.upcoming,
        targetCount: 25,
        attendedCount: 0,
        registeredParentCount: 12,
      ),
      PosyanduSession(
        id: 'ses-2024-06-13',
        posyanduId: defaultPosyanduId,
        title: 'Posyandu Balita Melati 03 — Sesi Juni',
        date: DateTime(2024, 6, 13),
        startTime: '08:30',
        endTime: '11:30',
        location: 'Balai Warga RW 05, Mekarwangi',
        services: const [
          'Penimbangan rutin',
          'Imunisasi Dasar Lengkap',
          'Edukasi MPASI Protein Hewani',
        ],
        status: SessionStatus.upcoming,
        targetCount: 35,
        attendedCount: 0,
        registeredParentCount: 19,
      ),
    ]);

    // 7. Antrean Sesi Hari Ini: Total tepat 24 (Diperiksa 3, Menunggu 14, Selesai 7)
    // 4 Kartu utama ditempatkan paling atas agar persis sama dengan `screen.png`.
    queueEntries.addAll([
      const QueueEntry(
        id: 'q-14',
        sessionId: todaySessionId,
        childId: rayyanChildId,
        childName: 'Rayyan Al-Fatih',
        childGender: Gender.male,
        childAgeMonths: 24,
        childNikMasked: '320412••••••0021',
        motherName: 'Nurul Aini',
        queueNumber: 14,
        status: QueueStatus.diperiksa,
        lastWeightKg: 12.1,
        lastLengthCm: 87.5,
        lastHeadCircumferenceCm: 47.8,
        scheduledService: 'Vitamin A & Antropometri',
        scheduledImmunization: 'Campak Rubella Lanjutan (Usia 24 Bln)',
      ),
      const QueueEntry(
        id: 'q-15',
        sessionId: todaySessionId,
        childId: 'child-aisyah-putri',
        childName: 'Aisyah Putri Maharani',
        childGender: Gender.female,
        childAgeMonths: 12,
        motherName: 'Rina Wulandari',
        queueNumber: 15,
        status: QueueStatus.menunggu,
        lastWeightKg: 8.9,
        lastLengthCm: 73.5,
        lastHeadCircumferenceCm: 45.0,
        scheduledImmunization: 'Campak / MR',
        estimatedWait: 'Perkiraan: 10-15 mnt',
      ),
      const QueueEntry(
        id: 'q-16',
        sessionId: todaySessionId,
        childId: 'child-kenzo',
        childName: 'Kenzo Alvaro Pratama',
        childGender: Gender.male,
        childAgeMonths: 6,
        motherName: 'Maya Indah',
        queueNumber: 16,
        status: QueueStatus.menunggu,
        lastWeightKg: 7.4,
        lastLengthCm: 64.5,
        lastHeadCircumferenceCm: 43.0,
        scheduledImmunization: 'DPT-HB-Hib 3',
        arrivalTime: 'Kedatangan: 08:42 WIB',
      ),
      const QueueEntry(
        id: 'q-12',
        sessionId: todaySessionId,
        childId: 'child-zafira',
        childName: 'Zafira Nur Azzahra',
        childGender: Gender.female,
        childAgeMonths: 18,
        childNikMasked: '320412••••••0144',
        motherName: 'Dewi Sartika',
        queueNumber: 12,
        status: QueueStatus.selesai,
        lastWeightKg: 9.9,
        lastLengthCm: 79.5,
        lastHeadCircumferenceCm: 46.1,
        resultSummary: 'BB 10.2 kg • TB 81 cm',
        kmsStatus: GrowthStatus.garisHijau,
      ),

      // 2 entri tambahan berstatus `diperiksa` (total diperiksa = 3)
      const QueueEntry(
        id: 'q-13',
        sessionId: todaySessionId,
        childId: 'child-arka',
        childName: 'Arka Danendra',
        childGender: Gender.male,
        childAgeMonths: 12,
        motherName: 'Maya Lestari',
        queueNumber: 13,
        status: QueueStatus.diperiksa,
        lastWeightKg: 8.6,
        lastLengthCm: 73.2,
        lastHeadCircumferenceCm: 45.4,
        scheduledService: 'Evaluasi Gizi & Penimbangan',
      ),
      const QueueEntry(
        id: 'q-11',
        sessionId: todaySessionId,
        childId: 'child-nadia',
        childName: 'Nadia Khairunnisa',
        childGender: Gender.female,
        childAgeMonths: 9,
        motherName: 'Sari Rahmawati',
        queueNumber: 11,
        status: QueueStatus.diperiksa,
        lastWeightKg: 8.1,
        lastLengthCm: 69.8,
        lastHeadCircumferenceCm: 44.0,
        scheduledService: 'Imunisasi Campak / MR',
      ),

      // 6 entri tambahan berstatus `selesai` (total selesai = 7)
      for (int i = 1; i <= 6; i++)
        QueueEntry(
          id: 'q-done-$i',
          sessionId: todaySessionId,
          childId: 'child-done-$i',
          childName: const [
            'Rafka Aditya',
            'Hana Salsabila',
            'Bima Sakti Putra',
            'Kirana Azzahra',
            'Faiz Alfarizi',
            'Nayla Putri',
          ][i - 1],
          childGender: i.isOdd ? Gender.male : Gender.female,
          childAgeMonths: 8 + (i * 2),
          motherName: const [
            'Lilis Suryani',
            'Fitri Handayani',
            'Yuni Kartika',
            'Ratna Permata',
            'Dian Kusuma',
            'Wulan Sari',
          ][i - 1],
          queueNumber: i,
          status: QueueStatus.selesai,
          resultSummary:
              'BB ${(8.4 + i * 0.4).toStringAsFixed(1)} kg • TB ${70 + i * 2} cm',
          kmsStatus: GrowthStatus.garisHijau,
        ),

      // 12 entri tambahan berstatus `menunggu` (total menunggu = 14)
      for (int i = 1; i <= 12; i++)
        QueueEntry(
          id: 'q-wait-$i',
          sessionId: todaySessionId,
          childId: 'child-wait-$i',
          childName: const [
            'Alula Shanum',
            'Daffa Ramadhan',
            'Syifa Aulia',
            'Rehan Pratama',
            'Aqila Humaira',
            'Gibran Mahesa',
            'Khansa Zahira',
            'Arjuna Wijaya',
            'Salma Nabila',
            'Rizky Fadillah',
            'Inara Mikayla',
            'Zidan Alfarizqi',
          ][i - 1],
          childGender: i.isEven ? Gender.male : Gender.female,
          childAgeMonths: 4 + i,
          motherName: const [
            'Nining Yuningsih',
            'Sri Wahyuni',
            'Tuti Alawiyah',
            'Euis Komariah',
            'Desi Ratnasari',
            'Rini Marlina',
            'Indah Permatasari',
            'Mega Puspita',
            'Lina Herlina',
            'Ayu Lestari',
            'Sinta Bella',
            'Novi Andriani',
          ][i - 1],
          queueNumber: 16 + i > 24 ? (6 + i - 8) : (16 + i),
          status: QueueStatus.menunggu,
          lastWeightKg: double.parse((6.5 + i * 0.3).toStringAsFixed(1)),
          lastLengthCm: double.parse((61.0 + i * 1.4).toStringAsFixed(1)),
          scheduledImmunization: i.isEven ? 'PCV 3' : 'Pemantauan Rutin',
          estimatedWait: 'Perkiraan: ${15 + (i * 3)} mnt',
        ),
    ]);

    // 8. Examination History (Mei 2024 & Arsip 18 April 2024)
    examinations.addAll([
      Examination(
        id: 'exam-may-rayyan',
        childId: rayyanChildId,
        childName: 'Rayyan Al-Fatih',
        childAgeMonths: 24,
        motherName: 'Nurul Aini',
        childNikMasked: '320412••••••0021',
        sessionId: todaySessionId,
        sessionDate: DateTime(2024, 5, 16),
        queueEntryId: 'q-14',
        weightKg: 12.4,
        prevWeightKg: 12.1,
        heightCm: 88.5,
        prevHeightCm: 87.5,
        headCircumferenceCm: 48.2,
        upperArmCircumferenceCm: 15.0,
        immunizationGiven: 'Campak Rubella Lanjutan',
        supplements: const [Supplement.vitaminA],
        cadreNotes: 'Pertumbuhan anak sangat baik sesuai kurva WHO. Nafsu makan terjaga, ASI diteruskan hingga selesai 24 bln.',
        kmsStatus: GrowthStatus.garisHijau,
        lkStatus: HeadCircumferenceStatus.normosefal,
        lilaStatus: LilaStatus.pitaHijau,
        examinedBy: const ['Bidan Siti', 'Kader Nita'],
        isDraft: false,
        createdAt: DateTime(2024, 5, 16, 9, 30),
      ),
      Examination(
        id: 'exam-may-zafira',
        childId: 'child-zafira',
        childName: 'Zafira Nur Azzahra',
        childAgeMonths: 18,
        motherName: 'Dewi Sartika',
        childNikMasked: '320412••••••0144',
        sessionId: todaySessionId,
        sessionDate: DateTime(2024, 5, 16),
        queueEntryId: 'q-12',
        weightKg: 10.2,
        prevWeightKg: 9.9,
        heightCm: 81.0,
        prevHeightCm: 79.5,
        headCircumferenceCm: 46.5,
        upperArmCircumferenceCm: 14.6,
        immunizationGiven: 'DPT-HB-Hib Lanjutan (Booster)',
        supplements: const [],
        cadreNotes: 'Tumbuh kembang sesuai garis hijau KMS.',
        kmsStatus: GrowthStatus.garisHijau,
        lkStatus: HeadCircumferenceStatus.normosefal,
        lilaStatus: LilaStatus.pitaHijau,
        examinedBy: const ['Bidan Siti', 'Kader Nita'],
        isDraft: false,
        createdAt: DateTime(2024, 5, 16, 9, 10),
      ),
      Examination(
        id: 'exam-may-arka',
        childId: 'child-arka',
        childName: 'Arka Danendra',
        childAgeMonths: 12,
        motherName: 'Maya Lestari',
        sessionId: todaySessionId,
        sessionDate: DateTime(2024, 5, 16),
        queueEntryId: 'q-13',
        weightKg: 8.4,
        prevWeightKg: 8.6,
        heightCm: 74.0,
        prevHeightCm: 73.2,
        headCircumferenceCm: 45.4,
        upperArmCircumferenceCm: 12.6,
        supplements: const [],
        cadreNotes: 'Berat badan turun 0,2 kg dibanding bulan lalu.',
        recommendationNote: 'Rujuk Konseling MPASI Puskesmas & jadwalkan evaluasi gizi 2 minggu ke depan.',
        kmsStatus: GrowthStatus.garisKuning,
        lkStatus: HeadCircumferenceStatus.normosefal,
        lilaStatus: LilaStatus.pitaHijau,
        examinedBy: const ['Bidan Siti', 'Kader Nita'],
        isDraft: false,
        createdAt: DateTime(2024, 5, 16, 9, 20),
      ),
      Examination(
        id: 'exam-apr-rayyan',
        childId: rayyanChildId,
        childName: 'Rayyan Al-Fatih',
        childAgeMonths: 23,
        motherName: 'Nurul Aini',
        childNikMasked: '320412••••••0021',
        sessionId: 'ses-2024-04-18',
        sessionDate: DateTime(2024, 4, 18),
        queueEntryId: 'q-apr-14',
        weightKg: 12.1,
        prevWeightKg: 11.8,
        heightCm: 87.5,
        prevHeightCm: 86.4,
        headCircumferenceCm: 47.8,
        upperArmCircumferenceCm: 14.9,
        supplements: const [],
        cadreNotes: 'Penimbangan & Pemantauan Rutin',
        kmsStatus: GrowthStatus.garisHijau,
        examinedBy: const ['Bidan Siti', 'Kader Nita'],
        isDraft: false,
        isArchivedCompact: true,
        createdAt: DateTime(2024, 4, 18, 9, 45),
      ),
    ]);
  }

  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[\s\-]'), '');
    if (digits.startsWith('+62')) {
      return '0${digits.substring(3)}';
    }
    if (digits.startsWith('62')) {
      return '0${digits.substring(2)}';
    }
    return digits;
  }
}

final mockDataStoreProvider = Provider<MockDataStore>((ref) {
  final store = MockDataStore();
  ref.onDispose(store.dispose);
  return store;
});

/// Sentralisasi seluruh teks antarmuka Bahasa Indonesia KepompongKu Posyandu.
///
/// Nada bahasa: teduh, jelas, dan mengayomi (`DESIGN.md`).
abstract final class AppStrings {
  // Identitas Merek & Footer
  static const String appName = 'KepompongKu';
  static const String appNameUpper = 'KEPOMPONGKU';
  static const String appFullName = 'KepompongKu Posyandu';
  static const String sanctuaryBadge = 'Posyandu Ramah Ibu & Bayi';
  static const String heroTagline =
      'Pantau tumbuh kembang si kecil dalam hangatnya naungan cinta';
  static const String heroPillFeatures =
      'Buku KIA • KMS Digital • Edukasi Gizi';
  static const String selectRoleGate = 'Pilih Gerbang Masuk';
  static const String enterAsParent = 'Masuk sebagai Orang Tua';
  static const String enterAsCadre = 'Masuk sebagai Kader';
  static const String cadreRoleSubtitle = 'Petugas Meja 1 - 5 Posyandu';
  static const String appVersionLine = 'Posyandu Digital Terpadu • Versi 1.0.8';
  static const String kemenkesPrivacyLine =
      'Kementerian Kesehatan RI • Perlindungan Data Ibu & Balita';
  static const String satusehatComplianceLine =
      'Sistem Resmi Terenkripsi • Terintegrasi SATUSEHAT & e-PPGBM';
  static const String shortSatusehatLine =
      'KepompongKu • Terintegrasi SATUSEHAT & e-PPGBM';

  // Navigasi & Top Bar
  static const String navParentHome = 'Beranda';
  static const String navParentGrowth = 'Perkembangan';
  static const String navCadreQueue = 'Antrean';
  static const String navCadreSchedule = 'Jadwal';
  static const String navCadreHistory = 'Riwayat';

  static const String titleParentHome = 'Beranda Orang Tua';
  static const String titleChildGrowth = 'Perkembangan Anak';
  static const String titleCadreQueue = 'Antrean Kader';
  static const String titleChildExam = 'Pemeriksaan Balita';
  static const String titleSchedule = 'Jadwal Posyandu';
  static const String titleHistory = 'Riwayat Pemeriksaan';
  static const String titleCadreAccount = 'Akun Kader';
  static const String titleParentRegistration = 'Daftar Akun Orang Tua';
  static const String badgeActiveCadre = 'Kader Aktif';

  // Semantik Aksesibilitas
  static const String semanticsBack = 'Kembali';
  static const String semanticsHelp = 'Bantuan dan Panduan';
  static const String semanticsNotifications = 'Notifikasi';
  static const String semanticsProfile = 'Profil Akun';
  static const String semanticsSwitchChild = 'Ganti profil anak';
  static const String semanticsViewKmsChart = 'Lihat Grafik KMS';
  static const String semanticsTogglePassword =
      'Tampilkan atau sembunyikan kata sandi';
  static const String semanticsClearSearch = 'Bersihkan pencarian';
  static const String semanticsScanQr = 'Buka pemindai kode QR Buku KIA/KMS';
  static const String semanticsDownloadKms = 'Unduh rekam KMS';
  static const String semanticsRefreshSync = 'Sinkronkan ulang data e-PPGBM';
  static const String semanticsPrevMonth = 'Bulan sebelumnya';
  static const String semanticsNextMonth = 'Bulan berikutnya';
  static const String semanticsMoreDetail = 'Detail balita';

  // State Umum (Loading / Empty / Error / Konfirmasi)
  static const String loadingGentle = 'Menyiapkan data dengan tenang...';
  static const String connecting = 'Menghubungkan...';
  static const String saving = 'Menyimpan...';
  static const String retryAction = 'Coba Lagi';
  static const String closeAction = 'Tutup';
  static const String cancelAction = 'Batal';
  static const String confirmAction = 'Ya, Lanjutkan';
  static const String saveAction = 'Simpan';
  static const String changeAction = 'Ubah';
  static const String genericErrorTitle = 'Belum Dapat Memuat Data';
  static const String genericErrorBody =
      'Terjadi kendala saat mengambil catatan Posyandu. Silakan coba kembali beberapa saat lagi.';

  // Sapaan Waktu
  static const String greetingMorning = 'Selamat Pagi';
  static const String greetingAfternoon = 'Selamat Siang';
  static const String greetingEvening = 'Selamat Sore';
  static const String greetingNight = 'Selamat Malam';

  // Validasi Form
  static const String errRequiredField =
      'Mohon lengkapi bagian ini terlebih dahulu.';
  static const String errInvalidPhone =
      'Masukkan nomor WhatsApp/HP Indonesia yang valid (diawali 08 atau +62).';
  static const String errPasswordMinLength =
      'Kata sandi minimal terdiri dari 6 karakter.';
  static const String errCadreIdentifierRequired =
      'Masukkan NIK petugas yang terdiri dari 16 digit angka.';
  static const String errNikLength =
      'NIK balita harus terdiri dari tepat 16 digit angka.';
  static const String errInvalidNumber = 'Masukkan angka desimal yang valid.';
  static const String errWeightRange =
      'Berat badan balita berada di rentang 1,5 – 35,0 kg.';
  static const String errHeightRange =
      'Tinggi/panjang badan berada di rentang 35,0 – 130,0 cm.';
  static const String errHeadCircRange =
      'Lingkar kepala berada di rentang 25,0 – 60,0 cm.';
  static const String errLilaRange =
      'Lingkar lengan atas berada di rentang 6,0 – 28,0 cm.';

  // Auth & Bantuan
  static const String familySanctuaryBadge = 'Ruang Ramah Keluarga';
  static const String parentLoginTitle = 'Halo, Bunda / Ayah';
  static const String parentLoginSubtitle =
      'Masuk untuk merawat & melihat catatan tumbuh kembang buah hati secara berkala.';
  static const String labelWhatsappPhone = 'Nomor WhatsApp / HP';
  static const String helperActiveInPosyandu = 'Aktif di Posyandu';
  static const String hintPhoneExample = 'Contoh: 081234567890';
  static const String labelPassword = 'Kata Sandi';
  static const String hintPassword = 'Masukkan kata sandi';
  static const String rememberMe = 'Ingat saya';
  static const String forgotPassword = 'Lupa sandi?';
  static const String signInButton = 'Masuk';
  static const String noAccountPrompt = 'Belum memiliki akun Posyandu?';
  static const String registerViaCadre = 'Daftar Lewat Kader Posyandu';
  static const String privacyProtectedUpper = 'Privasi Terjaga';
  static const String privacyProtectedDesc =
      'Data kesehatan anak Anda tersimpan aman, terenkripsi, dan hanya dibagikan kepada tenaga kesehatan berwenang.';

  static const String cadrePortalBadge = 'Portal Petugas & Bidan';
  static const String cadreLoginTitle = 'Masuk Kader Posyandu';
  static const String cadreLoginSubtitle =
      'Akses kredensial resmi untuk pencatatan e-PPGBM, antrean balita, dan layanan posyandu.';
  static const String labelCadreId = 'NIK Petugas';
  static const String helperSipVerified = 'Terverifikasi SIP';
  static const String hintCadreId = '16 digit NIK petugas';
  static const String hintCadrePassword = 'Masukkan kata sandi akun';
  static const String labelActiveBase = 'Pangkalan Aktif:';
  static const String rememberOnTablet = 'Ingat saya di tablet/posko ini';
  static const String enterCadrePortal = 'Masuk Portal Kader';
  static const String cadreTroublePrompt =
      'Mengalami kendala akun atau pergantian petugas piket?';
  static const String puskesmasAdminHelp = 'Bantuan Admin Puskesmas';

  static const String helpDialogTitle = 'Panduan KepompongKu Posyandu';
  static const String helpDialogBody =
      'KepompongKu mendampingi orang tua memantau KMS digital & jadwal imunisasi si kecil, serta membantu kader dan bidan mencatat layanan Meja 1–5 Posyandu secara tertib.';
  static const String registerViaCadreSheetTitle =
      'Pendaftaran Melalui Kader Posyandu';
  static const String registerViaCadreSheetBody =
      'Demi menjaga keakuratan data KIA & NIK anak, akun orang tua didaftarkan langsung oleh Kader atau Bidan Pembina di Posyandu setempat. Kredensial masuk akan dikirimkan otomatis ke nomor WhatsApp Bunda/Ayah.';
  static const String forgotPasswordSheetTitle = 'Pemulihan Kata Sandi';
  static const String forgotPasswordSheetBody =
      'Silakan hubungi Kader Pembina di Posyandu Anda atau Admin Puskesmas dengan menyebutkan nomor WhatsApp terdaftar untuk menerima kata sandi sementara yang baru.';
  static const String errParentCredentialsInvalid =
      'Nomor WhatsApp atau kata sandi belum sesuai. Silakan periksa kembali atau hubungi Kader Posyandu.';
  static const String errCadreCredentialsInvalid =
      'NIK atau kata sandi belum sesuai. Pastikan kredensial petugas Anda terdaftar aktif.';
  static const String posyanduPickerTitle = 'Pilih Pangkalan Posyandu Aktif';
  static const String posyanduPickerSubtitle =
      'Pilih unit Posyandu atau Poskesdes tempat Anda bertugas pada sesi ini.';
  static const String puskesmasSupportSheetTitle =
      'Meja Bantuan Admin Puskesmas';
  static const String puskesmasSupportSheetBody =
      'Apabila terjadi pergantian petugas piket, pembaruan SIP, atau kendala akses akun e-PPGBM, kirimkan permintaan pendampingan ke Admin KIA Puskesmas.';
  static const String sendSupportRequest = 'Hubungi Admin Puskesmas';

  // Layar #4 — Beranda Orang Tua
  static const String growthGoodNormalBadge = 'Pertumbuhan Baik & Normal';
  static const String labelWeightUpper = 'Berat Badan';
  static const String labelHeightUpper = 'Tinggi Badan';
  static const String idealWhoCurve = 'Ideal kurva WHO';
  static const String kiaBookLink = 'Buku KIA →';
  static const String nextPosyanduTitle = 'Posyandu Berikutnya';
  static const String remindViaWhatsapp = 'Ingatkan via WhatsApp';
  static const String reRegisterVisit = 'Daftar Ulang Kunjungan';
  static const String superviseCadrePrefix = 'Kader Pembina: ';
  static const String consultationAction = 'Konsultasi';
  static const String parentAccountSheetTitle = 'Akun Orang Tua';

  // Layar #5 — Perkembangan Anak
  static const String verifiedPosyanduMelati = 'Terverifikasi Posyandu Melati';
  static const String whoCurveSubtitle =
      'Kurva Standar WHO & Rekam Imunisasi Balita';
  static const String tabWeightKg = 'Berat Badan (kg)';
  static const String tabHeightCm = 'Tinggi Badan (cm)';
  static const String normalTrackLabel = 'Jalur Normal';
  static const String mandatoryImmunizationTitle = 'Daftar Imunisasi Wajib';
  static const String mandatoryImmunizationSubtitle =
      'Jadwal imunisasi dasar lengkap Kemenkes';
  static const String fulfilledLabel = 'Terpenuhi';
  static const String immunizationFooterGuidance =
      'Konsultasikan dengan kader Posyandu Melati untuk jadwal imunisasi Campak Rubella lanjutan pada sesi penimbangan pekan depan.';
  static const String setImmunizationReminder = 'Pasang Pengingat Imunisasi';

  // Layar #6 — Antrean Balita Hari Ini
  static const String morningSessionTitle = 'Sesi Pagi Posyandu';
  static const String totalTargetLabel = 'Total Sasaran';
  static const String toddlerUnit = 'Balita';
  static const String hintSearchQueue = 'Cari balita, no antrean, nama ibu...';
  static const String filterAll = 'Semua';
  static const String filterWaiting = 'Menunggu';
  static const String filterExamining = 'Diperiksa';
  static const String filterDone = 'Selesai';
  static const String lastWeighingLabel = 'Timbangan Terakhir';
  static const String scheduledServiceLabel = 'Layanan Terjadwal';
  static const String previousWeightLabel = 'Berat Sebelumnya';
  static const String lastLengthLabel = 'PB Terakhir';
  static const String immunizationScheduleLabel = 'Jadwal Imunisasi';
  static const String measurementResultLabel = 'Hasil Pengukuran';
  static const String greenLineAgeMatch = 'Garis Hijau (Sesuai Usia)';
  static const String continueExamination = 'Lanjutkan Pemeriksaan';
  static const String callQueueAction = 'Panggil Antrean';
  static const String viewKmsRecord = 'Lihat Rekam KMS';
  static const String emptyQueueSearchTitle = 'Data Tidak Ditemukan';
  static const String emptyQueueSearchBody =
      'Coba periksa kembali ejaan nama balita atau nomor antrean yang dimasukkan.';
  static const String onDutyCadreToday = 'Kader Bertugas Hari Ini';
  static const String activeShort = 'Aktif';

  // Layar #7 — Pemeriksaan Balita
  static const String desk2To4Label = 'Meja 2-4: Penimbangan & Pengukuran';
  static const String prevWeightShort = 'BB Lalu';
  static const String prevHeightShort = 'TB Lalu';
  static const String prevHeadShort = 'LK Lalu';
  static const String physicalMeasurementTitle = 'Pengukuran Fisik';
  static const String kmsWhoStandard = 'KMS Standar WHO';
  static const String fieldWeightLabel = 'Berat Badan (BB)';
  static const String fieldHeightLabel = 'Tinggi / Panjang Badan';
  static const String fieldHeadCircLabel = 'Lingkar Kepala (LK)';
  static const String fieldLilaLabel = 'Lingkar Lengan Atas (LiLA)';
  static const String immunizationAndVitaminTitle = 'Imunisasi & Vitamin';
  static const String desk4Schedule = 'Jadwal Meja 4';
  static const String todayImmunizationLabel = 'Imunisasi Hari Ini';
  static const String periodSupplementationLabel = 'Suplementasi Periode Ini';
  static const String cadreNotesTitle = 'Catatan Kader & Bidan';
  static const String counselingLabel = 'Konseling';
  static const String hintCadreNotes =
      'Tuliskan catatan tumbuh kembang, nafsu makan, atau edukasi gizi untuk orang tua...';
  static const String saveAndFinishExamination =
      'Simpan & Selesaikan Pemeriksaan';
  static const String saveDraftAction = 'Simpan Sementara';
  static const String eppgbmIntegrationNote =
      'Data akan terintegrasi langsung ke e-PPGBM Puskesmas';
  static const String confirmFinishExamTitle = 'Selesaikan Pemeriksaan?';
  static const String confirmFinishExamBody =
      'Pastikan angka pengukuran antropometri dan catatan imunisasi sudah benar. Status antrean balita akan diperbarui menjadi Selesai.';
  static const String discardExamChangesTitle = 'Keluar Tanpa Menyimpan?';
  static const String discardExamChangesBody =
      'Perubahan pengukuran yang belum disimpan akan hilang. Anda juga dapat memilih Simpan Sementara terlebih dahulu.';
  static const String exitWithoutSaving = 'Keluar Tanpa Simpan';

  // Layar #8 — Jadwal Posyandu
  static const String todaySessionUpper = 'Sesi Hari Ini';
  static const String upcomingUpper = 'Mendatang';
  static const String scheduledPosyanduServiceUpper =
      'Layanan Posyandu Terjadwal';
  static const String posyanduServiceUpper = 'Layanan Posyandu';
  static const String toddlerAttendanceLabel = 'Kehadiran Balita';
  static const String openThisSessionQueue = 'Buka Antrean Sesi Ini';
  static const String sendNotifAction = 'Kirim Notif';
  static const String autoReminderActiveTitle = 'Pengingat Otomatis Aktif';
  static const String autoReminderActiveBody =
      'Pengingat WhatsApp otomatis akan dikirim ke seluruh nomor orang tua H-2 sebelum tanggal pelaksanaan posyandu.';
  static const String addNewScheduleAction = 'Tambah Jadwal Posyandu Baru';
  static const String addScheduleSheetTitle = 'Jadwal Posyandu Baru';

  // Layar #9 — Riwayat Pemeriksaan
  static const String toddlerRecapUpper = 'Rekapitulasi Balita';
  static const String totalRecordedAchievement = 'Total Capaian Terdata';
  static const String examinedToddlersSuffix = 'balita terperiksa';
  static const String distNormal = 'Normal';
  static const String distMonitoring = 'Pantauan';
  static const String distVaccine = 'Vaksin';
  static const String hintSearchHistory =
      'Cari nama balita atau orang tua...';
  static const String filterAllToddlers = 'Semua Balita';
  static const String filterTodayMay16 = 'Hari Ini (16 Mei)';
  static const String filterApril2024 = 'April 2024';
  static const String filterMonitoringOnly = 'Pantauan Gizi';
  static const String interventionSectionLabel =
      'Tindakan Imunisasi & Suplementasi:';
  static const String kmsDetailAction = 'Detail KMS';
  static const String cadreRecommendationLabel = 'Rekomendasi Kader & Bidan:';
  static const String syncedEppgbmTitle = 'Tersinkronisasi e-PPGBM Kemenkes RI';

  // Layar #10 — Akun Kader
  static const String activePoskoUpper = 'Posko Aktif';
  static const String changePoskoAction = 'Ubah Posko';
  static const String monthlyPerformanceHeading = 'Ringkasan Kinerja Bulan Ini';
  static const String metricExaminedToddlers = 'Balita Diperiksa';
  static const String metricSessionsDone = 'Sesi Selesai';
  static const String metricSyncEppgbm = 'Sinkron e-PPGBM';
  static const String accountSettingsHeading = 'Pengaturan Akun';
  static const String menuCreateParentAccount = 'Buat Akun Orang Tua';
  static const String menuManageParentChildren =
      'Kelola Orang Tua & Data Anak';
  static const String menuEditProfileWhatsapp = 'Ubah Data Profil & WhatsApp';
  static const String menuChangePassword = 'Ubah Kata Sandi';
  static const String menuNotificationReminder = 'Notifikasi & Pengingat Sesi';

  // Layar #11 — Daftar Akun Orang Tua & Multi-Anak
  static const String parentGuardianCardTitle = 'Data Orang Tua / Wali';
  static const String labelParentFullName = 'Nama Lengkap Ibu / Ayah';
  static const String hintParentFullName = 'Siti Aminah';
  static const String helperWhatsappLogin =
      'Digunakan untuk login & pengingat Posyandu';
  static const String labelTempPassword = 'Kata Sandi Sementara';
  static const String randomAction = 'Acak';
  static const String childDataCardTitle = 'Data Balita';
  static const String addAnotherChildAction = 'Tambah Anak Lainnya';
  static const String labelChildFullName = 'Nama Lengkap Balita';
  static const String hintChildFullName = 'Rayyan Al-Fatih';
  static const String labelBirthDate = 'Tanggal Lahir';
  static const String hintBirthDateFormat = 'dd/MM/yyyy';
  static const String labelGender = 'Jenis Kelamin';
  static const String labelOptionalChildNik = 'NIK Balita (Opsional)';
  static const String hintNik16Digits = '16 digit NIK';
  static const String autoSendWhatsappInfo =
      'Info akun akan dikirim otomatis ke WhatsApp orang tua.';
  static const String createAccountAndSave = 'Buat Akun & Simpan';
  static const String registrationSuccessTitle =
      'Akun Orang Tua Berhasil Dibuat';

  // Layar #12 — Kelola Orang Tua & Data Anak (Akun Kader)
  static const String titleFamilyManagement = 'Kelola Orang Tua & Anak';
  static const String hintSearchFamily =
      'Cari nama orang tua, No. WA, atau nama anak...';
  static const String addChildToParentAction = 'Tambah Anak';
  static const String editParentAction = 'Ubah Data Orang Tua';
  static const String editChildAction = 'Ubah Data Anak';
  static const String removeChildAction = 'Hapus Profil Anak';
  static const String enqueueTodayAction = 'Masukkan Antrean Hari Ini';

  // Logout
  static const String logoutButton = 'Keluar dari Akun';
  static const String logoutConfirmTitle = 'Keluar dari Akun?';
  static const String logoutConfirmBody =
      'Sesi Anda pada perangkat ini akan diakhiri. Anda tetap dapat masuk kembali kapan saja.';

  // Galeri Internal Debug (Fase 1)
  static const String devGalleryTitle = 'Galeri Komponen KepompongKu (Debug)';
  static const String devGallerySubtitle =
      'Verifikasi token DESIGN.md: warna, tipografi, kartu kepompong, benang sutra, input, chip, dan navigasi.';
}

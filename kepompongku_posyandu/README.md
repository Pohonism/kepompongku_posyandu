# KepompongKu Posyandu

Aplikasi mobile **Flutter (Material 3, Dark-First Glassmorphic Cocoon UI)** untuk mendampingi **Orang Tua** memantau tumbuh kembang & imunisasi balita (Buku KIA / KMS Digital) serta membantu **Kader & Bidan Posyandu** mengelola antrean Meja 1–5, pencatatan antropometri, jadwal sesi, rekapitulasi gizi, dan pendaftaran akun warga.

Saat ini aplikasi berjalan penuh di atas **lapisan Mock Repository reaktif** dengan pemisahan kontrak `domain/` dan kerangka `Remote*Repository` sehingga siap disambungkan ke backend/database tanpa mengubah kode UI.

---

## 1. Cara Menjalankan

Pastikan **Flutter SDK stable** (diuji pada Flutter `3.47.6` / Dart `3.13.5`) telah terpasang.

```powershell
# Masuk ke direktori proyek
cd "D:\SEMESTER 5\Mobile Apps\kepompongku_posyandu"

# Unduh dependency
flutter pub get

# Jalankan di perangkat / emulator Android (mode Mock aktif secara default)
flutter run

# Menjalankan analisis statis (target: 0 issue)
flutter analyze

# Menjalankan seluruh unit, widget, & visual test
flutter test
```

> **Catatan Galeri Komponen Internal (`kDebugMode`)**: Rute `/dev/gallery` tersedia khusus pada build debug untuk memverifikasi seluruh token `DESIGN.md` dan komponen reusable.

---

## 2. Kredensial Demo (Mode Mock)

| Peran | Identitas Masuk | Kata Sandi | Rute Tujuan |
|---|---|---|---|
| **Orang Tua** | `081234567890` | `rahasia123` | `/orang-tua/beranda` (Ibu Nurul Aini — 2 profil anak: Rayyan & Aisyah) |
| **Kader / Bidan** | NIK `3204125508900012` | `kader123` | `/kader/antrean` (Bidan Siti Aminah — Posyandu Balita Melati 03) |

---

## 3. Arsitektur & Struktur Folder

Proyek menggunakan arsitektur **Feature-First** dengan aliran data satu arah:
`Widget → Riverpod Provider / Notifier → Abstract Repository (domain/) → Mock / Remote Repository (data/)`.

```text
lib/
├── main.dart                     # Inisialisasi locale id_ID & ProviderScope
├── app.dart                      # MaterialApp.router + AppTheme.dark
├── core/
│   ├── config/app_config.dart    # Flag USE_MOCK_DATA, API_BASE_URL, APP_ENV
│   ├── l10n/app_strings.dart     # Sentralisasi seluruh teks Bahasa Indonesia
│   ├── theme/                    # app_colors, app_typography, app_spacing, app_radius, app_theme
│   ├── widgets/                  # AppBackground, CocoonCard, SilkThread, StatusChip, MetricTile, dll.
│   ├── router/                   # app_routes.dart & app_router.dart (StatefulShellRoute + Role Guard)
│   ├── error/                    # AppException & Result<T>
│   ├── utils/                    # date_utils (id_ID), age_utils, validators
│   └── services/                 # Interface & stub layanan eksternal (WA, Notif, Sync, WHO, QR, PDF)
├── shared/
│   ├── models/                   # Immutable entity models dengan fromJson/toJson snake_case
│   └── mock/mock_data.dart       # Satu sumber data dummy reaktif (MockDataStore)
└── features/
    ├── auth/                     # Layar #1 Pilih Peran, #2 Login Orang Tua, #3 Login Kader
    ├── parent_home/              # Layar #4 Beranda Orang Tua
    ├── child_growth/             # Layar #5 Perkembangan Anak (CustomPainter GrowthChart & Timeline)
    ├── queue/                    # Layar #6 Antrean Balita Hari Ini
    ├── examination/              # Layar #7 Pemeriksaan Balita
    ├── schedule/                 # Layar #8 Jadwal Posyandu
    ├── history/                  # Layar #9 Riwayat Pemeriksaan Balita
    ├── cadre_account/            # Layar #10 Akun Kader
    └── parent_registration/      # Layar #11 Daftar Akun Orang Tua
```

Spesifikasi lengkap skema database, contoh payload JSON `snake_case`, ERD relasi tabel, dan aturan akses per peran (RBAC) tersedia di [`docs/DATA_CONTRACT.md`](docs/DATA_CONTRACT.md).

---

## 4. Cara Mengganti `Mock` → `Remote` (Integrasi Database)

1. Implementasikan metode bertanda `// TODO(DB):` pada kelas `Remote*Repository` di dalam masing-masing folder `lib/features/*/data/remote_*_repository.dart` menggunakan klien backend pilihan Anda.
2. Jalankan atau build aplikasi dengan `--dart-define=USE_MOCK_DATA=false` (lihat contoh variabel pada [`.env.example`](.env.example)):
   ```powershell
   flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=https://api.domain-anda.id/v1
   ```
3. Seluruh provider Riverpod (`authRepositoryProvider`, `childRepositoryProvider`, `queueRepositoryProvider`, dst.) secara otomatis akan menyuntikkan `Remote*Repository` tanpa perubahan satu baris pun pada kode layar/widget.

---

## 5. Daftar Titik Integrasi (`TODO(DB)` & `TODO(INTEGRATION)`)

### Repository Database (`TODO(DB)`)
- `lib/features/auth/data/remote_auth_repository.dart` — Login Orang Tua, Login Kader, validasi & pencabutan sesi.
- `lib/features/auth/data/remote_posyandu_repository.dart` — Katalog unit pangkalan Posyandu.
- `lib/features/parent_home/data/remote_child_repository.dart` — Daftar anak per orang tua, preferensi pengingat WA, daftar ulang kunjungan.
- `lib/features/child_growth/data/remote_growth_repository.dart` — Deret waktu BB/TB anak & tabel pita referensi WHO.
- `lib/features/child_growth/data/remote_immunization_repository.dart` — Rekam timeline imunisasi wajib & katalog vaksin sesi.
- `lib/features/schedule/data/remote_session_repository.dart` — Query sesi Posyandu per bulan & pembuatan jadwal baru.
- `lib/features/queue/data/remote_queue_repository.dart` — Query & *realtime stream* antrean sesi aktif, pemanggilan, dan pembaruan status.
- `lib/features/examination/data/remote_examination_repository.dart` — Penyimpanan draft & penyelesaian pemeriksaan antropometri Meja 2–4.
- `lib/features/history/data/remote_history_repository.dart` — Agregasi rekapitulasi bulanan & pencarian riwayat pemeriksaan.
- `lib/features/cadre_account/data/remote_cadre_account_repository.dart` — Ringkasan kinerja kader, pindah posko aktif, ubah profil & sandi.
- `lib/features/parent_registration/data/remote_parent_registration_repository.dart` — Pembuatan akun Orang Tua + profil Balita secara atomik oleh Kader.

### Layanan Eksternal (`TODO(INTEGRATION)`)
- `lib/core/services/session_storage.dart` — Ganti `InMemorySessionStorage` dengan `flutter_secure_storage`.
- `lib/core/services/growth_assessment_service.dart` — Ganti ambang `PLACEHOLDER` dengan kalkulasi tabel LMS & z-score resmi WHO (`BB/U`, `TB/U`, `BB/TB`, `LK/U`).
- `lib/core/services/whatsapp_service.dart` — Integrasi WhatsApp Business API untuk pengiriman kredensial akun & pengingat H-2.
- `lib/core/services/notification_service.dart` — Integrasi FCM / notifikasi lokal untuk siaran jadwal Posyandu.
- `lib/core/services/reminder_service.dart` — Penjadwalan pengingat imunisasi lokal pada perangkat Orang Tua.
- `lib/core/services/queue_call_service.dart` — Pemicu pemanggilan antrean ruang tunggu / push notification ke ponsel ibu.
- `lib/core/services/sync_service.dart` — Integrasi pengiriman laporan gizi ke **e-PPGBM** & **SATUSEHAT** Kemenkes RI.
- `lib/core/services/export_service.dart` — Pembuatan/pengunduhan dokumen PDF kartu KMS.
- `lib/core/services/qr_scanner_service.dart` — Integrasi kamera pemindai barcode/QR stiker Buku KIA.
- `lib/core/services/contact_service.dart` — Tautan komunikasi langsung ke Bidan Pembina & Admin Puskesmas.

## Perbaikan terbaru (selaras ERD)
- **Timeline imunisasi maju**: pemeriksaan final yang mencatat imunisasi kini menandai rekam imunisasi anak `selesai` dan memajukan jadwal berikutnya (`MockDataStore.recordImmunizationGiven`).
- **Nomor antrean per sesi**: `MockDataStore.nextQueueNumber(sessionId)` menghitung dari nomor tertinggi di sesi yang sama; ID antrean unik lintas sesi.
- **Login kader memakai NIK petugas** (`PETUGAS.nik_petugas`); ID Kader (`KDR-...`) dihapus dari alur login karena tidak ada di ERD.

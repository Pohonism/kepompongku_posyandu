# Panduan Integrasi Flutter & Supabase — KepompongKu Posyandu

Proyek Flutter ini sudah **100% terintegrasi dengan Supabase (`supabase_flutter`)** dan tidak lagi membutuhkan Firebase/Firestore. Seluruh 11 repository (`Remote*Repository`) telah disambungkan langsung ke tabel, Views (`v_antrean_balita`, `v_jadwal_posyandu`, `v_riwayat_pemeriksaan`), fungsi RPC, dan Edge Function `create-parent-account` pada proyek Supabase Anda.

---

## 1. Menyiapkan File Kredensial Lokal (`env.json`)

1. Di dalam folder utama proyek Flutter ini, duplikat file `env.example.json` dan beri nama **`env.json`**.
2. Buka `env.json`, lalu ganti bagian `SUPABASE_PUBLISHABLE_KEY` dengan kunci **`Publishable key` (`sb_publishable_...`)** dari Dashboard Supabase Anda (*Settings → API Keys*):

```json
{
  "SUPABASE_URL": "https://ddeyuviyjrrqwdtotcgx.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEMPEL_KEY_ANDA_DI_SINI",
  "USE_MOCK_DATA": "false"
}
```

> **Keamanan:** Jangan pernah memasukkan **`Secret key` (`sb_secret_...`)** ke dalam `env.json` aplikasi Flutter. Hanya gunakan `sb_publishable_...` karena seluruh akses data sudah dijaga ketat oleh **Row Level Security (RLS)** di PostgreSQL Supabase.

---

## 2. Menjalankan Aplikasi Flutter

### A. Lewat Terminal
```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

*(Jika ingin menjalankan di browser Chrome: `flutter run -d chrome --dart-define-from-file=env.json`, atau di HP/Emulator Android: `flutter run -d android --dart-define-from-file=env.json`).*

### B. Lewat VS Code (Tombol Run / F5)
Proyek ini sudah dilengkapi `.vscode/launch.json`. Cukup pilih konfigurasi **`KepompongKu (Supabase Live)`** pada tab **Run and Debug**, lalu tekan **F5**.

---

## 3. Akun Demo untuk Uji Login Langsung (Dari `seed.sql`)

Seluruh akun demo dari `seed.sql` menggunakan kata sandi **`Posyandu24`**:

| Peran | Input di Layar Login Flutter | Nama Akun | Catatan Uji |
| :--- | :--- | :--- | :--- |
| **Kader / Bidan** | NIK Petugas: **`3204124501880012`** | Bidan Siti Aminah | Terverifikasi SIP • Posyandu Balita Melati 03 |
| **Kader Meja 1–3** | NIK Petugas: **`3204125204920019`** | Kader Nita | Petugas Penimbangan & Antropometri |
| **Kader Pembina** | NIK Petugas: **`3204126107850001`** | Bidan Siti Fatimah, Amd.Keb | Pembina Konseling Gizi |
| **Orang Tua 1** | No. WhatsApp: **`081234567890`** | Ibu Nurul Aini | Balita: *Rayyan Al-Fatih* (Antrean `#14`, Imunisasi 5/6) |
| **Orang Tua 2** | No. WhatsApp: **`081234567894`** | Ibu Maya Lestari | Balita: *Arka Danendra* (Kasus *Pantauan Gizi / Garis Kuning*) |

---

## 4. Membangun File APK Android Siap Instal

Saat ingin membuat file `.apk` untuk dipasang di HP/tablet Kader Posyandu:
```bash
flutter build apk --release --dart-define-from-file=env.json
```
File APK hasil build akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

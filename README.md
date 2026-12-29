# KepompongKu Posyandu (Flutter + Supabase)

Aplikasi mobile **Flutter (Material 3, Dark-First Glassmorphic Cocoon UI)** untuk mendampingi **Orang Tua** memantau tumbuh kembang & imunisasi balita (Buku KIA / KMS Digital) serta membantu **Kader & Bidan Posyandu** mengelola antrean Meja 1–5, pencatatan antropometri, jadwal sesi, rekapitulasi gizi, dan pendaftaran akun warga.

Seluruh **11 `Remote*Repository`** kini telah **terintegrasi penuh dengan Supabase (`supabase_flutter`)** — mencakup autentikasi via Nomor WhatsApp & NIK Petugas, Views PostgreSQL, Realtime Antrean, evaluasi kurva standar WHO, dan Edge Function `create-parent-account`.

---

## 1. Langkah Cepat Menyambungkan ke Supabase

1. Salin file `env.example.json` menjadi **`env.json`** di folder root proyek ini:
   ```json
   {
     "SUPABASE_URL": "https://ddeyuviyjrrqwdtotcgx.supabase.co",
     "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEMPEL_KEY_ANDA_DI_SINI",
     "USE_MOCK_DATA": "false"
   }
   ```
2. Unduh package & jalankan aplikasi terhubung ke Supabase:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```
   *(Atau di VS Code: buka tab **Run and Debug**, pilih **`KepompongKu (Supabase Live)`**, lalu tekan **F5**).*

Detail lengkap setup dan build APK tersedia di [`docs/SUPABASE_SETUP.md`](docs/SUPABASE_SETUP.md).

---

## 2. Akun Demo Supabase (Dari `seed.sql` — Sandi: `Posyandu24`)

| Peran | Input di Layar Login | Kata Sandi | Keterangan |
| :--- | :--- | :--- | :--- |
| **Kader / Bidan** | NIK `3204124501880012` | `Posyandu24` | Bidan Siti Aminah — Posyandu Balita Melati 03 |
| **Kader Meja 1–3** | NIK `3204125204920019` | `Posyandu24` | Kader Nita — Penimbangan & Antropometri |
| **Orang Tua** | WA `081234567890` | `Posyandu24` | Ibu Nurul Aini — Rayyan Al-Fatih (Antrean `#14`) |
| **Orang Tua** | WA `081234567894` | `Posyandu24` | Ibu Maya Lestari — Arka Danendra (Pantauan Gizi) |

*(Catatan: Jika dijalankan tanpa `env.json` atau dengan `--dart-define=USE_MOCK_DATA=true`, aplikasi tetap dapat berjalan dalam mode simulasi offline/mock untuk keperluan unit & widget testing `flutter test`).*

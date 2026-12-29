# Panduan Integrasi Flutter, Multi-Anak, & Hosting Tanpa Watermark — KepompongKu Posyandu

Proyek Flutter ini sudah **100% terintegrasi dengan Supabase (`supabase_flutter`)** termasuk fitur **Multi-Anak dalam 1 Akun Orang Tua yang dikelola penuh dari Akun Kader**.

---

## 1. Fitur Multi-Anak & Pengelolaan oleh Kader

1. **Saat Mendaftarkan Akun Orang Tua Baru (`Akun Kader → Buat Akun Orang Tua`)**:
   - Kader dapat menekan tombol **`+ Tambah Anak Lainnya`** untuk langsung mendaftarkan 2, 3, atau lebih anak sekaligus dalam satu akun WhatsApp Orang Tua.
2. **Mengelola Akun Orang Tua & Menambah Anak Baru (`Akun Kader → Kelola Orang Tua & Data Anak`)**:
   - Melihat daftar seluruh keluarga (1 kartu Orang Tua menampilkan seluruh balitanya).
   - **`+ Tambah Anak`**: Menambahkan adik/kakak baru ke akun Orang Tua yang sudah terdaftar (otomatis menyiapkan 6 checklist imunisasi wajib Kemenkes).
   - **`Antrekan`**: Memasukkan salah satu anak ke antrean sesi Posyandu hari ini dalam 1 ketukan.
   - **`Ubah` / `Hapus`**: Memperbarui data balita atau menonaktifkan profil anak, serta memperbarui Nama & Nomor WhatsApp Orang Tua.
3. **Di Sisi Orang Tua (`Beranda Orang Tua`)**:
   - Orang Tua cukup mengetuk nama anak di bagian atas (*lencana `2 Anak`*) untuk berpindah profil antar-anak, melihat kurva WHO masing-masing di tab **Perkembangan**, dan mendaftar ulang kunjungan tiap anak.

---

## 2. Patch SQL Tambahan di Supabase SQL Editor

Agar Kader juga dapat mengubah **Nama & Nomor WhatsApp** akun Orang Tua yang sudah terdaftar, jalankan isi file [`supabase_patch_multi_anak.sql`](../supabase_patch_multi_anak.sql) satu kali di **Supabase Dashboard → SQL Editor**.

---

## 3. Menjalankan & Membangun Web Rilis

Pastikan file `env.json` sudah ada di folder root proyek:
```json
{
  "SUPABASE_URL": "https://ddeyuviyjrrqwdtotcgx.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEMPEL_KEY_ANDA_DI_SINI",
  "USE_MOCK_DATA": "false"
}
```

Build folder web siap upload:
```powershell
flutter pub get
flutter build web --release --dart-define-from-file=env.json
```

---

## 4. Hosting Gratis 100% Tanpa Watermark Bawah (Cloudflare Pages)

Sejak pembaruan kebijakan Netlify (Oktober 2026), akun gratis baru Netlify menampilkan lencana *"Powered by Netlify"* terkunci di pojok kanan bawah yang menutupi *Bottom Navigation Bar* aplikasi mobile/Flutter.

Gunakan **Cloudflare Pages** (100% gratis, bandwidth tak terbatas, *drag & drop* persis seperti Netlify, dan **tanpa watermark sama sekali**):
1. Buka **https://dash.cloudflare.com** → daftar/masuk gratis.
2. Di menu kiri klik **Compute (Workers & Pages)** → **Workers & Pages**.
3. Klik tombol **Create** → pilih tab **Pages** → di bagian bawah klik **Upload assets** (*Create using direct upload*).
4. Isi nama proyek (misal `kepompongku-posyandu`) → klik **Create project**.
5. Tarik & lepas (*drag & drop*) folder **`build\web`** ke kotak upload → klik **Deploy site**.
6. Selesai! Link `https://kepompongku-posyandu.pages.dev` bersih 100% tanpa watermark di bawah layar.

# Kontrak Data & Skema Integrasi — KepompongKu Posyandu

Dokumen ini mendefinisikan kontrak data **netral terhadap vendor** (dapat diimplementasikan di atas database relasional SQL, penyimpanan dokumen NoSQL, maupun layanan REST/GraphQL kustom) untuk menggantikan lapisan `Mock*Repository` di aplikasi Flutter **KepompongKu Posyandu** tanpa mengubah kode UI (`presentation/`).

Seluruh nama kolom dan properti JSON menggunakan konvensi **`snake_case`**, tanggal/waktu menggunakan format standar **ISO-8601 UTC/Offset** (`YYYY-MM-DDTHH:mm:ssZ`), dan angka antropometri menggunakan tipe desimal presisi satu angka di belakang koma.

---

## A. Daftar Entity, Spesifikasi Field, & Contoh JSON (`snake_case`)

### 1. `AppUser` (`users`)
Merepresentasikan akun pengguna baik dengan peran **Orang Tua** (`parent`) maupun **Kader/Bidan** (`cadre`).

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` (UUID/ID) | Tidak | Primary key pengguna |
| `role` | `string` (`parent` \| `cadre`) | Tidak | Peran akses pengguna |
| `full_name` | `string` | Tidak | Nama lengkap pengguna |
| `phone` | `string` | Tidak | Nomor WhatsApp/HP terstandar (`08...` / E.164) |
| `cadre_code` | `string` | Ya | Tidak dipakai untuk login (tidak ada di ERD). Login kader memakai `nik` (`PETUGAS.nik_petugas`) |
| `nik` | `string` (16 digit) | Ya | NIK petugas; wajib untuk `cadre` dan menjadi identitas login kader |
| `avatar_url` | `string` | Ya | URL foto profil (opsional) |
| `posyandu_id` | `string` | Ya | Referensi ke `posyandu.id` aktif |
| `is_sip_verified` | `boolean` | Tidak | Status verifikasi SIP/penugasan Puskesmas |

```json
{
  "id": "usr-cadre-01",
  "role": "cadre",
  "full_name": "Bidan Siti Aminah",
  "phone": "081322004412",
  "cadre_code": "KDR-3204-0012",
  "nik": "3204125508900012",
  "avatar_url": null,
  "posyandu_id": "psy-melati-03",
  "is_sip_verified": true
}
```

---

### 2. `Posyandu` (`posyandu_units`)
Merepresentasikan unit pangkalan Posyandu atau Poskesdes di tingkat RW/Kelurahan.

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key unit Posyandu |
| `name` | `string` | Tidak | Nama resmi Posyandu |
| `address` | `string` | Tidak | Alamat lengkap balai/lokasi |
| `rw` | `string` | Tidak | Wilayah RW (mis. `RW 05`) |
| `kelurahan` | `string` | Tidak | Nama kelurahan/desa |
| `assigned_midwife_name` | `string` | Tidak | Nama Bidan Pembina penanggung jawab |

```json
{
  "id": "psy-melati-03",
  "name": "Posyandu Balita Melati 03",
  "address": "Balai Warga RW 05, Kel. Mekarwangi",
  "rw": "RW 05",
  "kelurahan": "Mekarwangi",
  "assigned_midwife_name": "Bidan Siti Fatimah, Amd.Keb"
}
```

---

### 3. `Child` (`children`)
Merepresentasikan data identitas balita beserta *snapshot* pengukuran terakhir untuk akses cepat pada Beranda Orang Tua.

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key balita |
| `parent_id` | `string` | Tidak | Foreign key ke `users.id` (`role = parent`) |
| `mother_name` | `string` | Tidak | Nama ibu/wali untuk tampilan cepat antrean |
| `full_name` | `string` | Tidak | Nama lengkap balita |
| `birth_date` | `string` (ISO Date) | Tidak | Tanggal lahir (`YYYY-MM-DD`) |
| `gender` | `string` (`male` \| `female`) | Tidak | Jenis kelamin balita |
| `nik` | `string` (16 digit) | Ya | NIK anak (opsional saat bayi baru lahir) |
| `photo_url` | `string` | Ya | URL foto balita |
| `last_weight_kg` | `number` | Ya | Berat badan pemeriksaan terakhir (kg) |
| `prev_weight_kg` | `number` | Ya | Berat badan satu sesi sebelumnya (kg) |
| `last_height_cm` | `number` | Ya | Tinggi/panjang badan terakhir (cm) |
| `prev_height_cm` | `number` | Ya | Tinggi/panjang badan sebelumnya (cm) |
| `last_head_circumference_cm` | `number` | Ya | Lingkar kepala terakhir (cm) |
| `prev_head_circumference_cm` | `number` | Ya | Lingkar kepala sebelumnya (cm) |
| `last_upper_arm_circumference_cm` | `number` | Ya | Lingkar lengan atas / LiLA terakhir (cm) |
| `last_examined_at` | `string` (ISO DateTime) | Ya | Waktu pemeriksaan terakhir |
| `last_examined_posyandu` | `string` | Tidak | Nama Posyandu tempat periksa terakhir |
| `kms_status` | `string` (`garis_hijau` \| `garis_kuning` \| `perlu_perhatian`) | Tidak | Status KMS terakhir |

```json
{
  "id": "child-rayyan-01",
  "parent_id": "usr-parent-01",
  "mother_name": "Nurul Aini",
  "full_name": "Rayyan Al-Fatih",
  "birth_date": "2022-05-14T00:00:00.000",
  "gender": "male",
  "nik": "3204121405220021",
  "photo_url": null,
  "last_weight_kg": 12.4,
  "prev_weight_kg": 12.1,
  "last_height_cm": 88.5,
  "prev_height_cm": 87.5,
  "last_head_circumference_cm": 48.2,
  "prev_head_circumference_cm": 47.8,
  "last_upper_arm_circumference_cm": 15.0,
  "last_examined_at": "2024-05-12T00:00:00.000",
  "last_examined_posyandu": "Posyandu Melati",
  "kms_status": "garis_hijau"
}
```

---

### 4. `PosyanduSession` (`posyandu_sessions`)
Merepresentasikan jadwal pelaksanaan sesi bulanan Posyandu.

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key sesi |
| `posyandu_id` | `string` | Tidak | Foreign key ke `posyandu_units.id` |
| `title` | `string` | Tidak | Judul kegiatan sesi |
| `date` | `string` (ISO Date) | Tidak | Tanggal pelaksanaan sesi |
| `start_time` | `string` (`HH:mm`) | Tidak | Jam mulai pelayanan |
| `end_time` | `string` (`HH:mm`) | Tidak | Jam selesai pelayanan |
| `location` | `string` | Tidak | Lokasi spesifik pelaksanaan |
| `services` | `array<string>` | Tidak | Daftar agenda/layanan terjadwal |
| `status` | `string` (`active` \| `upcoming` \| `finished`) | Tidak | Status sesi |
| `target_count` | `integer` | Tidak | Jumlah sasaran balita |
| `attended_count` | `integer` | Tidak | Jumlah balita hadir |
| `registered_parent_count` | `integer` | Tidak | Jumlah orang tua daftar ulang |
| `auto_reminder_enabled` | `boolean` | Tidak | Status pengingat otomatis WhatsApp H-2 |
| `on_duty_cadres` | `string` | Tidak | Ringkasan petugas piket sesi |

```json
{
  "id": "ses-2024-05-16",
  "posyandu_id": "psy-melati-03",
  "title": "Posyandu Balita Melati 03",
  "date": "2024-05-16T00:00:00.000",
  "start_time": "08:30",
  "end_time": "11:30",
  "location": "Balai Warga RW 05, Mekarwangi",
  "services": [
    "Penimbangan rutin",
    "Imunisasi DPT & Campak",
    "Pembagian PMT Puding Kelor"
  ],
  "status": "active",
  "target_count": 35,
  "attended_count": 24,
  "registered_parent_count": 24,
  "auto_reminder_enabled": true,
  "on_duty_cadres": "Bidan Siti & Kader Nita"
}
```

---

### 5. `QueueEntry` (`queue_entries`)
Merepresentasikan nomor antrean balita pada satu sesi Posyandu tertentu.

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key antrean |
| `session_id` | `string` | Tidak | Foreign key ke `posyandu_sessions.id` |
| `child_id` | `string` | Tidak | Foreign key ke `children.id` |
| `child_name` | `string` | Tidak | Denormalisasi/view nama balita |
| `child_gender` | `string` (`male` \| `female`) | Tidak | Jenis kelamin balita |
| `child_age_months` | `integer` | Tidak | Usia balita saat sesi (bulan) |
| `child_nik_masked` | `string` | Ya | NIK tersamar (`320412••••••0021`) |
| `mother_name` | `string` | Tidak | Nama ibu kandung/wali |
| `queue_number` | `integer` | Tidak | Nomor urut antrean sesi (`1..N`) |
| `status` | `string` (`menunggu` \| `diperiksa` \| `selesai`) | Tidak | Status alur Meja 1–5 |
| `last_weight_kg` | `number` | Ya | BB sesi sebelumnya (acuan selisih) |
| `last_length_cm` | `number` | Ya | TB/PB sesi sebelumnya |
| `last_head_circumference_cm` | `number` | Ya | LK sesi sebelumnya |
| `scheduled_service` | `string` | Ya | Layanan terjadwal sesi ini |
| `scheduled_immunization` | `string` | Ya | Vaksin terjadwal sesi ini |
| `estimated_wait` | `string` | Ya | Estimasi waktu tunggu |
| `arrival_time` | `string` | Ya | Waktu kedatangan aktual |
| `result_summary` | `string` | Ya | Ringkasan hasil setelah `selesai` |
| `kms_status` | `string` | Ya | Status KMS hasil pemeriksaan |

```json
{
  "id": "q-14",
  "session_id": "ses-2024-05-16",
  "child_id": "child-rayyan-01",
  "child_name": "Rayyan Al-Fatih",
  "child_gender": "male",
  "child_age_months": 24,
  "child_nik_masked": "320412••••••0021",
  "mother_name": "Nurul Aini",
  "queue_number": 14,
  "status": "diperiksa",
  "last_weight_kg": 12.1,
  "last_length_cm": 87.5,
  "last_head_circumference_cm": 47.8,
  "scheduled_service": "Vitamin A & Antropometri",
  "scheduled_immunization": "Campak Rubella Lanjutan (Usia 24 Bln)",
  "estimated_wait": null,
  "arrival_time": "08:35 WIB",
  "result_summary": null,
  "kms_status": null
}
```

---

### 6. `Examination` (`examinations`)
Merepresentasikan hasil pencatatan Meja 2–4 (antropometri, imunisasi, suplemen, konseling, maupun draft).

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key pemeriksaan |
| `child_id` | `string` | Tidak | Foreign key ke `children.id` |
| `session_id` | `string` | Tidak | Foreign key ke `posyandu_sessions.id` |
| `session_date` | `string` (ISO Date) | Tidak | Tanggal sesi pemeriksaan |
| `queue_entry_id` | `string` | Tidak | Foreign key unik ke `queue_entries.id` |
| `weight_kg` | `number` | Tidak | Berat badan terukur (kg) |
| `prev_weight_kg` | `number` | Ya | Berat badan acuan bulan lalu (kg) |
| `height_cm` | `number` | Tidak | Tinggi/panjang badan terukur (cm) |
| `prev_height_cm` | `number` | Ya | Tinggi/panjang badan bulan lalu (cm) |
| `head_circumference_cm` | `number` | Tidak | Lingkar kepala terukur (cm) |
| `upper_arm_circumference_cm` | `number` | Tidak | Lingkar lengan atas / LiLA (cm) |
| `immunization_given` | `string` | Ya | Nama imunisasi yang diberikan (`null` bila tidak ada) |
| `supplements` | `array<string>` (`vitamin_a`, `obat_cacing`) | Tidak | Daftar suplementasi diberikan |
| `cadre_notes` | `string` | Tidak | Catatan konseling kader/bidan |
| `recommendation_note` | `string` | Ya | Arahan rujukan tindak lanjut (untuk `garis_kuning` / `perlu_perhatian`) |
| `kms_status` | `string` (`garis_hijau` \| `garis_kuning` \| `perlu_perhatian`) | Tidak | Penilaian kurva KMS |
| `lk_status` | `string` (`normosefal` \| `mikrosefal` \| `makrosefal`) | Tidak | Klasifikasi lingkar kepala |
| `lila_status` | `string` (`pita_hijau` \| `pita_kuning` \| `pita_merah`) | Tidak | Klasifikasi pita LiLA |
| `examined_by` | `array<string>` | Tidak | Nama petugas pemeriksa |
| `is_draft` | `boolean` | Tidak | `true` bila simpan sementara, `false` bila final |
| `created_at` | `string` (ISO DateTime) | Tidak | Timestamp pencatatan |

```json
{
  "id": "exam-may-rayyan",
  "child_id": "child-rayyan-01",
  "child_name": "Rayyan Al-Fatih",
  "child_age_months": 24,
  "mother_name": "Nurul Aini",
  "child_nik_masked": "320412••••••0021",
  "session_id": "ses-2024-05-16",
  "session_date": "2024-05-16T00:00:00.000",
  "queue_entry_id": "q-14",
  "weight_kg": 12.4,
  "prev_weight_kg": 12.1,
  "height_cm": 88.5,
  "prev_height_cm": 87.5,
  "head_circumference_cm": 48.2,
  "upper_arm_circumference_cm": 15.0,
  "immunization_given": "Campak Rubella Lanjutan",
  "supplements": ["vitamin_a"],
  "cadre_notes": "Pertumbuhan anak sangat baik sesuai kurva WHO.",
  "recommendation_note": null,
  "kms_status": "garis_hijau",
  "lk_status": "normosefal",
  "lila_status": "pita_hijau",
  "examined_by": ["Bidan Siti", "Kader Nita"],
  "is_draft": false,
  "created_at": "2024-05-16T09:30:00.000"
}
```

---

### 7. `ImmunizationRecord` (`immunization_records`)
Merepresentasikan jadwal dan pencapaian tiap dosis imunisasi dasar lengkap & booster Kemenkes per balita.

| Field JSON | Tipe | Nullable | Keterangan |
|---|---|---|---|
| `id` | `string` | Tidak | Primary key rekam imunisasi |
| `child_id` | `string` | Tidak | Foreign key ke `children.id` |
| `name` | `string` | Tidak | Nama vaksin (mis. `Hepatitis B (HB-0)`) |
| `description` | `string` | Tidak | Keterangan usia & manfaat |
| `recommended_age_months` | `integer` | Tidak | Usia rekomendasi pemberian (bulan) |
| `done_date` | `string` (ISO Date) | Ya | Tanggal pelaksanaan (`null` jika belum) |
| `badge_text` | `string` | Ya | Label lencana UI (`12 Feb 2022`, `Lengkap`, `Bulan Ini`) |
| `upcoming_schedule_note` | `string` | Ya | Keterangan jadwal di kartu beranda |
| `status` | `string` (`selesai` \| `bulan_ini` \| `mendatang`) | Tidak | Status tahapan imunisasi |

```json
{
  "id": "imm-rayyan-6",
  "child_id": "child-rayyan-01",
  "name": "Campak Rubella Lanjutan",
  "description": "Usia 24 Bulan • Rekomendasi Posyandu",
  "recommended_age_months": 24,
  "done_date": null,
  "badge_text": "Bulan Ini",
  "upcoming_schedule_note": "Jadwal: Usia 24 Bulan (Bulan Depan)",
  "status": "bulan_ini"
}
```

---

### 8. Entity Pendukung Grafik & Rekapitulasi
- **`GrowthPoint`**: `{ "age_months": 24, "value": 12.4 }`
- **`WhoBandPoint`**: `{ "age_months": 24, "min": 9.7, "max": 15.3 }`
- **`CadreMonthlySummary`**: `{ "examined_count": 142, "sessions_done": 2, "sync_percent": 100 }`
- **`HistorySummary`**: `{ "total_examined": 142, "normal_count": 128, "monitoring_count": 14, "vaccine_count": 45, "month": "Bulan Mei 2024" }`
- **`SyncStatus`**: `{ "last_synced_at": "2024-05-16T11:42:00.000", "state": "synced", "sync_time_label": "Hari ini, 11:42 WIB (Otomatis)" }`

---

## B. Usulan Skema Tabel / Koleksi & Relasi

```mermaid
erDiagram
  POSYANDU_UNITS ||--o{ USERS : "menugaskan kader / menaungi wali"
  USERS ||--o{ CHILDREN : "parent_id (1 orang tua memiliki >=1 anak)"
  POSYANDU_UNITS ||--o{ POSYANDU_SESSIONS : "posyandu_id (1 posyandu memiliki banyak sesi)"
  POSYANDU_SESSIONS ||--o{ QUEUE_ENTRIES : "session_id (1 sesi memiliki banyak antrean)"
  CHILDREN ||--o{ QUEUE_ENTRIES : "child_id"
  QUEUE_ENTRIES ||--o| EXAMINATIONS : "queue_entry_id (1 antrean menghasilkan <=1 pemeriksaan)"
  CHILDREN ||--o{ EXAMINATIONS : "child_id (deret waktu pertumbuhan)"
  CHILDREN ||--o{ IMMUNIZATION_RECORDS : "child_id (timeline 6+ imunisasi wajib)"
```

### Indeks & Constraint Penting
1. `users.phone` **UNIQUE** (untuk login Orang Tua).
2. `users.cadre_code` & `users.nik` **UNIQUE NULLABLE** (untuk login Kader/Bidan).
3. `queue_entries(session_id, child_id)` **UNIQUE** (mencegah satu anak terdaftar ganda pada sesi yang sama saat *Daftar Ulang Kunjungan*).
4. `queue_entries(session_id, queue_number)` **UNIQUE** (menjaga nomor urut antrean tidak bentrok).
5. `examinations.queue_entry_id` **UNIQUE** (memastikan *Simpan Sementara* / *Simpan & Selesaikan* bersifat idempoten/`upsert`).

---

## C. Kontrak Operasi per Repository

| Repository (`domain/`) | Operasi / Metode | Kebutuhan Query / Endpoint Backend |
|---|---|---|
| `AuthRepository` | `restoreSession`, `loginParent`, `loginCadre`, `logout` | Autentikasi kredensial, validasi penugasan `posyandu_id` kader, penerbitan & pencabutan token sesi. |
| `PosyanduRepository` | `getPosyanduList`, `getPosyanduById` | Membaca katalog unit Posyandu/Poskesdes aktif di wilayah Puskesmas. |
| `ChildRepository` | `getChildrenByParent`, `getChildById`, `getWhatsappReminderEnabled`, `setWhatsappReminderEnabled`, `reRegisterNextVisit` | Daftar anak milik `parent_id`, toggle preferensi pengingat H-2, serta *upsert* pendaftaran antrean sesi berikutnya. |
| `GrowthRepository` | `getWeightHistory`, `getHeightHistory`, `getWhoWeightBand`, `getWhoHeightBand` | Proyeksi deret waktu `examinations` (`is_draft = false`) per usia bulan & pembacaan tabel referensi koridor WHO per gender. |
| `ImmunizationRepository` | `getImmunizationsByChild`, `getNextUpcomingImmunization`, `getSessionVaccineOptions` | Membaca timeline `immunization_records` anak serta master pilihan vaksin Meja 4. |
| `SessionRepository` | `getSessionsByMonth`, `getActiveOrNextSession`, `createSession` | Filter jadwal per bulan (`year`, `month`), pencarian sesi terdekat, dan penambahan jadwal Posyandu baru oleh kader. |
| `QueueRepository` | `getQueue`, `watchQueue`, `getQueueEntryById`, `getChildQueueEntry`, `callQueue`, `updateQueueStatus` | Daftar & stream *real-time* antrean sesi aktif, transisi `menunggu` → `diperiksa` → `selesai`. |
| `ExaminationRepository` | `getDraftOrExistingByQueueId`, `saveExamination` | Transaksi penyimpanan draft atau penyelesaian pemeriksaan (sekaligus memperbarui status `queue_entries`, *snapshot* `children`, dan antrean sinkronisasi e-PPGBM). |
| `HistoryRepository` | `getMonthlySummary`, `getExaminations` | Agregasi capaian bulanan (total, normal, pantauan, vaksin) serta pencarian/filter riwayat lintas sesi. |
| `CadreAccountRepository` | `getMonthlyPerformance`, `updateActivePosko`, `updateProfileAndPhone`, `changePassword`, `get/setSessionNotificationEnabled` | Manajemen profil kader, perpindahan posko aktif, ringkasan kinerja, dan preferensi notifikasi sesi. |
| `ParentRegistrationRepository` | `registerParentAndChild` | Transaksi atomik pembuatan akun `users` (`role = parent`) + `children` + pengiriman kredensial WhatsApp perdana. |

---

## D. Aturan Akses per Peran (RBAC / Row-Level Access Control)

1. **Publik / Belum Terautentikasi**:
   - Hanya dapat membaca daftar nama unit Posyandu dasar untuk layar pemilihan pangkalan kader dan memanggil operasi login.
   - **Tidak ada endpoint registrasi mandiri untuk Orang Tua**; pembuatan akun Orang Tua wajib melalui sesi terautentikasi peran `cadre`.
2. **Peran Orang Tua (`role = parent`)**:
   - **Read**: Hanya diizinkan membaca baris `children`, `examinations`, `immunization_records`, dan `queue_entries` di mana `children.parent_id == auth.user_id`.
   - **Read**: Hanya diizinkan membaca `posyandu_units` dan `posyandu_sessions` milik `posyandu_id` tempat anaknya terdaftar.
   - **Write**: Hanya diizinkan memperbarui preferensi pengingat WhatsApp milik sendiri serta membuat/memastikan pendaftaran kunjungan (`queue_entries`) untuk anak kandungnya sendiri pada sesi `active`/`upcoming`.
   - **Dilarang** membaca data anak orang tua lain, mengubah hasil pemeriksaan antropometri, atau mengakses rute/operasi rekapitulasi Kader.
3. **Peran Kader / Bidan (`role = cadre`)**:
   - **Read & Write Terbatas Wilayah**: Hanya diizinkan membaca/menulis `posyandu_sessions`, `queue_entries`, `examinations`, serta mendaftarkan `users` (`parent`) + `children` pada `posyandu_id` yang termasuk dalam daftar penugasan resmi petugas tersebut.
   - **Audit Trail**: Setiap baris `examinations` wajib merekam identitas petugas pemeriksa (`examined_by` / `created_by_user_id`) dan `created_at` untuk keperluan pelaporan resmi **e-PPGBM** dan **SATUSEHAT Kementerian Kesehatan RI**.

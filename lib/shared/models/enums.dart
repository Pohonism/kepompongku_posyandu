/// Enum bersama untuk peran, status Posyandu, pertumbuhan KMS, dan chip UI.
enum UserRole {
  parent('parent', 'Orang Tua'),
  cadre('cadre', 'Kader / Bidan');

  const UserRole(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static UserRole fromJson(String raw) {
    return UserRole.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => UserRole.parent,
    );
  }
}

enum Gender {
  male('male', 'Laki-laki', 'L'),
  female('female', 'Perempuan', 'P');

  const Gender(this.jsonValue, this.label, this.shortCode);
  final String jsonValue;
  final String label;
  final String shortCode;

  static Gender fromJson(String raw) {
    return Gender.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => Gender.male,
    );
  }
}

enum SessionStatus {
  active('active', 'Sedang Aktif'),
  upcoming('upcoming', 'Mendatang'),
  finished('finished', 'Selesai');

  const SessionStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static SessionStatus fromJson(String raw) {
    return SessionStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => SessionStatus.upcoming,
    );
  }
}

enum QueueStatus {
  menunggu('menunggu', 'Menunggu'),
  diperiksa('diperiksa', 'Sedang Diperiksa'),
  selesai('selesai', 'Selesai');

  const QueueStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static QueueStatus fromJson(String raw) {
    return QueueStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => QueueStatus.menunggu,
    );
  }
}

enum Supplement {
  vitaminA(
    'vitamin_a',
    'Vitamin A (Kapsul Merah 200.000 IU)',
    'Vitamin A Kapsul Merah',
    'Periode Bulan Vitamin A (Februari / Agustus)',
  ),
  obatCacing(
    'obat_cacing',
    'Obat Cacing (Albendazole)',
    'Obat Cacing Albendazole',
    'Diberikan setiap 6 bulan (Usia > 12 Bln)',
  );

  const Supplement(
    this.jsonValue,
    this.title,
    this.shortTitle,
    this.periodNote,
  );
  final String jsonValue;
  final String title;
  final String shortTitle;
  final String periodNote;

  static Supplement fromJson(String raw) {
    return Supplement.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => Supplement.vitaminA,
    );
  }
}

enum GrowthStatus {
  garisHijau('garis_hijau', 'Garis Hijau'),
  garisKuning('garis_kuning', 'Garis Kuning'),
  perluPerhatian('perlu_perhatian', 'Perlu Perhatian');

  const GrowthStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static GrowthStatus fromJson(String raw) {
    return GrowthStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => GrowthStatus.garisHijau,
    );
  }
}

enum HeadCircumferenceStatus {
  normosefal('normosefal', 'Normosefal'),
  mikrosefal('mikrosefal', 'Mikrosefal'),
  makrosefal('makrosefal', 'Makrosefal');

  const HeadCircumferenceStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static HeadCircumferenceStatus fromJson(String raw) {
    return HeadCircumferenceStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => HeadCircumferenceStatus.normosefal,
    );
  }
}

enum LilaStatus {
  pitaHijau('pita_hijau', 'Pita Hijau (Gizi Baik)'),
  pitaKuning('pita_kuning', 'Pita Kuning (Waspada)'),
  pitaMerah('pita_merah', 'Pita Merah (Gizi Kurang)');

  const LilaStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static LilaStatus fromJson(String raw) {
    return LilaStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => LilaStatus.pitaHijau,
    );
  }
}

enum ImmunizationStatus {
  selesai('selesai', 'Selesai'),
  bulanIni('bulan_ini', 'Bulan Ini'),
  mendatang('mendatang', 'Mendatang');

  const ImmunizationStatus(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static ImmunizationStatus fromJson(String raw) {
    return ImmunizationStatus.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => ImmunizationStatus.mendatang,
    );
  }
}

enum SyncState {
  synced('synced', 'Tersinkronisasi'),
  syncing('syncing', 'Menyinkronkan...'),
  pending('pending', 'Menunggu Sinkronisasi'),
  failed('failed', 'Gagal Sinkronisasi');

  const SyncState(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static SyncState fromJson(String raw) {
    return SyncState.values.firstWhere(
      (e) => e.jsonValue == raw,
      orElse: () => SyncState.synced,
    );
  }
}

/// Varian wajib untuk `StatusChip` sesuai spesifikasi komponen reusable.
enum StatusChipVariant {
  terdaftar('Terdaftar'),
  menunggu('Menunggu'),
  diperiksa('Sedang Diperiksa'),
  selesai('Selesai'),
  pantauan('Pantauan Gizi'),
  mendatang('Mendatang'),
  sedangAktif('Sedang Aktif');

  const StatusChipVariant(this.defaultLabel);
  final String defaultLabel;
}

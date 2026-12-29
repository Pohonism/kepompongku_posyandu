enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromName(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'production' || 'prod' => AppEnvironment.production,
      'staging' || 'stage' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
  }
}

/// Konfigurasi aplikasi terpusat untuk koneksi Supabase & mode pengembangan.
///
/// Jalankan terhubung ke Supabase menggunakan file `env.json`:
/// `flutter run --dart-define-from-file=env.json`
/// atau lewat argumen langsung:
/// `flutter run --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...`
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ddeyuviyjrrqwdtotcgx.supabase.co',
  );

  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static const String _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get supabasePublishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _anonKey;

  static const bool _hasSupabaseKey =
      bool.hasEnvironment('SUPABASE_PUBLISHABLE_KEY') ||
      bool.hasEnvironment('SUPABASE_ANON_KEY');

  /// Otomatis bernilai `false` (memakai database Supabase asli) bila
  /// `SUPABASE_PUBLISHABLE_KEY` diberikan, atau dapat dipaksa lewat
  /// `--dart-define=USE_MOCK_DATA=true/false`.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: !_hasSupabaseKey,
  );

  static const String _rawEnvironment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static AppEnvironment get environment =>
      AppEnvironment.fromName(_rawEnvironment);

  /// Tanggal referensi simulasi Orang Tua (mode Mock: 14 Mei 2024).
  static final DateTime mockParentReferenceDate = DateTime(2024, 5, 14, 8, 30);

  /// Tanggal referensi simulasi Kader (mode Mock: 16 Mei 2024).
  static final DateTime mockCadreReferenceDate = DateTime(2024, 5, 16, 11, 42);

  /// Tanggal acuan aktif untuk layar Orang Tua (`DateTime.now()` saat memakai Supabase).
  static DateTime get parentReferenceDate =>
      useMockData ? mockParentReferenceDate : DateTime.now();

  /// Tanggal acuan aktif untuk layar Kader (`DateTime.now()` saat memakai Supabase).
  static DateTime get cadreReferenceDate =>
      useMockData ? mockCadreReferenceDate : DateTime.now();
}

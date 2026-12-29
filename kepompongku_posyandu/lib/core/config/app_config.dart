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

/// Konfigurasi aplikasi terpusat tanpa rahasia/API key di kode sumber.
///
/// Nilai dapat di-override melalui `--dart-define`:
/// `flutter run --dart-define=USE_MOCK_DATA=false --dart-define=API_BASE_URL=https://...`
abstract final class AppConfig {
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.kepompongku-posyandu.example.id/v1',
  );

  static const String _rawEnvironment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static AppEnvironment get environment =>
      AppEnvironment.fromName(_rawEnvironment);

  /// Tanggal referensi simulasi Orang Tua (H-2 sebelum Kamis, 16 Mei 2024)
  /// agar kalkulasi hitung mundur dinamis menghasilkan "2 Hari Lagi".
  static final DateTime mockParentReferenceDate = DateTime(2024, 5, 14, 8, 30);

  /// Tanggal referensi simulasi Kader (Hari-H sesi Kamis, 16 Mei 2024)
  /// agar kalkulasi hitung mundur sesi 28 Mei 2024 menghasilkan "12 Hari Lagi".
  static final DateTime mockCadreReferenceDate = DateTime(2024, 5, 16, 11, 42);
}

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

/// Konfigurasi aplikasi terpusat.
///
/// Kredensial Supabase dibaca secara otomatis dari environment variables
/// (`env.json`, `.env`, atau Vercel Environment Variables melalui `--dart-define`)
/// dan bersifat privat agar tidak pernah terekspos ke UI maupun console log.
abstract final class AppConfig {
  static const List<String> _legacyPrefKeys = <String>[
    'kepompongku_runtime_supabase_url',
    'kepompongku_runtime_supabase_key',
    'kepompongku_runtime_force_mock',
    'kepompongku_v2_runtime_supabase_url',
    'kepompongku_v2_runtime_supabase_key',
    'kepompongku_v2_runtime_force_mock',
  ];

  static const String _rawSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _rawNextSupabaseUrl = String.fromEnvironment(
    'NEXT_PUBLIC_SUPABASE_URL',
  );
  static const String _rawViteSupabaseUrl = String.fromEnvironment(
    'VITE_SUPABASE_URL',
  );

  static const String _rawPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _rawAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _rawNextPublishableKey = String.fromEnvironment(
    'NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _rawNextAnonKey = String.fromEnvironment(
    'NEXT_PUBLIC_SUPABASE_ANON_KEY',
  );
  static const String _rawViteAnonKey = String.fromEnvironment(
    'VITE_SUPABASE_ANON_KEY',
  );

  static String get _supabaseUrl {
    if (_rawSupabaseUrl.trim().isNotEmpty) return _rawSupabaseUrl.trim();
    if (_rawNextSupabaseUrl.trim().isNotEmpty) {
      return _rawNextSupabaseUrl.trim();
    }
    return _rawViteSupabaseUrl.trim();
  }

  static String get _supabasePublishableKey {
    if (_rawPublishableKey.trim().isNotEmpty) return _rawPublishableKey.trim();
    if (_rawAnonKey.trim().isNotEmpty) return _rawAnonKey.trim();
    if (_rawNextPublishableKey.trim().isNotEmpty) {
      return _rawNextPublishableKey.trim();
    }
    if (_rawNextAnonKey.trim().isNotEmpty) return _rawNextAnonKey.trim();
    return _rawViteAnonKey.trim();
  }

  static bool get hasCompileTimeSupabaseKey =>
      _supabaseUrl.isNotEmpty && _supabasePublishableKey.isNotEmpty;

  static const bool _compileTimeUseMock = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: false,
  );

  static bool _supabaseInitialized = false;

  static bool get _isFlutterTest => Zone.current[#test.invoker] != null;

  static bool get isSupabaseInitialized => _supabaseInitialized;

  /// Bernilai `false` (memakai server database utama) apabila kredensial
  /// environment tersedia dan `Supabase.initialize` telah aktif.
  static bool get useMockData {
    if (_isFlutterTest) return true;
    if (!_compileTimeUseMock &&
        hasCompileTimeSupabaseKey &&
        _supabaseInitialized) {
      return false;
    }
    return true;
  }

  /// Menginisialisasi koneksi backend dari environment variables tanpa
  /// mencatat URL/key ke console log (`debug: false`).
  static Future<void> initializeBackend() async {
    if (_isFlutterTest) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in _legacyPrefKeys) {
        if (prefs.containsKey(key)) {
          await prefs.remove(key);
        }
      }
    } catch (_) {
      // Abaikan bila storage lokal tidak tersedia.
    }

    final shouldConnect = !_compileTimeUseMock && hasCompileTimeSupabaseKey;

    if (shouldConnect && !_supabaseInitialized) {
      try {
        await Supabase.initialize(
          url: _supabaseUrl,
          publishableKey: _supabasePublishableKey,
          debug: false,
        );
        _supabaseInitialized = true;
      } catch (_) {
        try {
          Supabase.instance.client;
          _supabaseInitialized = true;
        } catch (_) {
          _supabaseInitialized = false;
        }
      }
    }
  }

  /// Mengecek keterhubungan ke server secara senyap tanpa membocorkan
  /// detail URL, endpoint, maupun kredensial.
  static Future<bool> checkServerConnection() async {
    if (_isFlutterTest || useMockData || !_supabaseInitialized) {
      return false;
    }
    try {
      await Supabase.instance.client
          .from('posyandu_units')
          .select('id')
          .limit(1)
          .timeout(const Duration(seconds: 4));
      return true;
    } catch (_) {
      return false;
    }
  }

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

  /// Tanggal acuan aktif untuk layar Orang Tua (`DateTime.now()` saat terhubung ke server).
  static DateTime get parentReferenceDate =>
      useMockData ? mockParentReferenceDate : DateTime.now();

  /// Tanggal acuan aktif untuk layar Kader (`DateTime.now()` saat terhubung ke server).
  static DateTime get cadreReferenceDate =>
      useMockData ? mockCadreReferenceDate : DateTime.now();
}

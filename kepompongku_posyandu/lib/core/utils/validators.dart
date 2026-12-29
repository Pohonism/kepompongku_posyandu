import '../l10n/app_strings.dart';

/// Validator input formulir berbahasa Indonesia untuk Auth, Pemeriksaan, dan Registrasi.
abstract final class AppValidators {
  static final RegExp _indonesianPhoneRegex = RegExp(
    r'^(?:\+62|62|0)8[1-9][0-9]{7,11}$',
  );
  static final RegExp _digitsOnlyRegex = RegExp(r'^[0-9]+$');

  static String? requiredField(String? value, {String? customMessage}) {
    if (value == null || value.trim().isEmpty) {
      return customMessage ?? AppStrings.errRequiredField;
    }
    return null;
  }

  /// Validasi nomor WhatsApp/HP Indonesia (`08...` atau `+628...`).
  static String? indonesianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errRequiredField;
    }
    final sanitized = value.replaceAll(RegExp(r'[\s\-]'), '');
    if (!_indonesianPhoneRegex.hasMatch(sanitized)) {
      return AppStrings.errInvalidPhone;
    }
    return null;
  }

  /// Kata sandi minimal 6 karakter.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errRequiredField;
    }
    if (value.length < 6) {
      return AppStrings.errPasswordMinLength;
    }
    return null;
  }

  static final RegExp _nikRegex = RegExp(r'^[0-9]{16}$');

  static final RegExp _separatorRegex = RegExp(r'[\s\-_./]');

  /// Menormalkan NIK petugas (16 digit). Spasi/pemisah dibuang.
  /// Mengembalikan `null` bila bukan 16 digit angka.
  static String? normalizeCadreIdentifier(String? value) {
    if (value == null) return null;
    final compact = value.replaceAll(_separatorRegex, '');
    return _nikRegex.hasMatch(compact) ? compact : null;
  }

  /// Login kader memakai NIK petugas 16 digit (ERD: PETUGAS.nik_petugas).
  static String? cadreIdentifier(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errRequiredField;
    }
    if (normalizeCadreIdentifier(value) == null) {
      return AppStrings.errCadreIdentifierRequired;
    }
    return null;
  }

  /// NIK balita opsional; bila diisi wajib 16 digit angka.
  static String? optionalNik(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final trimmed = value.trim();
    if (trimmed.length != 16 || !_digitsOnlyRegex.hasMatch(trimmed)) {
      return AppStrings.errNikLength;
    }
    return null;
  }

  static double? parseDecimal(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return double.tryParse(raw.trim().replaceAll(',', '.'));
  }

  static String? weightKg(String? raw) {
    final val = parseDecimal(raw);
    if (val == null) return AppStrings.errInvalidNumber;
    if (val < 1.5 || val > 35.0) return AppStrings.errWeightRange;
    return null;
  }

  static String? heightCm(String? raw) {
    final val = parseDecimal(raw);
    if (val == null) return AppStrings.errInvalidNumber;
    if (val < 35.0 || val > 130.0) return AppStrings.errHeightRange;
    return null;
  }

  static String? headCircumferenceCm(String? raw) {
    final val = parseDecimal(raw);
    if (val == null) return AppStrings.errInvalidNumber;
    if (val < 25.0 || val > 60.0) return AppStrings.errHeadCircRange;
    return null;
  }

  static String? upperArmCircumferenceCm(String? raw) {
    final val = parseDecimal(raw);
    if (val == null) return AppStrings.errInvalidNumber;
    if (val < 6.0 || val > 28.0) return AppStrings.errLilaRange;
    return null;
  }
}

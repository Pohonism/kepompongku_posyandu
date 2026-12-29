import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Pemetaan token tipografi KepompongKu Posyandu dari `DESIGN.md`.
///
/// Display & Headline menggunakan `Plus Jakarta Sans`, Body & Control menggunakan
/// `Inter` (font lokal di `assets/fonts`, tanpa unduhan internet). Seluruh teks isi utama menjaga batas minimum 16sp untuk keterbacaan
/// lapangan.
abstract final class AppTypography {
  static const String _jakarta = 'PlusJakartaSans';
  static const String _inter = 'Inter';

  static const TextStyle displayLg = TextStyle(
    fontFamily: _jakarta,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    height: 40 / 32,
    letterSpacing: -0.64, // -0.02em
    color: AppColors.textPrimary,
  );

  static const TextStyle displayNumber = TextStyle(
    fontFamily: _jakarta,
    fontSize: 36,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    height: 44 / 36,
    letterSpacing: -0.36, // -0.01em
    color: AppColors.textPrimary,
  );

  static const TextStyle displayNumberSm = TextStyle(
    fontFamily: _jakarta,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    height: 36 / 28,
    letterSpacing: -0.28, // -0.01em
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: _jakarta,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    height: 32 / 24,
    letterSpacing: -0.24, // -0.01em
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineSm = TextStyle(
    fontFamily: _jakarta,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    height: 28 / 20,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: _inter,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    height: 28 / 18,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMdMedium = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    height: 20 / 16,
    letterSpacing: 0.16, // 0.01em
    color: AppColors.textPrimary,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    height: 20 / 14,
    letterSpacing: 0.28, // 0.02em
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    height: 16 / 12,
    letterSpacing: 0.36, // 0.03em
    color: AppColors.textSecondary,
  );

  static final TextTheme textTheme = TextTheme(
    displayLarge: displayLg,
    displayMedium: displayNumber,
    displaySmall: displayNumberSm,
    headlineLarge: displayLg,
    headlineMedium: headlineMd,
    headlineSmall: headlineSm,
    titleLarge: headlineSm,
    titleMedium: bodyMdMedium,
    titleSmall: labelMd,
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    bodySmall: bodyMd.copyWith(color: AppColors.textSecondary),
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: caption,
  );
}

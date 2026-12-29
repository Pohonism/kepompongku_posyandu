import 'package:flutter/material.dart';

/// Sumber kebenaran warna KepompongKu Posyandu yang diterjemahkan langsung
/// dari frontmatter M3 dan spesifikasi semantik/prose pada `DESIGN.md`.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // 1. Frontmatter Material 3 Tokens (DESIGN.md)
  // ---------------------------------------------------------------------------
  static const Color surface = Color(0xFF121317);
  static const Color surfaceDim = Color(0xFF121317);
  static const Color surfaceBright = Color(0xFF38393D);
  static const Color surfaceContainerLowest = Color(0xFF0D0E12);
  static const Color surfaceContainerLow = Color(0xFF1A1B1F);
  static const Color surfaceContainer = Color(0xFF1E1F23);
  static const Color surfaceContainerHigh = Color(0xFF292A2E);
  static const Color surfaceContainerHighest = Color(0xFF343439);

  static const Color onSurface = Color(0xFFE3E2E7);
  static const Color onSurfaceVariant = Color(0xFFC8C5CC);
  static const Color inverseSurface = Color(0xFFE3E2E7);
  static const Color inverseOnSurface = Color(0xFF2F3034);

  static const Color outline = Color(0xFF919096);
  static const Color outlineVariant = Color(0xFF47464B);
  static const Color surfaceTint = Color(0xFFC7C5D2);

  static const Color primary = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFF2F303A);
  static const Color primaryContainer = Color(0xFFE3E1EF);
  static const Color onPrimaryContainer = Color(0xFF63636F);
  static const Color inversePrimary = Color(0xFF5D5D69);

  static const Color secondary = Color(0xFFC5C2EE);
  static const Color onSecondary = Color(0xFF2E2D4F);
  static const Color secondaryContainer = Color(0xFF47456A);
  static const Color onSecondaryContainer = Color(0xFFB7B4DF);

  static const Color tertiary = Color(0xFFFFFFFF);
  static const Color onTertiary = Color(0xFF00382D);
  static const Color tertiaryContainer = Color(0xFFB7EEDD);
  static const Color onTertiaryContainer = Color(0xFF3A6E61);

  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  static const Color primaryFixed = Color(0xFFE3E1EF);
  static const Color primaryFixedDim = Color(0xFFC7C5D2);
  static const Color onPrimaryFixed = Color(0xFF1A1B24);
  static const Color onPrimaryFixedVariant = Color(0xFF464651);

  static const Color secondaryFixed = Color(0xFFE3DFFF);
  static const Color secondaryFixedDim = Color(0xFFC5C2EE);
  static const Color onSecondaryFixed = Color(0xFF191739);
  static const Color onSecondaryFixedVariant = Color(0xFF444367);

  static const Color tertiaryFixed = Color(0xFFB7EEDD);
  static const Color tertiaryFixedDim = Color(0xFF9CD1C2);
  static const Color onTertiaryFixed = Color(0xFF00201A);
  static const Color onTertiaryFixedVariant = Color(0xFF194F43);

  static const Color background = Color(0xFF121317);
  static const Color onBackground = Color(0xFFE3E2E7);
  static const Color surfaceVariant = Color(0xFF343439);

  // ---------------------------------------------------------------------------
  // 2. Prose Brand, Canvas, & Workflow Semantic Tokens (DESIGN.md)
  // ---------------------------------------------------------------------------
  /// Luminous Lavender-White untuk CTA utama, statistik hero, dan glow fokus.
  static const Color luminousLavender = Color(0xFFE9E7F5);

  /// Teks gelap arang di atas tombol utama `#E9E7F5`.
  static const Color ctaTextDark = Color(0xFF1E1F23);

  /// Muted Periwinkle untuk tab aktif, sub-header, ikon aksi, & border fokus.
  static const Color mutedPeriwinkle = Color(0xFFB8B5E0);

  /// Ethereal Mint untuk capaian selesai & indikator pertumbuhan sehat.
  static const Color etherealMint = Color(0xFFA3D9C9);

  /// Teks primer kontras tinggi di atas kanvas gelap.
  static const Color textPrimary = Color(0xFFF4F3FA);

  /// Teks sekunder / metadata / placeholder.
  static const Color textSecondary = Color(0xFFA9A8B8);

  /// Latar kanvas gradien vertikal: `#1E1F23` -> `#2E3036`.
  static const Color canvasBase = Color(0xFF1E1F23);
  static const Color canvasZenith = Color(0xFF2E3036);

  /// Warna status alur kerja Posyandu & KMS.
  static const Color statusTerdaftar = Color(0xFFC8C5E8);
  static const Color statusDiperiksa = Color(0xFFE8C88A);
  static const Color statusSelesai = Color(0xFFA3D9C9);

  // ---------------------------------------------------------------------------
  // 3. Translucent Glass, Thread, & Luminous Elevation Layers (No Dark Shadows)
  // ---------------------------------------------------------------------------
  static const Color cocoonGlassLow = Color(0x14FFFFFF); // 8% white
  static const Color cocoonGlass = Color(0x1AFFFFFF); // 10% white
  static const Color cocoonGlassHigh = Color(0x1FFFFFFF); // 12% white
  static const Color cocoonBorder = Color(0x26FFFFFF); // 15% white

  static const Color ghostPillFill = Color(0x14FFFFFF); // 8% white
  static const Color ghostPillBorder = Color(0x33FFFFFF); // 20% white

  static const Color inputFill = Color(0x0DFFFFFF); // 5% white
  static const Color inputBorder = Color(0x1FFFFFFF); // 12% white

  static const Color silkThread = Color(0x59FFFFFF); // 35% white

  /// Layer 2 Modal/Dialog: `rgba(35, 37, 43, 0.85)` + border `#E9E7F5 @25%`.
  static const Color modalSurface = Color(0xD923252B);
  static const Color modalBorder = Color(0x40E9E7F5);
  static const Color modalAmbientGlow = Color(0x1FB8B5E0); // 12%

  /// Halo fokus & tombol utama.
  static const Color activeCardGlow = Color(0x38E9E7F5); // 22%
  static const Color focusedInputGlow = Color(0x40B8B5E0); // 25%
  static const Color primaryPillGlow = Color(0x4DE9E7F5); // 30%

  static ColorScheme get darkColorScheme => const ColorScheme(
    brightness: Brightness.dark,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryFixed: primaryFixed,
    primaryFixedDim: primaryFixedDim,
    onPrimaryFixed: onPrimaryFixed,
    onPrimaryFixedVariant: onPrimaryFixedVariant,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    secondaryFixed: secondaryFixed,
    secondaryFixedDim: secondaryFixedDim,
    onSecondaryFixed: onSecondaryFixed,
    onSecondaryFixedVariant: onSecondaryFixedVariant,
    tertiary: tertiary,
    onTertiary: onTertiary,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer,
    tertiaryFixed: tertiaryFixed,
    tertiaryFixedDim: tertiaryFixedDim,
    onTertiaryFixed: onTertiaryFixed,
    onTertiaryFixedVariant: onTertiaryFixedVariant,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: onSurface,
    surfaceDim: surfaceDim,
    surfaceBright: surfaceBright,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: inverseOnSurface,
    inversePrimary: inversePrimary,
    surfaceTint: surfaceTint,
  );
}

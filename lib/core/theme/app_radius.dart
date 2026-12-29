import 'package:flutter/widgets.dart';

/// Token lengkung sudut (shape cocoon) dari `DESIGN.md`.
abstract final class AppRadius {
  static const double sm = 4;
  static const double defaultRadius = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 9999;

  static const double cardBlurSigma = 0; // kartu tanpa blur (ringan)
  static const double modalBlurSigma = 10;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius defaultBorder = BorderRadius.all(
    Radius.circular(defaultRadius),
  );
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(full),
  );
}

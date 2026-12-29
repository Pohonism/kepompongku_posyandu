import 'package:flutter/widgets.dart';

/// Token jarak & dimensi sentuh ergonomis dari `DESIGN.md`.
abstract final class AppSpacing {
  static const double gutter = 16;
  static const double margin = 20;

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Standar ergonomi lapangan dari `DESIGN.md`.
  static const double minTouchTarget = 48;
  static const double primaryButtonHeight = 54;
  static const double inputHeight = 56;
  static const double statusChipHeight = 32;
  static const double topBarHeight = 64;
  static const double bottomNavClearance = 104;

  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: margin,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(md);
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: xs,
  );
  static const EdgeInsets filterPillPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
}

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Spacing & radius scale for KIRAA.
class AppInsets {
  AppInsets._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Screen edge padding (responsive-safe).
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: 20);
}

class AppRadius {
  AppRadius._();
  static const double s = 10;
  static const double m = 14;
  static const double l = 20;
  static const double xl = 26;
  static const double pill = 999;
}

/// Type-scale shortcuts. All colors come from the current theme.
class AppStyles {
  AppStyles._();

  static TextStyle display(BuildContext c, double size, {FontWeight w = FontWeight.w700, double? h}) =>
      TextStyle(fontFamily: AppTheme.displayFont, fontFamilyFallback: const [AppTheme.arabicFont], fontSize: size, fontWeight: w, height: h, color: Theme.of(c).colorScheme.onSurface);

  static TextStyle body(BuildContext c, double size, {FontWeight w = FontWeight.w400, double? h, Color? color}) =>
      TextStyle(fontFamily: AppTheme.bodyFont, fontSize: size, fontWeight: w, height: h, color: color ?? Theme.of(c).colorScheme.onSurface);

  static TextStyle muted(BuildContext c, double size, {FontWeight w = FontWeight.w400, double? h}) =>
      body(c, size, w: w, h: h, color: Theme.of(c).colorScheme.onSurfaceVariant);

  /// Arabic Quran verse text.
  static TextStyle arabic(BuildContext c, double size, {double? h}) =>
      TextStyle(fontFamily: AppTheme.arabicFont, fontSize: size, height: h ?? 1.9, color: Theme.of(c).colorScheme.onSurface);

  /// Gold accent text with theme-aware contrast.
  static TextStyle gold(BuildContext c, double size, {FontWeight w = FontWeight.w600, double? h}) =>
      body(c, size, w: w, h: h, color: c.kira.accentGold);

  /// Soft theme-aware shadow for text/icons lying directly on a photo,
  /// gradient or solid background: dark theme → dark halo behind ivory
  /// letters; light theme → warm-white halo behind ink letters. Keeps
  /// overlay labels readable on ANY user-chosen backdrop.
  static List<Shadow> overlayShadows(BuildContext c) {
    final dark = Theme.of(c).brightness == Brightness.dark;
    return dark
        ? const [
            Shadow(color: Color(0xB3000000), blurRadius: 3, offset: Offset(0, 0.5)),
            Shadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 1)),
          ]
        : const [
            Shadow(color: Color(0xB3F5F0E6), blurRadius: 3, offset: Offset(0, 0.5)),
            Shadow(color: Color(0x66F5F0E6), blurRadius: 6, offset: Offset(0, 1)),
          ];
  }

  /// Gold label meant to sit directly on a customizable background.
  static TextStyle goldOverlay(BuildContext c, double size, {FontWeight w = FontWeight.w600}) =>
      gold(c, size, w: w).copyWith(shadows: overlayShadows(c));
}

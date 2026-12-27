import 'package:flutter/painting.dart';

/// Ready-made themes: one tap recolors the whole app. Every other shade
/// (cards, outlines, gradients) is derived from these colors.
enum ThemePreset {
  emerald(
    true,
    Color(0xFF0F4A40),
    Color(0xFF061A20),
    Color(0xFF17655A),
    Color(0xFF0A3137),
    Color(0xFFE0BE82),
  ),
  midnight(
    true,
    Color(0xFF18305E),
    Color(0xFF070E20),
    Color(0xFF2A4C8C),
    Color(0xFF10203F),
    Color(0xFFE3C48C),
  ),
  lagoon(
    true,
    Color(0xFF0B5666),
    Color(0xFF04202B),
    Color(0xFF12788A),
    Color(0xFF083B49),
    Color(0xFFF0CF8E),
  ),
  garnet(
    true,
    Color(0xFF5B1B32),
    Color(0xFF1C0912),
    Color(0xFF8A2B4A),
    Color(0xFF3D1222),
    Color(0xFFEDC29A),
  ),
  graphite(
    true,
    Color(0xFF3A3F46),
    Color(0xFF121417),
    Color(0xFF555C66),
    Color(0xFF24282D),
    Color(0xFFD9DDE2),
  ),
  sand(
    false,
    Color(0xFFFBF3E1),
    Color(0xFFE6D2AC),
    Color(0xFF8A6420),
    Color(0xFF5A3E10),
    Color(0xFF7A5614),
  ),
  dawn(
    false,
    Color(0xFFFFF1EA),
    Color(0xFFF3C3B4),
    Color(0xFFA9483F),
    Color(0xFF6B2430),
    Color(0xFF93382F),
  ),
  mint(
    false,
    Color(0xFFEFFAF4),
    Color(0xFFB9DECE),
    Color(0xFF1D6E58),
    Color(0xFF0D4338),
    Color(0xFF17604C),
  );

  const ThemePreset(this.dark, this.top, this.bottom, this.heroTop, this.heroBottom, this.accent);

  final bool dark;

  /// Page gradient.
  final Color top;
  final Color bottom;

  /// Hero card gradient (always deep, with light text).
  final Color heroTop;
  final Color heroBottom;

  final Color accent;

  Color shade(double t) => Color.lerp(top, bottom, t)!;

  /// Solid background shades, deepest first.
  static const solidSteps = [1.0, 0.8, 0.6, 0.4, 0.15];
}

/// Shape of the home gradient; the colors come from the theme unless the
/// user picked their own.
enum GradientShape { top, bottom, corner, glow, soft }

extension GradientShapeX on GradientShape {
  Gradient build(Color a, Color b) => switch (this) {
    GradientShape.top => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [a, b],
    ),
    GradientShape.bottom => LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [a, b],
    ),
    GradientShape.corner => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [a, b],
    ),
    GradientShape.glow => RadialGradient(
      center: const Alignment(0, -0.76),
      radius: 1.1,
      colors: [a, b],
    ),
    GradientShape.soft => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.lerp(a, b, 0.35)!, Color.lerp(a, b, 0.75)!],
    ),
  };
}

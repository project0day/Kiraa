import 'package:flutter/material.dart';

/// HSV/HSB color algebra used to derive a complete, readable accent
/// palette from ONE user-chosen color. The KIRAA gold theme is the
/// default; any custom accent passes through these helpers so that
/// contrast guarantees hold in both brightnesses.
class ColorMath {
  ColorMath._();

  /// Shifts [c] towards white by [amount] (0..1) in HSV value/saturation.
  static Color lighten(Color c, double amount) {
    final hsv = HSVColor.fromColor(c);
    final v = (hsv.value + (1 - hsv.value) * amount).clamp(0.0, 1.0);
    final s = (hsv.saturation * (1 - amount * 0.65)).clamp(0.0, 1.0);
    return hsv.withSaturation(s).withValue(v).toColor();
  }

  /// Shifts [c] towards black by [amount] (0..1).
  static Color darken(Color c, double amount) {
    final hsv = HSVColor.fromColor(c);
    return hsv.withValue((hsv.value * (1 - amount)).clamp(0.0, 1.0)).toColor();
  }

  /// Perceived luminance 0..1 (Rec. 709 weights over normalized channels).
  static double luminance(Color c) {
    return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
  }

  /// Accent as used on DARK surfaces: guaranteed luminance >= [min],
  /// so a near-black pick stays visible on navy.
  static Color accentForDark(Color c, {double min = 0.28}) {
    var out = c;
    while (luminance(out) < min) {
      out = lighten(out, 0.12);
      if (out == c) break; // unreachable, safety only
    }
    return out;
  }

  /// Accent as used on LIGHT surfaces: capped luminance <= [max],
  /// so a near-white pick stays visible on ivory.
  static Color accentForLight(Color c, {double max = 0.42}) {
    var out = c;
    var guard = 0;
    while (luminance(out) > max && guard++ < 16) {
      out = darken(out, 0.12);
    }
    return out;
  }

  /// Readable foreground on a container painted with [of].
  static Color foregroundOn(Color of) =>
      luminance(of) > 0.5 ? const Color(0xFF06131D) : const Color(0xFFF5F0E6);

  /// [accent] at [alpha] composited over [base] (like a tinted surface).
  static Color blendOver(Color accent, double alpha, Color base) {
    return Color.alphaBlend(accent.withValues(alpha: alpha.clamp(0.0, 1.0)), base);
  }
}

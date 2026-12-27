import 'package:flutter/material.dart';

/// KIRAA design tokens — the ONLY place where raw color values live.
///
/// Feature code must never hardcode colors: it reads `Theme.of(context).colorScheme`
/// and the [KiraPalette] extension. Two palettes exist: Dark and Light.
/// Themes (see ThemePreset) recolor both.
class AppColors {
  AppColors._();

  // ── Core brand ──────────────────────────────────────────────────────────
  static const Color navy = Color(0xFF06131D);
  static const Color deepNavy = Color(0xFF091B26);
  static const Color emerald = Color(0xFF0D332F);
  static const Color gold = Color(0xFFD9B77A);
  static const Color goldSoft = Color(0xFFE8CE9A);
  static const Color ivory = Color(0xFFF5F0E6);

  // ── Dark palette ────────────────────────────────────────────────────────
  static const Color dSurfaceContainer = Color(0xFF0D2431);
  static const Color dSurfaceHigh = Color(0xFF123044);
  static const Color dOutline = Color(0xFF224152);
  static const Color dDivider = Color(0xFF16293A);
  static const Color dMuted = Color(0xFFA8B6BC);
  static const Color dSelected = Color(0xFF1C3A2E);
  static const Color dOnSelected = Color(0xFFE3C88F);
  static const Color dNavbar = Color(0xFF081A25);
  static const Color dError = Color(0xFFE58C8C);
  static const Color dSuccess = Color(0xFF79C9A6);

  // ── Light palette (warm ivory — never blinding white) ───────────────────
  static const Color lBackground = Color(0xFFF4EFE4);
  static const Color lSurface = Color(0xFFFAF7EF);
  static const Color lCard = Color(0xFFFFFFFF);
  static const Color lInk = Color(0xFF1B2A33);
  static const Color lMuted = Color(0xFF5C6B73);
  static const Color lOutline = Color(0xFFD8CCB0);
  static const Color lDivider = Color(0xFFE7DFCB);
  static const Color lGoldDeep = Color(0xFF8A6420);
  static const Color lSelected = Color(0xFFF1E6C6);
  static const Color lOnSelected = Color(0xFF6B4E14);
  static const Color lNavbar = Color(0xFFFBF8F1);
  static const Color lError = Color(0xFFB33636);
  static const Color lSuccess = Color(0xFF2E8B6A);

  // ── Fixed (theme-independent) ───────────────────────────────────────────
  static const Color kaaba = Color(0xFF243B47); // map marker
}

/// Extra KIRAA-specific tokens exposed through the theme (ThemeExtension).
///
/// Usage: `final kira = Theme.of(context).extension<KiraPalette>()!;`
@immutable
class KiraPalette extends ThemeExtension<KiraPalette> {
  const KiraPalette({
    required this.accentGold,
    required this.goldSoft,
    required this.emerald,
    required this.emeraldSoft,
    required this.success,
    required this.divider,
    required this.cardBorder,
    required this.navBarBackground,
    required this.navBarBorder,
    required this.selectedContainer,
    required this.onSelectedContainer,
    required this.onPhotoSurface,
    required this.onPhotoText,
    required this.bottomScrim,
    required this.bgTop,
    required this.bgBottom,
    required this.heroTop,
    required this.heroBottom,
  });

  /// Gold accent that keeps contrast in the current theme.
  final Color accentGold;

  /// Softer gold for gradients.
  final Color goldSoft;

  /// Deep emerald (brand).
  final Color emerald;

  /// Soft emerald surface tint.
  final Color emeraldSoft;

  /// Positive / aligned state.
  final Color success;

  final Color divider;
  final Color cardBorder;
  final Color navBarBackground;
  final Color navBarBorder;

  /// Selected list/tile container + readable label on it.
  final Color selectedContainer;
  final Color onSelectedContainer;

  /// Surface color used for cards rendered ON TOP of photos.
  final Color onPhotoSurface;

  /// Text color on photo overlays.
  final Color onPhotoText;

  /// Gradient scrim at the bottom of photo backgrounds.
  final Color bottomScrim;

  /// Page gradient of the theme.
  final Color bgTop;
  final Color bgBottom;

  /// Hero card gradient (deep in every theme, carries light text).
  final Color heroTop;
  final Color heroBottom;

  @override
  KiraPalette copyWith({
    Color? accentGold,
    Color? goldSoft,
    Color? emerald,
    Color? emeraldSoft,
    Color? success,
    Color? divider,
    Color? cardBorder,
    Color? navBarBackground,
    Color? navBarBorder,
    Color? selectedContainer,
    Color? onSelectedContainer,
    Color? onPhotoSurface,
    Color? onPhotoText,
    Color? bottomScrim,
    Color? bgTop,
    Color? bgBottom,
    Color? heroTop,
    Color? heroBottom,
  }) {
    return KiraPalette(
      accentGold: accentGold ?? this.accentGold,
      goldSoft: goldSoft ?? this.goldSoft,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      success: success ?? this.success,
      divider: divider ?? this.divider,
      cardBorder: cardBorder ?? this.cardBorder,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      selectedContainer: selectedContainer ?? this.selectedContainer,
      onSelectedContainer: onSelectedContainer ?? this.onSelectedContainer,
      onPhotoSurface: onPhotoSurface ?? this.onPhotoSurface,
      onPhotoText: onPhotoText ?? this.onPhotoText,
      bottomScrim: bottomScrim ?? this.bottomScrim,
      bgTop: bgTop ?? this.bgTop,
      bgBottom: bgBottom ?? this.bgBottom,
      heroTop: heroTop ?? this.heroTop,
      heroBottom: heroBottom ?? this.heroBottom,
    );
  }

  @override
  KiraPalette lerp(KiraPalette? other, double t) {
    if (other is! KiraPalette) return this;
    return KiraPalette(
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      navBarBackground: Color.lerp(navBarBackground, other.navBarBackground, t)!,
      navBarBorder: Color.lerp(navBarBorder, other.navBarBorder, t)!,
      selectedContainer: Color.lerp(selectedContainer, other.selectedContainer, t)!,
      onSelectedContainer: Color.lerp(onSelectedContainer, other.onSelectedContainer, t)!,
      onPhotoSurface: Color.lerp(onPhotoSurface, other.onPhotoSurface, t)!,
      onPhotoText: Color.lerp(onPhotoText, other.onPhotoText, t)!,
      bottomScrim: Color.lerp(bottomScrim, other.bottomScrim, t)!,
      bgTop: Color.lerp(bgTop, other.bgTop, t)!,
      bgBottom: Color.lerp(bgBottom, other.bgBottom, t)!,
      heroTop: Color.lerp(heroTop, other.heroTop, t)!,
      heroBottom: Color.lerp(heroBottom, other.heroBottom, t)!,
    );
  }
}

/// Convenience accessor: `context.kira.accentGold`.
extension KiraPaletteX on BuildContext {
  KiraPalette get kira => Theme.of(this).extension<KiraPalette>()!;
}

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'app_colors.dart';
import 'color_math.dart';
import 'theme_presets.dart';

/// Builds the KIRAA [ThemeData] variants (dark & light) from centralized
/// [ColorScheme] + [KiraPalette] tokens. Feature widgets never hardcode colors.
///
/// [accent] lets the user recolor the accent system with ANY color:
/// all accent roles (primary, gold highlights, selected containers,
/// gradients) are derived from it with guaranteed contrast in both
/// brightnesses. null → the accent of the [ThemePreset].
class AppTheme {
  AppTheme._();

  static const String bodyFont = 'Inter';
  static const String displayFont = 'PlayfairDisplay';
  static const String arabicFont = 'Amiri';
  static const String calligraphyFont = 'ArefRuqaa';

  static ThemeData build(ThemePreset preset, {Color? accent}) {
    final dark = preset.dark;
    final b = dark ? Brightness.dark : Brightness.light;

    // Surfaces are shades of the preset: one hue family for the whole app.
    final surface = dark ? preset.shade(0.78) : preset.shade(0.12);
    final onSurface = dark ? const Color(0xFFF8F3E8) : const Color(0xFF1E2226);
    final surfaceContainerHighest = dark
        ? Color.alphaBlend(const Color(0x14FFFFFF), preset.shade(0.5))
        : Color.alphaBlend(const Color(0xB3FFFFFF), preset.shade(0.2));
    final onSurfaceVariant = dark ? const Color(0xFFC3CDCE) : const Color(0xFF4F4D45);
    final outline = dark
        ? Color.alphaBlend(const Color(0x33FFFFFF), preset.shade(0.4))
        : Color.alphaBlend(const Color(0x2E28200A), preset.shade(0.35));
    final outlineVariant = dark
        ? Color.alphaBlend(const Color(0x1FFFFFFF), preset.shade(0.55))
        : Color.alphaBlend(const Color(0x1A28200A), preset.shade(0.2));
    final inverseSurface = dark ? AppColors.ivory : preset.heroBottom;
    final onInverseSurface = dark ? preset.bottom : AppColors.ivory;
    final error = dark ? AppColors.dError : AppColors.lError;
    final onError = dark ? AppColors.navy : Colors.white;

    // ── Accent derivation ────────────────────────────────────────────────
    // Any pick (near-black, neon, pastel) stays usable: HSV math with
    // contrast floors for the current brightness.
    final picked = accent ?? preset.accent;
    final forDark = ColorMath.accentForDark(picked);
    final forLight = ColorMath.accentForLight(picked);
    final accentGold = dark ? forDark : forLight;
    final goldSoft =
        dark ? ColorMath.lighten(forDark, 0.3) : ColorMath.lighten(forLight, 0.22);
    final onPrimary = dark ? preset.bottom : Colors.white;
    final inversePrimary = dark ? forLight : forDark;
    final selectedContainer = ColorMath.blendOver(accentGold, dark ? 0.24 : 0.16, surface);
    final onSelectedContainer =
        dark ? ColorMath.lighten(accentGold, 0.3) : ColorMath.darken(accentGold, 0.22);

    final navTint = dark ? preset.shade(0.85) : preset.shade(0.05);

    final scheme = ColorScheme(
      brightness: b,
      // Surfaces
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainerHighest,
      onSurfaceVariant: onSurfaceVariant,
      // Primary — accent with guaranteed-contrast pair
      primary: accentGold,
      onPrimary: onPrimary,
      primaryContainer: selectedContainer,
      onPrimaryContainer: onSelectedContainer,
      // Secondary — the deep hero shade
      secondary: preset.heroTop,
      onSecondary: AppColors.ivory,
      secondaryContainer: selectedContainer,
      onSecondaryContainer: onSelectedContainer,
      // Tertiary — soft accent tint
      tertiary: goldSoft,
      onTertiary: onPrimary,
      error: error,
      onError: onError,
      outline: outline,
      outlineVariant: outlineVariant,
      inverseSurface: inverseSurface,
      onInverseSurface: onInverseSurface,
      inversePrimary: inversePrimary,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final palette = KiraPalette(
      accentGold: accentGold,
      goldSoft: goldSoft,
      emerald: AppColors.emerald,
      emeraldSoft: dark ? const Color(0xFF17423B) : const Color(0xFFE3EDE6),
      success: dark ? AppColors.dSuccess : AppColors.lSuccess,
      divider: scheme.outlineVariant,
      cardBorder: scheme.outline,
      navBarBackground: navTint,
      navBarBorder: scheme.outlineVariant,
      selectedContainer: selectedContainer,
      onSelectedContainer: onSelectedContainer,
      onPhotoSurface: surface.withValues(alpha: dark ? 0.70 : 0.82),
      onPhotoText: scheme.onSurface,
      bottomScrim: surface.withValues(alpha: dark ? 0.92 : 0.87),
      bgTop: preset.top,
      bgBottom: preset.bottom,
      heroTop: preset.heroTop,
      heroBottom: preset.heroBottom,
    );

    TextTheme text = (dark ? Typography.material2021().white : Typography.material2021().black).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
      fontFamily: bodyFont,
    );
    // Display + headline faces are the premium serif.
    text = text
        .copyWith(
          displayLarge: text.displayLarge?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          displayMedium: text.displayMedium?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          displaySmall: text.displaySmall?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          headlineLarge: text.headlineLarge?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          headlineMedium: text.headlineMedium?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          headlineSmall: text.headlineSmall?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700),
          titleLarge: text.titleLarge?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w600),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      fontFamily: bodyFont,
      textTheme: text,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface),
        systemOverlayStyle: (b == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      dividerColor: scheme.outlineVariant,
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurface,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outlineVariant;
        }),
        trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return scheme.primary;
          return scheme.onSurfaceVariant;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return scheme.primary;
          return Colors.transparent;
        }),
        side: BorderSide(color: scheme.outline, width: 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface, fontFamily: bodyFont),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        showDragHandle: true,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        textStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant, fontFamily: bodyFont),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      iconTheme: IconThemeData(color: scheme.onSurface),
      textSelectionTheme: TextSelectionThemeData(cursorColor: scheme.primary, selectionColor: scheme.primary.withValues(alpha: 0.35)),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

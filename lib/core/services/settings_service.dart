import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/assets.dart';
import '../constants/theme_presets.dart';
import '../models/app_models.dart';

/// All persisted user preferences. Serialized into [SharedPreferences].
@immutable
class SettingsState {
  const SettingsState({
    this.onboarded = false,
    this.themeMode = ThemeMode.dark,
    this.localeCode = 'system',
    this.location,
    this.method = CalcMethod.mwl,
    this.methodAuto = true,
    this.offsets = const {},
    this.hanafiAsr = false,
    this.notificationsEnabled = true,
    this.prayerNotifs = const {
      PrayerId.fajr,
      PrayerId.dhuhr,
      PrayerId.asr,
      PrayerId.maghrib,
      PrayerId.isha,
    },
    this.pre15 = false,
    this.pre30 = false,
    this.standardBg = StandardBg.emeraldNight,
    this.customBgPath,
    this.photoFrame = const PhotoFrame(),
    this.darkPreset = ThemePreset.emerald,
    this.lightPreset = ThemePreset.sand,
    this.bgStyle = BgStyle.sky,
    this.liveSky = true,
    this.mosque = true,
    this.mosqueArt = MosqueArt.lake,
    this.weather = true,
    this.gradientShape = GradientShape.top,
    this.solidStep = 0,
    this.bgSolid,
    this.bgGradTop,
    this.bgGradBottom,
    this.accentColor,
    this.notifStyle = NotifStyle.soundAndVibrate,
    this.readerFontSize = 26.0,
    this.showArabic = true,
    this.showTranslit = false,
    this.showTranslation = false,
    this.translationLang,
    this.lastSurah = 1,
    this.lastVerse = 1,
  });

  final bool onboarded;

  /// Only Dark & Light themes exist (System follows the OS choice).
  final ThemeMode themeMode;

  /// 'fr' | 'en' | 'ru' | 'es' | 'system'
  final String localeCode;

  final LocationData? location;
  /// Explicit choice — only used when [methodAuto] is off.
  final CalcMethod method;

  /// Pick the method of the region automatically.
  final bool methodAuto;

  /// Per-slot correction in minutes, to match the local mosque.
  final Map<PrayerId, int> offsets;

  /// The method the times are really computed with.
  CalcMethod get effectiveMethod =>
      methodAuto ? CalcMethodX.forTimezone(location?.tzName ?? '') : method;

  final bool hanafiAsr;

  // ── Notifications ───────────────────────────────────────────────────────
  final bool notificationsEnabled;
  final Set<PrayerId> prayerNotifs;
  final bool pre15;
  final bool pre30;

  // ── Appearance ──────────────────────────────────────────────────────────
  final StandardBg standardBg;
  final String? customBgPath;

  /// How the own photo is placed on the home screen.
  final PhotoFrame photoFrame;

  /// The theme used in dark and in light mode; [themeMode] picks between
  /// them (System = light by day, dark by night, like the phone).
  final ThemePreset darkPreset;
  final ThemePreset lightPreset;

  /// What the home screen shows behind its content.
  final BgStyle bgStyle;

  /// Sun, moon and stars over a gradient, color or photo background too.
  final bool liveSky;

  /// The mosque in front of the sky; without it only the sky remains.
  final bool mosque;
  final MosqueArt mosqueArt;

  /// Weather next to the city name (sends rounded coordinates).
  final bool weather;

  final GradientShape gradientShape;

  /// Index into [ThemePreset.solidSteps].
  final int solidStep;

  /// Own colors (ARGB); null → taken from the theme.
  final int? bgSolid;
  final int? bgGradTop;
  final int? bgGradBottom;

  /// Custom accent color (ARGB); null → the accent of the theme.
  final int? accentColor;

  // ── Notifications ───────────────────────────────────────────────
  /// How prayer pushes announce themselves (sound / vibration / silent).
  final NotifStyle notifStyle;

  // ── Quran reader ────────────────────────────────────────────────────────
  final double readerFontSize;

  /// What every ayah shows; at least one of the three is always on.
  final bool showArabic;
  final bool showTranslit;
  final bool showTranslation;

  /// 'ru' | 'en' | 'fr' | 'es'; null → the app language.
  final String? translationLang;
  final int lastSurah;
  final int lastVerse;

  /// Whether the user photo background is active (takes priority).
  bool get hasCustomBg => customBgPath != null;

  SettingsState copyWith({
    bool? onboarded,
    ThemeMode? themeMode,
    String? localeCode,
    LocationData? location,
    bool clearLocation = false,
    CalcMethod? method,
    bool? methodAuto,
    Map<PrayerId, int>? offsets,
    bool? hanafiAsr,
    bool? notificationsEnabled,
    Set<PrayerId>? prayerNotifs,
    bool? pre15,
    bool? pre30,
    StandardBg? standardBg,
    String? customBgPath,
    PhotoFrame? photoFrame,
    bool clearCustomBg = false,
    ThemePreset? darkPreset,
    ThemePreset? lightPreset,
    BgStyle? bgStyle,
    bool? liveSky,
    bool? mosque,
    MosqueArt? mosqueArt,
    bool? weather,
    GradientShape? gradientShape,
    int? solidStep,
    int? bgSolid,
    bool clearSolid = false,
    int? bgGradTop,
    int? bgGradBottom,
    bool clearGradient = false,
    int? accentColor,
    bool clearAccent = false,
    NotifStyle? notifStyle,
    double? readerFontSize,
    bool? showArabic,
    bool? showTranslit,
    bool? showTranslation,
    String? translationLang,
    int? lastSurah,
    int? lastVerse,
  }) {
    return SettingsState(
      onboarded: onboarded ?? this.onboarded,
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      location: clearLocation ? null : (location ?? this.location),
      method: method ?? this.method,
      methodAuto: methodAuto ?? this.methodAuto,
      offsets: offsets ?? this.offsets,
      hanafiAsr: hanafiAsr ?? this.hanafiAsr,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      prayerNotifs: prayerNotifs ?? this.prayerNotifs,
      pre15: pre15 ?? this.pre15,
      pre30: pre30 ?? this.pre30,
      standardBg: standardBg ?? this.standardBg,
      customBgPath: clearCustomBg ? null : (customBgPath ?? this.customBgPath),
      photoFrame: photoFrame ?? this.photoFrame,
      darkPreset: darkPreset ?? this.darkPreset,
      lightPreset: lightPreset ?? this.lightPreset,
      bgStyle: bgStyle ?? this.bgStyle,
      liveSky: liveSky ?? this.liveSky,
      mosque: mosque ?? this.mosque,
      mosqueArt: mosqueArt ?? this.mosqueArt,
      weather: weather ?? this.weather,
      gradientShape: gradientShape ?? this.gradientShape,
      solidStep: solidStep ?? this.solidStep,
      bgSolid: clearSolid ? null : (bgSolid ?? this.bgSolid),
      bgGradTop: clearGradient ? null : (bgGradTop ?? this.bgGradTop),
      bgGradBottom: clearGradient ? null : (bgGradBottom ?? this.bgGradBottom),
      accentColor: clearAccent ? null : (accentColor ?? this.accentColor),
      notifStyle: notifStyle ?? this.notifStyle,
      readerFontSize: readerFontSize ?? this.readerFontSize,
      showArabic: showArabic ?? this.showArabic,
      showTranslit: showTranslit ?? this.showTranslit,
      showTranslation: showTranslation ?? this.showTranslation,
      translationLang: translationLang ?? this.translationLang,
      lastSurah: lastSurah ?? this.lastSurah,
      lastVerse: lastVerse ?? this.lastVerse,
    );
  }

  Map<String, Object?> toJson() => {
        'onboarded': onboarded,
        'themeMode': themeMode.name,
        'locale': localeCode,
        'location': location?.toJson(),
        'method': method.name,
        'methodAuto': methodAuto,
        'offsets': {for (final e in offsets.entries) e.key.name: e.value},
        'hanafi': hanafiAsr,
        'notifEnabled': notificationsEnabled,
        'prayerNotifs': prayerNotifs.map((p) => p.name).toList(),
        'pre15': pre15,
        'pre30': pre30,
        'standardBg': standardBg.name,
        'customBg': customBgPath,
        'photoFrame': [photoFrame.x, photoFrame.y, photoFrame.zoom],
        'darkPreset': darkPreset.name,
        'lightPreset': lightPreset.name,
        'bgStyle': bgStyle.name,
        'liveSky': liveSky,
        'mosque': mosque,
        'mosqueArt': mosqueArt.name,
        'weather': weather,
        'gradientShape': gradientShape.name,
        'solidStep': solidStep,
        'bgSolid': bgSolid,
        'bgGradTop': bgGradTop,
        'bgGradBottom': bgGradBottom,
        'accentColor': accentColor,
        'notifStyle': notifStyle.name,
        'readerFont': readerFontSize,
        'showArabic': showArabic,
        'showTranslit': showTranslit,
        'showTranslation': showTranslation,
        'translationLang': translationLang,
        'lastSurah': lastSurah,
        'lastVerse': lastVerse,
      };

  static double? _asDouble(Object? v) =>
      v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
  static int? _asInt(Object? v) =>
      v is num ? v.toInt() : (v is String ? int.tryParse(v) : null);

  factory SettingsState.fromJson(Map<String, dynamic>? j) {
    if (j == null) return const SettingsState();

    // Before 1.6.0 the untouched default was a photo: those users get the
    // living sky. Anything chosen on purpose is kept.
    final before16 = j['liveSky'] == null;
    final untouched = before16 &&
        (j['bgStyle'] == null || j['bgStyle'] == 'photo') &&
        j['customBg'] == null &&
        (j['standardBg'] == null || j['standardBg'] == 'emeraldNight');
    ThemePreset preset(String key, ThemePreset fallback) => ThemePreset.values.firstWhere(
        (p) => p.name == j[key] && p.dark == fallback.dark,
        orElse: () => fallback);
    final arabic = j['showArabic'] as bool? ?? true;
    final translit = j['showTranslit'] as bool? ?? false;
    final translation = j['showTranslation'] as bool? ?? false;

    return SettingsState(
      onboarded: j['onboarded'] as bool? ?? false,
      themeMode: ThemeMode.values.firstWhere(
        (t) => t.name == j['themeMode'],
        orElse: () => ThemeMode.dark,
      ),
      localeCode: j['locale'] as String? ?? 'system',
      location: LocationData.fromJson((j['location'] as Map<String, dynamic>?)?.cast<String, dynamic>()),
      method: CalcMethod.values.firstWhere(
        (m) => m.name == j['method'],
        orElse: () => CalcMethod.mwl,
      ),
      // Before 1.5.0 there was no automatic mode and MWL was the untouched
      // default; any other value was a deliberate choice and is kept.
      methodAuto: j['methodAuto'] as bool? ?? (j['method'] == null || j['method'] == 'mwl'),
      offsets: {
        for (final p in PrayerId.values)
          if (_asInt((j['offsets'] as Map?)?[p.name]) case final int v when v != 0) p: v,
      },
      hanafiAsr: j['hanafi'] as bool? ?? false,
      notificationsEnabled: j['notifEnabled'] as bool? ?? true,
      prayerNotifs: ((j['prayerNotifs'] as List?) ?? const [])
          .whereType<String>()
          .map((n) => PrayerId.values.firstWhere(
                (p) => p.name == n,
                orElse: () => PrayerId.fajr,
              ))
          .toSet(),
      pre15: j['pre15'] as bool? ?? false,
      pre30: j['pre30'] as bool? ?? false,
      standardBg: StandardBg.values.firstWhere(
        (b) => b.name == j['standardBg'],
        orElse: () => StandardBg.emeraldNight,
      ),
      customBgPath: j['customBg'] as String?,
      photoFrame: PhotoFrame.fromJson(j['photoFrame']),
      darkPreset: preset('darkPreset', ThemePreset.emerald),
      lightPreset: preset('lightPreset', ThemePreset.sand),
      bgStyle: untouched
          ? BgStyle.sky
          : BgStyle.values.firstWhere((b) => b.name == j['bgStyle'], orElse: () => BgStyle.sky),
      liveSky: j['liveSky'] as bool? ?? true,
      mosque: j['mosque'] as bool? ?? true,
      mosqueArt: MosqueArt.values.firstWhere(
        (m) => m.name == j['mosqueArt'],
        orElse: () => MosqueArt.lake,
      ),
      weather: j['weather'] as bool? ?? true,
      gradientShape: GradientShape.values
          .firstWhere((g) => g.name == j['gradientShape'], orElse: () => GradientShape.top),
      solidStep: (_asInt(j['solidStep']) ?? 0).clamp(0, ThemePreset.solidSteps.length - 1),
      // The old version always stored colors, even if they were never used.
      bgSolid: before16 && j['bgStyle'] != 'solid' ? null : _asInt(j['bgSolid']),
      bgGradTop: before16 && j['bgStyle'] != 'gradient' ? null : _asInt(j['bgGradTop']),
      bgGradBottom: before16 && j['bgStyle'] != 'gradient' ? null : _asInt(j['bgGradBottom']),
      accentColor: _asInt(j['accentColor']),
      notifStyle: NotifStyle.values.firstWhere(
        (n) => n.name == j['notifStyle'],
        orElse: () => NotifStyle.soundAndVibrate,
      ),
      readerFontSize: _asDouble(j['readerFont']) ?? 26.0,
      showArabic: arabic || (!translit && !translation),
      showTranslit: translit,
      showTranslation: translation,
      translationLang: j['translationLang'] as String?,
      lastSurah: _asInt(j['lastSurah']) ?? 1,
      lastVerse: _asInt(j['lastVerse']) ?? 1,
    );
  }
}

/// Loads/saves [SettingsState] from SharedPreferences (JSON-encoded).
class SettingsStorage {
  const SettingsStorage();
  static const _key = 'kira.settings.v1';

  Future<SettingsState> load(SharedPreferences prefs) async {
    final raw = prefs.getString(_key);
    if (raw == null) return const SettingsState();
    try {
      return SettingsState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const SettingsState();
    }
  }

  Future<void> save(SharedPreferences prefs, SettingsState state) async {
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }
}

/// Which part of a photo is seen in a window it always fills: [x] and [y] as
/// in [Alignment], -1 to 1, and [zoom] over the smallest size that fills it.
class PhotoFrame {
  const PhotoFrame([this.x = 0, this.y = 0, this.zoom = 1]);

  final double x;
  final double y;
  final double zoom;

  static const double maxZoom = 5;

  static PhotoFrame fromJson(Object? j) {
    if (j is! List || j.length != 3 || j.any((v) => v is! num || !v.isFinite)) {
      return const PhotoFrame();
    }
    final [x, y, zoom] = [for (final v in j) (v as num).toDouble()];
    return PhotoFrame(x.clamp(-1, 1), y.clamp(-1, 1), zoom.clamp(1, maxZoom));
  }

  /// The photo point under the finger at [from] goes to [to].
  PhotoFrame moved({
    required Size image,
    required Size window,
    required Offset from,
    required Offset to,
    required double zoom,
  }) {
    final z = zoom.clamp(1.0, maxZoom);
    final fill = math.max(window.width / image.width, window.height / image.height);
    double axis(double at, double image, double window, double from, double to) {
      final offset = (window - image * fill * this.zoom) * (at + 1) / 2;
      final room = window - image * fill * z; // never positive
      if (room > -0.5) return 0;
      final moved = to - (from - offset) / this.zoom * z;
      return moved.clamp(room, 0.0) / room * 2 - 1;
    }

    return PhotoFrame(
      axis(x, image.width, window.width, from.dx, to.dx),
      axis(y, image.height, window.height, from.dy, to.dy),
      z,
    );
  }
}

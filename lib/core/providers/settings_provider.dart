import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/assets.dart';
import '../constants/theme_presets.dart';
import '../models/app_models.dart';
import '../services/settings_service.dart';
import 'notification_scheduler.dart';
import 'prayer_providers.dart';

/// SharedPreferences instance — created in main() and injected
/// via `ProviderScope(overrides: [sharedPrefsProvider.overrideWithValue(...)])`.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPrefsProvider must be overridden in main()');
});

/// Single source of truth for all persisted settings.
final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<SettingsState> {
  static const _key = 'kira.settings.v1';

  @override
  SettingsState build() {
    // SharedPreferences getters are synchronous after getInstance()
    // (awaited in main()), so the state is ready before any UI reads it.
    final prefs = ref.read(sharedPrefsProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return const SettingsState();
    try {
      return SettingsState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const SettingsState();
    }
  }

  Future<void> _persist() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setOnboarded(bool v) async {
    state = state.copyWith(onboarded: v);
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _persist();
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _persist();
  }

  Future<void> setLocation(LocationData loc) async {
    state = state.copyWith(location: loc);
    await _persist();
    ref.read(prayerProvider.notifier).refresh();
  }

  /// null → automatic (method of the region).
  Future<void> setMethod(CalcMethod? m) async {
    state = state.copyWith(method: m, methodAuto: m == null);
    await _persist();
    ref.read(prayerProvider.notifier).refresh();
  }

  /// Per-slot correction in minutes (clamped to ±60).
  Future<void> setOffset(PrayerId id, int minutes) async {
    final next = {...state.offsets, id: minutes.clamp(-60, 60)}
      ..removeWhere((_, v) => v == 0);
    state = state.copyWith(offsets: next);
    await _persist();
    ref.read(prayerProvider.notifier).refresh();
  }

  Future<void> setHanafiAsr(bool v) async {
    state = state.copyWith(hanafiAsr: v);
    await _persist();
    ref.read(prayerProvider.notifier).refresh();
  }

  Future<void> setNotificationsEnabled(bool v) async {
    state = state.copyWith(notificationsEnabled: v);
    await _persist();
    ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> togglePrayerNotif(PrayerId id, bool enabled) async {
    final set = {...state.prayerNotifs};
    if (enabled) {
      set.add(id);
    } else {
      set.remove(id);
    }
    state = state.copyWith(prayerNotifs: set);
    await _persist();
    ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> setPre15(bool v) async {
    state = state.copyWith(pre15: v);
    await _persist();
    ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> setPre30(bool v) async {
    state = state.copyWith(pre30: v);
    await _persist();
    ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> setStandardBg(StandardBg bg) async {
    state = state.copyWith(standardBg: bg);
    await _persist();
  }

  Future<void> setCustomBg(String? path, [PhotoFrame frame = const PhotoFrame()]) async {
    state = state.copyWith(
      customBgPath: path,
      clearCustomBg: path == null,
      photoFrame: frame,
    );
    await _persist();
  }

  Future<void> setBgStyle(BgStyle style) async {
    state = state.copyWith(bgStyle: style);
    await _persist();
  }

  /// One tap: theme for its brightness. In automatic mode the theme only
  /// replaces its own half (day or night); otherwise it is shown at once.
  Future<void> setPreset(ThemePreset p) async {
    state = state.copyWith(
      darkPreset: p.dark ? p : null,
      lightPreset: p.dark ? null : p,
      themeMode: state.themeMode == ThemeMode.system
          ? null
          : (p.dark ? ThemeMode.dark : ThemeMode.light),
      clearAccent: true,
      clearSolid: true,
      clearGradient: true,
    );
    await _persist();
  }

  /// Everything on the Appearance screen back to the shipped look. The
  /// user's own photo file is kept.
  Future<void> resetAppearance() async {
    const d = SettingsState();
    state = state.copyWith(
      themeMode: d.themeMode,
      darkPreset: d.darkPreset,
      lightPreset: d.lightPreset,
      bgStyle: d.bgStyle,
      liveSky: d.liveSky,
      mosque: d.mosque,
      mosqueArt: d.mosqueArt,
      gradientShape: d.gradientShape,
      solidStep: d.solidStep,
      clearAccent: true,
      clearSolid: true,
      clearGradient: true,
    );
    await _persist();
  }

  Future<void> setLiveSky(bool v) async {
    state = state.copyWith(liveSky: v);
    await _persist();
  }

  Future<void> setMosqueArt(MosqueArt art) async {
    state = state.copyWith(mosqueArt: art);
    await _persist();
  }

  Future<void> setMosque(bool v) async {
    state = state.copyWith(mosque: v);
    await _persist();
  }

  Future<void> setWeather(bool v) async {
    state = state.copyWith(weather: v);
    await _persist();
  }

  Future<void> setGradientShape(GradientShape g) async {
    state = state.copyWith(gradientShape: g);
    await _persist();
  }

  /// A shade of the theme.
  Future<void> setSolidStep(int step) async {
    state = state.copyWith(solidStep: step, clearSolid: true);
    await _persist();
  }

  /// The user's own color.
  Future<void> setBgSolid(int argb) async {
    state = state.copyWith(bgSolid: argb);
    await _persist();
  }

  /// Own gradient colors; both null → colors of the theme.
  Future<void> setBgGradient(int? top, int? bottom) async {
    state = state.copyWith(
        bgGradTop: top, bgGradBottom: bottom, clearGradient: top == null && bottom == null);
    await _persist();
  }

  /// Switches one line of the ayahs; the last visible one stays on.
  Future<void> setAyahParts({bool? arabic, bool? translit, bool? translation}) async {
    final next = state.copyWith(
        showArabic: arabic, showTranslit: translit, showTranslation: translation);
    if (!next.showArabic && !next.showTranslit && !next.showTranslation) return;
    state = next;
    await _persist();
  }

  Future<void> setTranslationLang(String lang) async {
    state = state.copyWith(translationLang: lang);
    await _persist();
  }

  /// null restores the accent of the theme.
  Future<void> setAccentColor(int? argb) async {
    state = state.copyWith(accentColor: argb, clearAccent: argb == null);
    await _persist();
  }

  Future<void> setNotifStyle(NotifStyle style) async {
    state = state.copyWith(notifStyle: style);
    await _persist();
    ref.read(notificationSchedulerProvider.notifier).reschedule();
  }

  Future<void> setReaderFontSize(double v) async {
    state = state.copyWith(readerFontSize: v);
    await _persist();
  }

  Future<void> setReadingPosition(int surah, int verse) async {
    state = state.copyWith(lastSurah: surah, lastVerse: verse);
    await _persist();
  }
}

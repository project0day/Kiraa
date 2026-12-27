import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import '../providers/azkar_provider.dart';
import '../providers/prayer_providers.dart';
import '../providers/quran_providers.dart';
import '../providers/settings_provider.dart';
import 'hijri_date.dart';

/// Pushes the KIRAA home-screen widget payload (v1.4.0) through
/// home_widget. The 15 native Kotlin providers (5 families × 3 themes)
/// read it from the "HomeWidgetPreferences" SharedPreferences and render
/// it — each instance with the transparency picked at install time.
///
/// Time-critical values are recomputed NATIVELY between app launches:
///  * the next prayer, its countdown and today's times from `wi_plan`;
///  * the Gregorian date (day + `wi_months_greg` name array);
///  * the Hijri date (java.time HijrahDate + `wi_months_hijri` names);
///  * the Qibla bearing + rotated arrow from `wi_lat` / `wi_lng`.
/// The verse of the day is pre-formatted here (deterministic per date).
///
/// Widgets are a pure bonus feature: every failure (plugin-dead test
/// env, no location yet, missing data) is swallowed — the app must
/// never crash because of a widget sync.
class WidgetService {
  WidgetService._();

  /// Localized "until" phrasing pushed to the native side. The {h}/{m}
  /// markers are replaced natively with LIVE numbers at render time.
  static const Map<String, (String, String)> _untilFormats = {
    'ru': ('через {h} ч {m} мин', 'через {m} мин'),
    'fr': ('dans {h} h {m} min', 'dans {m} min'),
    'it': ('tra {h} h {m} min', 'tra {m} min'),
    'ar': ('بعد {h} س {m} د', 'بعد {m} د'),
    'es': ('en {h} h {m} min', 'en {m} min'),
    'en': ('in {h} h {m} min', 'in {m} min'),
  };

  /// All registered Android widget providers (kept in sync with the
  /// receivers declared in AndroidManifest.xml).
  static const List<String> _providers = [
    // Countdown in seconds: 2×2, 2×2, 4×1, 2×1, then 4×2
    'CountWidget',
    'RingWidget',
    'StripWidget',
    'MiniWidget',
    'SkyWidget',
    'DayWidget',
    'ArcWidget',
    'FiveWidget',
    'RamadanWidget',
    'NamesWidget',
    // Next prayer (2×2)
    'NextDarkWidget',
    'NextLightWidget',
    'NextGoldWidget',
    // Prayer times (4×3)
    'ScheduleDarkWidget',
    'ScheduleLightWidget',
    'ScheduleGoldWidget',
    // Gregorian + Hijri date (2×2)
    'DateDarkWidget',
    'DateLightWidget',
    'DateGoldWidget',
    // Qibla bearing (2×2)
    'QiblaDarkWidget',
    'QiblaLightWidget',
    'QiblaGoldWidget',
    // Verse of the day (4×2)
    'QuoteDarkWidget',
    'QuoteLightWidget',
    'QuoteGoldWidget',
  ];

  /// Asks the launcher to put a widget on the home screen. False when the
  /// launcher cannot be asked. A widget with a choice of colors starts with
  /// [theme].
  static Future<bool> pin(String provider, {required String theme}) async {
    try {
      await HomeWidget.saveWidgetData('wi_theme_new', theme);
      if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
      await HomeWidget.requestPinWidget(qualifiedAndroidName: 'app.kira.kira.$provider');
      return true;
    } catch (_) {
      return false;
    }
  }

  static String _prayerName(S s, PrayerId id) => switch (id) {
        PrayerId.fajr => s.prayerFajr,
        PrayerId.sunrise => s.prayerSunrise,
        PrayerId.dhuhr => s.prayerDhuhr,
        PrayerId.asr => s.prayerAsr,
        PrayerId.maghrib => s.prayerMaghrib,
        PrayerId.isha => s.prayerIsha,
      };

  static String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Reads prayer + location data and refreshes every widget. Safe to
  /// call anywhere: silently skips when there is nothing useful to show
  /// (no location yet / calculation error) or when the plugin channel is
  /// unavailable (tests).
  static Future<void> update(BuildContext context, WidgetRef ref) async {
    try {
      final prayer = ref.read(prayerProvider);
      if (!prayer.hasData) return; // nothing meaningful to show yet

      final settings = ref.read(settingsProvider);
      final s = S.of(context);
      final locale = Localizations.localeOf(context);

      final city = settings.location?.labelFor(locale) ?? '';
      final locNow = prayer.locationNow ?? DateTime.now();
      final date = DateFormat('d MMMM', s.localeName).format(locNow);

      await HomeWidget.saveWidgetData('wi_city', city);
      await HomeWidget.saveWidgetData('wi_date', date);
      await HomeWidget.saveWidgetData('wi_mosque', settings.mosqueArt.name);

      // ── Qibla widget: coordinates as STRINGS (home_widget persists
      // Double as raw bits — strings keep it unambiguous & precise).
      final loc = settings.location ?? prayer.location;
      if (loc != null) {
        await HomeWidget.saveWidgetData('wi_lat', loc.lat.toString());
        await HomeWidget.saveWidgetData('wi_lng', loc.lng.toString());
      }

      // ── Date widget: localized month-name arrays + fallback strings.
      // The native side recomputes the actual dates every refresh, so
      // the widget rolls over at midnight even without the app running.
      final lang = s.localeName;
      await HomeWidget.saveWidgetData(
          'wi_months_greg', HijriDate.gregMonthNames(lang).join(','));
      await HomeWidget.saveWidgetData(
          'wi_months_hijri', HijriDate.monthNames(lang).join(','));
      await HomeWidget.saveWidgetData('wi_hijri', HijriDate.fromGregorian(locNow).label(lang));

      await HomeWidget.saveWidgetData('wi_hijri_adjust', '${HijriDate.adjust}');
      await HomeWidget.saveWidgetData('wi_name_jumua', s.prayerJumua);

      // ── Ramadan: first day and length, then the words.
      final (_, start, length) = HijriDate.ramadan(locNow);
      await HomeWidget.saveWidgetData(
          'wi_ramadan', '${start.millisecondsSinceEpoch ~/ 86400000}|$length');
      await HomeWidget.saveWidgetData(
          'wi_ramadan_words',
          [
            s.ramadanDays,
            s.ramadanToIftar,
            s.ramadanToSuhoor,
            s.suhoorLabel,
            s.iftarLabel,
            s.ramadanDayN('{n}'),
          ].join('|'));

      // ── The 99 names: the widget takes the one of the day itself.
      try {
        final names = await ref.read(namesProvider.future);
        await HomeWidget.saveWidgetData('wi_names_label', s.nameOfDay);
        await HomeWidget.saveWidgetData('wi_names',
            names.map((n) => '${n.arabic}|${n.sound(lang)}|${n.meaning(lang)}').join('\n'));
      } catch (_) {}

      // ── Verse-of-the-day widget: deterministic per the location's
      // calendar date (same verse as the in-app Quote screen, no rotation).
      try {
        final surahs = await ref.read(surahsProvider.future);
        final (sn, vn) = verseOfTheDay(surahs, locNow);
        final su = surahs[sn - 1];
        await HomeWidget.saveWidgetData('wi_quote_text', su.verses[vn - 1]);
        await HomeWidget.saveWidgetData('wi_quote_ref', '${su.title(lang)} · $sn:$vn');
      } catch (_) {
        // Quran data unavailable (first offline launch) — widget shows
        // whatever it had; retried on the next sync.
      }

      await HomeWidget.saveWidgetData('wi_rows', prayer.today.length);
      for (var i = 0; i < prayer.today.length; i++) {
        await HomeWidget.saveWidgetData('wi_name_$i', _prayerName(s, prayer.today[i].id));
        await HomeWidget.saveWidgetData('wi_time_$i', _hm(prayer.today[i].time));
      }

      // Two weeks of times: the widgets roll over to the next prayer and
      // the next day natively, even if the app is never opened.
      final activeLoc = prayer.location!;
      final svc = ref.read(prayerServiceProvider);
      final days = svc.timesForDays(
        loc: activeLoc,
        method: settings.effectiveMethod,
        hanafiAsr: settings.hanafiAsr,
        offsets: settings.offsets,
        firstDay: locNow,
        count: 14,
      );
      await HomeWidget.saveWidgetData(
        'wi_plan',
        [
          for (final day in days)
            '${DateFormat('yyyy-MM-dd', 'en').format(day[2].time)}|'
                '${day.map((e) => _hm(e.time)).join(',')}|'
                '${day.map((e) => e.time.millisecondsSinceEpoch).join(',')}',
        ].join(';'),
      );
      await HomeWidget.saveWidgetData('wi_tz', activeLoc.tzName);

      final fmt = _untilFormats[s.localeName] ?? _untilFormats['en']!;
      await HomeWidget.saveWidgetData('wi_fmt_h', fmt.$1);
      await HomeWidget.saveWidgetData('wi_fmt_m', fmt.$2);

      for (final name in _providers) {
        // The providers live in the Kotlin package, not in the application id.
        await HomeWidget.updateWidget(qualifiedAndroidName: 'app.kira.kira.$name');
      }
    } catch (e) {
      // Never let a bonus feature crash the app (tests: dead channels).
      debugPrint('KIRAA widgets: update skipped ($e)');
    }
  }
}

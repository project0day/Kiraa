import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kira/core/constants/app_colors.dart';
import 'package:kira/core/constants/app_theme.dart';
import 'package:kira/core/constants/assets.dart';
import 'package:kira/core/constants/theme_presets.dart';
import 'package:kira/core/models/app_models.dart';
import 'package:kira/core/providers/settings_provider.dart';
import 'package:kira/core/services/settings_service.dart';
import 'package:kira/core/services/sky.dart';
import 'package:kira/core/services/weather_service.dart';
import 'package:kira/core/services/star_map.dart';
import 'package:kira/shared/widgets/sky_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('moon', () {
    // Published moments (UTC) of the phases.
    final known = {
      DateTime.utc(2024, 1, 11, 11, 57): 0.0,
      DateTime.utc(2024, 1, 18, 3, 53): 0.25,
      DateTime.utc(2024, 1, 25, 17, 54): 0.5,
      DateTime.utc(2024, 2, 2, 23, 18): 0.75,
      DateTime.utc(2024, 4, 8, 18, 21): 0.0,
      DateTime.utc(2025, 3, 14, 6, 55): 0.5,
      DateTime.utc(2026, 8, 12, 17, 37): 0.0,
      DateTime.utc(2026, 12, 24, 1, 28): 0.5,
    };
    for (final MapEntry(key: moment, value: phase) in known.entries) {
      test("$moment", () {
        final off = ((MoonPhase.at(moment).phase - phase + 0.5) % 1) - 0.5;
        expect(off.abs(), lessThan(0.006)); // about four hours
      });
    }

    test('the drawn part matches the lit part', () {
      for (final p in [0.05, 0.2, 0.25, 0.4, 0.5, 0.6, 0.75, 0.93]) {
        final moon = MoonPhase(p);
        final path = SkyPainter.litPath(moon, 100, grow: 1);
        var lit = 0, all = 0;
        for (var x = -99.0; x < 100; x += 2) {
          for (var y = -99.0; y < 100; y += 2) {
            if (x * x + y * y > 9800) continue;
            all++;
            if (path.contains(Offset(x, y))) lit++;
          }
        }
        expect(lit / all, closeTo(moon.illuminated, 0.02), reason: '$p');
        if (p < 0.45) expect(path.contains(const Offset(97, 0)), isTrue); // waxing: right
        if (p > 0.55) expect(path.contains(const Offset(-97, 0)), isTrue);
      }
    });
  });

  group('sky', () {
    const day = {
      PrayerId.fajr: 448.0,
      PrayerId.sunrise: 517.0,
      PrayerId.dhuhr: 785.0,
      PrayerId.asr: 911.0,
      PrayerId.maghrib: 1048.0,
      PrayerId.isha: 1119.0,
    };

    test('sun from sunrise to Maghrib, moon the rest of the time', () {
      for (var m = 0; m < 1440; m++) {
        final f = SkyFrame.at(m.toDouble(), day);
        expect(f.sun != null, m >= 517 && m <= 1048, reason: '$m');
        expect(f.moon != null, m <= 517 || m >= 1048, reason: '$m');
        expect(f.night, inInclusiveRange(0, 1));
      }
      expect(SkyFrame.at(785, day).night, 0);
      expect(SkyFrame.at(1300, day).night, 1);
      expect(SkyFrame.at(100, day).night, 1);
      expect(SkyFrame.at(1025, day).golden, 1);
    });

    test('colors never jump, also on the shortest and longest days', () {
      const summer = {
        PrayerId.fajr: 200.0,
        PrayerId.sunrise: 226.0,
        PrayerId.dhuhr: 760.0,
        PrayerId.asr: 1010.0,
        PrayerId.maghrib: 1290.0,
        PrayerId.isha: 1330.0,
      };
      const winter = {
        PrayerId.fajr: 480.0,
        PrayerId.sunrise: 640.0,
        PrayerId.dhuhr: 760.0,
        PrayerId.asr: 800.0,
        PrayerId.maghrib: 860.0,
        PrayerId.isha: 1000.0,
      };
      for (final d in [day, summer, winter]) {
        var before = SkyFrame.at(0, d);
        for (var m = 1; m < 1440; m++) {
          final f = SkyFrame.at(m.toDouble(), d);
          expect((f.bottom.r - before.bottom.r).abs(), lessThan(0.06), reason: '$m');
          expect((f.top.b - before.top.b).abs(), lessThan(0.06), reason: '$m');
          before = f;
        }
      }
    });
  });

  group('stars', () {
    final map = StarMap.parse(File(AppAssets.stars).readAsStringSync());

    test('sidereal time', () {
      // Meeus, example 12.b: 1987 April 10, 19:21 UT at Greenwich.
      expect(StarMap.siderealTime(DateTime.utc(1987, 4, 10, 19, 21), 0),
          closeTo(128.7378, 0.02));
    });

    test('Polaris stands in the north as high as the latitude', () {
      for (final hour in [0, 7, 15]) {
        final lst = StarMap.siderealTime(DateTime.utc(2026, 12, 27, hour), -0.58);
        final (alt, az) = StarMap.horizontal(37.95, 89.26, lst, 44.84);
        expect(alt, closeTo(44.84, 0.8));
        expect(((az + 180) % 360 - 180).abs(), lessThan(1.2));
      }
    });

    test('Sirius culminates in the south of Bordeaux', () {
      // Lower than the celestial equator by its declination.
      final (alt, az) = StarMap.horizontal(101.28, -16.72, 101.28, 44.84);
      expect(alt, closeTo(90 - 44.84 - 16.72, 0.01));
      expect(az, closeTo(180, 0.01));
    });

    test('Orion is up on a December midnight, not on a June one', () {
      bool orion(DateTime t) {
        final lst = StarMap.siderealTime(t, -0.58);
        final (alt, az) = StarMap.horizontal(83.82, -1.2, lst, 44.84);
        return StarMap.project(alt, az, 44.84) != null;
      }

      expect(orion(DateTime.utc(2026, 12, 26, 23, 30)), isTrue);
      expect(orion(DateTime.utc(2026, 6, 26, 23, 30)), isFalse);
      expect(map.visible(DateTime.utc(2026, 12, 26, 23, 30), 44.84, -0.58).length,
          inInclusiveRange(150, 900));
    });

    test('the sun and the moon rise and set at the horizon', () {
      for (final at in [SkyPainter.sunAt, SkyPainter.moonAt]) {
        expect(at(0).dx, lessThan(at(1).dx));
        expect(at(0).dy, greaterThan(400));
        expect(at(0.5).dy, inInclusiveRange(120, 160)); // under the city pill
      }
    });
  });

  test('a shooting star every few seconds, never two at once', () {
    var seen = 0;
    var before = false;
    for (var t = 0.0; t < 110; t += 0.02) {
      final now = Meteor.at(t) != null;
      if (now && !before) seen++;
      before = now;
    }
    expect(seen, 10);
  });

  group('weather', () {
    test('reads the answer of the service', () {
      final w = Weather.parse(
          '{"current":{"time":"2026-12-26T21:00","temperature_2m":8.6,"weather_code":61}}',
          DateTime(2026))!;
      expect(w.celsius, 8.6);
      expect(w.kind, WeatherKind.rain);
      expect(w.sky, SkyWeather.rain);
    });
    test('anything else is no weather', () {
      for (final body in ['', '[]', '{}', '{"current":{}}', '<html>']) {
        expect(Weather.parse(body, DateTime(2026)), isNull);
      }
    });
    test('codes', () {
      expect(Weather.kindOf(0), WeatherKind.clear);
      expect(Weather.kindOf(3), WeatherKind.cloudy);
      expect(Weather.kindOf(75), WeatherKind.snow);
      expect(Weather.kindOf(80), WeatherKind.rain);
      expect(Weather.kindOf(86), WeatherKind.snow);
      expect(Weather.kindOf(95), WeatherKind.storm);
    });
    test('only a rounded place is sent', () => expect(WeatherService.round(44.837789), 44.8));
  });

  test('clouds gather and break up, and always suit the weather', () {
    for (final w in SkyWeather.values) {
      final covers = [for (var t = 0; t < 600; t++) SkyPainter.coverOf(w, t.toDouble())];
      expect(covers.every((c) => c >= 0 && c <= 1), isTrue, reason: w.name);
      expect(covers.reduce(math.max) - covers.reduce(math.min), greaterThan(0.1), reason: w.name);
    }
  });

  group('settings', () {
    test('an untouched old look becomes the living sky', () {
      final s = SettingsState.fromJson(
          {'bgStyle': 'photo', 'standardBg': 'emeraldNight', 'bgSolid': 0xFF091B26});
      expect(s.bgStyle, BgStyle.sky);
      expect(s.bgSolid, isNull);
      expect(s.showArabic, isTrue);
    });
    test('an old choice is kept', () {
      final photo = SettingsState.fromJson({'bgStyle': 'photo', 'customBg': '/a.jpg'});
      expect((photo.bgStyle, photo.customBgPath), (BgStyle.photo, '/a.jpg'));
      final solid = SettingsState.fromJson({'bgStyle': 'solid', 'bgSolid': 0xFF331B2E});
      expect((solid.bgStyle, solid.bgSolid), (BgStyle.solid, 0xFF331B2E));
      expect(SettingsState.fromJson({'bgStyle': 'photo', 'standardBg': 'desert'}).bgStyle,
          BgStyle.photo);
    });
    test('a photo follows the finger and never leaves the window', () {
      const image = Size(2000, 1000), window = Size(400, 480);
      const at = Offset(200, 200);
      // Fills the height: 960 wide, so 280 to spare on each side.
      final left = const PhotoFrame().moved(
          image: image, window: window, from: at, to: at - const Offset(140, 50), zoom: 1);
      expect([left.x, left.y, left.zoom], [closeTo(0.5, 1e-9), 0, 1]);
      final far = left.moved(
          image: image, window: window, from: at, to: at + const Offset(5000, 0), zoom: 1);
      expect(far.x, -1);
      final near = const PhotoFrame().moved(
          image: image, window: window, from: window.center(Offset.zero),
          to: window.center(Offset.zero), zoom: 2);
      expect([near.x, near.y, near.zoom], [closeTo(0, 1e-9), closeTo(0, 1e-9), 2]);
      final kept = SettingsState.fromJson(SettingsState(photoFrame: left).toJson()).photoFrame;
      expect((kept.x, kept.y, kept.zoom), (left.x, left.y, left.zoom));
      expect(PhotoFrame.fromJson([1, 'a', 2]).zoom, 1);
      expect(PhotoFrame.fromJson([0, 9, 90]).zoom, PhotoFrame.maxZoom);
    });
    test('everything new survives a restart', () {
      const s = SettingsState(
        darkPreset: ThemePreset.garnet,
        lightPreset: ThemePreset.mint,
        bgStyle: BgStyle.gradient,
        liveSky: false,
        mosque: false,
        mosqueArt: MosqueArt.court,
        weather: false,
        gradientShape: GradientShape.glow,
        solidStep: 3,
        bgGradTop: 0xFF112233,
        showArabic: false,
        showTranslit: true,
        showTranslation: true,
        translationLang: 'es',
      );
      final back = SettingsState.fromJson(
          jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
      expect(back.toJson(), s.toJson());
    });

    Future<ProviderContainer> open() async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer(overrides: [
        sharedPrefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('one line of the verses always stays on', () async {
      final c = await open();
      final set = c.read(settingsProvider.notifier);
      await set.setAyahParts(arabic: false);
      expect(c.read(settingsProvider).showArabic, isTrue);
      await set.setAyahParts(translit: true);
      await set.setAyahParts(arabic: false);
      final s = c.read(settingsProvider);
      expect((s.showArabic, s.showTranslit, s.showTranslation), (false, true, false));
    });

    test('a theme is shown at once; day and night keep one each', () async {
      final c = await open();
      final set = c.read(settingsProvider.notifier);
      await set.setPreset(ThemePreset.dawn);
      expect(c.read(settingsProvider).themeMode, ThemeMode.light);
      await set.setThemeMode(ThemeMode.system);
      await set.setPreset(ThemePreset.lagoon);
      final s = c.read(settingsProvider);
      expect((s.themeMode, s.lightPreset, s.darkPreset),
          (ThemeMode.system, ThemePreset.dawn, ThemePreset.lagoon));
    });
  });

  test('text is readable in every theme', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final p in ThemePreset.values) {
      final theme = AppTheme.build(p);
      final scheme = theme.colorScheme;
      final kira = theme.extension<KiraPalette>()!;
      final low = p.dark ? kira.bgBottom : Color.lerp(kira.bgTop, kira.bgBottom, 0.65)!;
      for (final bg in [kira.bgTop, low, scheme.surface, scheme.surfaceContainerHighest]) {
        expect(ratio(scheme.onSurface, bg), greaterThan(7), reason: '${p.name} text');
        expect(ratio(scheme.onSurfaceVariant, bg), greaterThan(4.5), reason: '${p.name} muted');
        expect(ratio(kira.accentGold, bg), greaterThan(4.2), reason: '${p.name} accent');
      }
      expect(ratio(scheme.onPrimary, kira.accentGold), greaterThan(4.5), reason: p.name);
    }
  });

  test('verse texts: one line for every verse of the Quran', () {
    final surahs = (jsonDecode(File(AppAssets.quranData).readAsStringSync())
        as Map<String, dynamic>)['surahs'] as List;
    final total = surahs.fold<int>(0, (n, s) => n + ((s as Map)['ayahs'] as List).length);
    expect(total, 6236);
    for (final name in [
      'ayah_ru', 'ayah_en', 'ayah_fr', 'ayah_es', 'translit_latin', 'translit_cyrillic', //
    ]) {
      final lines = (jsonDecode(File('assets/data/$name.json').readAsStringSync()) as List)
          .cast<String>();
      expect(lines.length, total, reason: name);
      for (final (i, l) in lines.indexed) {
        expect(l.trim(), isNotEmpty, reason: '$name $i');
        expect(l.contains(RegExp(r'[<>|\r\n]|&\w+;')), isFalse, reason: '$name $i: $l');
      }
    }
    final ru = jsonDecode(File('assets/data/ayah_ru.json').readAsStringSync()) as List;
    expect(ru.first, contains('Аллаха'));
    final tr = jsonDecode(File('assets/data/translit_cyrillic.json').readAsStringSync()) as List;
    expect(tr[1], startsWith('Ал-Хамду Лиллӓһи Рабби'));
    expect(tr[5], startsWith('Иһдинӓ'));
    expect(tr[6223], endsWith('Йӱлад'));
  });
}

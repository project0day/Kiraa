import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kira/features/settings/support_cards.dart';
import 'package:kira/shared/widgets/kira_widgets.dart';
import 'package:kira/app/app.dart';
import 'package:kira/app/router.dart';
import 'package:kira/core/constants/assets.dart';
import 'package:kira/core/constants/theme_presets.dart';
import 'package:kira/core/l10n/app_localizations.dart';
import 'package:kira/core/models/app_models.dart';
import 'package:kira/core/providers/compass_providers.dart';
import 'package:kira/core/providers/azkar_provider.dart';
import 'package:kira/core/providers/prayer_providers.dart';
import 'package:kira/core/providers/quran_providers.dart';
import 'package:kira/core/providers/settings_provider.dart';
import 'package:kira/core/providers/weather_provider.dart';
import 'package:kira/core/services/prayer_service.dart';
import 'package:kira/core/services/settings_service.dart';
import 'package:kira/core/services/weather_service.dart';
import 'package:kira/features/calendar/calendar_screen.dart';
import 'package:kira/features/settings/live_widget_preview.dart';
import 'package:kira/features/settings/photo_frame_screen.dart';
import 'package:kira/shared/widgets/kira_icon.dart';
import 'package:kira/shared/widgets/sky_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// The clock of the app stopped at a moment.
class _StoppedClock extends PrayerService {
  _StoppedClock(this.moment);
  final DateTime moment;

  @override
  DateTime nowIn(LocationData loc) => tz.TZDateTime.from(moment, tz.getLocation(loc.tzName));

  @override
  NextPrayerInfo? nextPrayer(
          {required List<PrayerEntry> today,
          required List<PrayerEntry> tomorrow,
          required DateTime now}) =>
      super.nextPrayer(today: today, tomorrow: tomorrow, now: moment);
}

class _FixedWeather extends WeatherService {
  const _FixedWeather(this.kind);
  final WeatherKind kind;

  @override
  Future<Weather?> fetch(double lat, double lng) async =>
      Weather(celsius: 8.6, kind: kind, at: DateTime.now());
}

/// Opens every screen with the real fonts, in both themes and on a small
/// phone, and fails on any exception or layout overflow.
///
/// Set KIRAA_SHOTS=folder to also write PNG screenshots.
void main() {
  final shots = Platform.environment['KIRAA_SHOTS'];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tzdata.initializeTimeZones();
    await SkyAssets.load();
    SkyPainter.cloudCoarseness = shots == null ? 12 : 3;
    expect(SkyAssets.loaded!.clouds, isNotNull);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('com.ryanheise.just_audio.methods'),
            (_) async => <Object?, Object?>{});
    // The media player keeps its covers in a cache folder.
    final folder = Directory.systemTemp.createTempSync('kiraa_test');
    addTearDown(() {
      try {
        folder.deleteSync(recursive: true);
      } catch (_) {}
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => folder.path);
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final f in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(f['family'] as String);
      for (final font in f['fonts'] as List<dynamic>) {
        loader.addFont(rootBundle.load((font as Map<String, dynamic>)['asset'] as String));
      }
      await loader.load();
    }
  });

  const location = LocationData(
      label: 'Paris',
      labelRu: 'Париж',
      lat: 48.8566,
      lng: 2.3522,
      tzName: 'Europe/Paris');

  Future<void> open(WidgetTester tester, String route,
      {required ThemeMode theme, required Size size, required String name,
      SettingsState look = const SettingsState(), DateTime? at, WeatherKind? weather,
      double scroll = 0, double heading = 95, bool meteor = false, bool placing = false, Future<void> Function()? during, void Function()? check}) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2
      ..padding = const FakeViewPadding(top: 60, bottom: 40);
    addTearDown(tester.view.reset);

    final setup = route != '/onboarding' && route != '/location-setup';
    SharedPreferences.setMockInitialValues({
      'kira.settings.v1': jsonEncode(look.copyWith(
        onboarded: route != '/onboarding',
        localeCode: Platform.environment['KIRAA_LANG'] ?? 'ru',
        themeMode: theme,
        location: setup ? location : null,
      ).toJson()),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      if (at != null) prayerServiceProvider.overrideWithValue(_StoppedClock(at)),
      if (weather != null)
        weatherServiceProvider.overrideWithValue(_FixedWeather(weather)),
      compassProvider.overrideWith(
          (ref) => Stream.value(CompassState(heading: heading, accuracy: 15))),
    ]);
    // Loaded before the first frame: the home screen asks for it at once, and
    // a load started inside the fake clock would never finish.
    await tester.runAsync(() => container.read(ayahTextsProvider.future));
    rootBundle.clear();
    await tester.runAsync(() => container.read(azkarProvider.future));
    await tester.runAsync(() => container.read(namesProvider.future));
    // Tests have no network, so map tiles always fail; nothing else may.
    final report = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('tile.openstreetmap.org')) report?.call(d);
    };
    final boundary = GlobalKey();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(key: boundary, child: const KiraApp()),
    ));
    final GoRouter router = container.read(routerProvider);
    if (placing) {
      // The home screen is always there first and measures the picture.
      router.go('/');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      unawaited(router.push(route));
    } else {
      router.go(route);
    }
    // Real async work (assets, SVG decoding) interleaved with frames.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      // Pictures in decorations, such as the swatches.
      for (final e in find.byType(DecoratedBox).evaluate()) {
        final d = (e.widget as DecoratedBox).decoration;
        if (d is BoxDecoration && d.image != null) await precacheImage(d.image!.image, e);
      }
    });
    await tester.pump(const Duration(milliseconds: 50));
    if (meteor) {
      // The clock of the sky started with the first frame.
      var seconds = 0.0;
      while (Meteor.at(seconds + 2.4) == null || Meteor.at(seconds + 2.4)!.progress < 0.4) {
        await tester.pump(const Duration(milliseconds: 50));
        seconds += 0.05;
      }
    }
    if (placing) {
      final button = find.text('Подвинуть фото');
      await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.dragFrom(const Offset(160, 200), const Offset(-30, 20));
      await tester.pump();
    }
    if (during != null) await during();
    if (scroll > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -scroll));
      await tester.pump(const Duration(seconds: 1));
    }

    if (shots != null) {
      debugDisableShadows = false; // real soft shadows on the pictures
      for (final o in tester.allRenderObjects) {
        o.markNeedsPaint();
      }
      await tester.pump();
      await tester.runAsync(() async {
        final image = await (boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      debugDisableShadows = true;
    }
    expect(tester.takeException(), isNull);
    check?.call();

    // Dispose the tree and the timers it owns.
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 60));
    FlutterError.onError = report;
  }

  const phone = Size(393, 852);
  // Bordeaux, 27 December 2026 (UTC+1).
  DateTime hm(int h, int m) => DateTime.utc(2026, 12, 27, h - 1, m);
  final hours = {
    'night': (hm(5, 30), WeatherKind.clear),
    'dawn': (hm(8, 5), WeatherKind.clear),
    'noon': (hm(13, 20), WeatherKind.clear),
    'rain': (hm(15, 30), WeatherKind.rain),
    'clouds': (hm(12, 10), WeatherKind.cloudy),
    'partly': (hm(11, 0), WeatherKind.partly),
    'golden': (hm(16, 45), WeatherKind.clear),
    'dusk': (hm(17, 35), WeatherKind.partly),
    'snow': (hm(21, 40), WeatherKind.snow),
    'late': (hm(22, 40), WeatherKind.clear),
  };
  for (final MapEntry(key: name, value: (at, weather)) in hours.entries) {
    testWidgets('sky at $name', (t) => open(t, '/',
        theme: ThemeMode.dark, size: phone, name: 'sky-$name', at: at, weather: weather, check: () {
      // City on top, the whole schedule above the floating bar.
      expect(t.getBottomLeft(find.text('Париж')).dy, lessThan(90));
      expect(t.getBottomLeft(find.text('Иша').first).dy, lessThan(740));
      expect(find.textContaining('9°'), findsOneWidget);
      // The time in the city, whatever the phone is set to.
      String two(int v) => '$v'.padLeft(2, '0');
      expect(find.text('${two(at.hour + 1)}:${two(at.minute)}'), findsOneWidget);
    }));
  }

  testWidgets('the sky lives on while the sheet moves', (t) => open(t, '/', theme: ThemeMode.dark,
      size: phone, name: 'sky-scroll', at: hm(23, 40), weather: WeatherKind.clear,
      during: () async {
        // The strip of sky under the city, which the sheet does not reach.
        Future<List<int>> sky() async => (await t.runAsync(() async {
              final shot = await t
                  .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
                  .toImage();
              final bytes = (await shot.toByteData())!.buffer.asUint8List();
              return bytes.sublist(shot.width * 4 * 100, shot.width * 4 * 180);
            }))!;
        final finger = await t.startGesture(const Offset(200, 600));
        Future<void> drag(int frames) async {
          for (var i = 0; i < frames; i++) {
            await finger.moveBy(Offset(0, i.isEven ? -4 : 2));
            await t.pump(const Duration(milliseconds: 16));
          }
        }

        await drag(20);
        final still = t.widget<SnapshotWidget>(find.byType(SnapshotWidget).first).controller;
        expect(still.allowSnapshotting, isTrue);
        final before = await sky();
        await drag(40);
        expect(await sky(), isNot(orderedEquals(before)));
        await finger.up();
        await t.pump(const Duration(seconds: 1));
      }));

  for (final (name, size) in [('', phone), (' on a small phone', const Size(320, 640))]) {
    testWidgets('city search$name', (t) => open(t, '/settings', theme: ThemeMode.dark, size: size,
        name: 'search${size.width.round()}', during: () async {
          final BuildContext context = t.element(find.byType(Scaffold).last);
          unawaited(GoRouter.of(context).push('/location-setup'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          await t.ensureVisible(find.text('Выбрать город'));
          await t.pump();
          await t.tap(find.text('Выбрать город'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          expect(find.text('Крупные города'), findsOneWidget);
          await t.enterText(find.byType(TextField), 'мос');
          for (var i = 0; i < 60 && find.text('Москва').evaluate().isEmpty; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
            await t.pump(const Duration(milliseconds: 100));
          }
          expect(find.text('Москва'), findsOneWidget);
          expect(find.textContaining('Россия'), findsWidgets);
        }));
  }

  // The pictures of the widget picker come from here too.
  for (final lang in ['ru', 'en', 'fr', 'es', 'it', 'ar']) {
    testWidgets('live widgets · $lang', (t) async {
      SharedPreferences.setMockInitialValues({
        'kira.settings.v1': jsonEncode(const SettingsState()
            .copyWith(onboarded: true, localeCode: lang, location: location)
            .toJson()),
      });
      final prefs = await SharedPreferences.getInstance();
      for (final (at, hour) in [(hm(10, 15), 'day'), (hm(23, 30), 'night')]) {
        final container = ProviderContainer(overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          prayerServiceProvider.overrideWithValue(_StoppedClock(at)),
        ]);
        for (final look in lang == (Platform.environment['KIRAA_LANG'] ?? 'ru') ? LiveLook.values : [LiveLook.dark]) {
          final key = GlobalKey();
          Future<void> show(LiveFamily f) async {
            await t.pumpWidget(UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                locale: Locale(lang),
                localizationsDelegates: S.localizationsDelegates,
                supportedLocales: S.supportedLocales,
                home: Material(
                  type: MaterialType.transparency,
                  child: Center(
                      child: RepaintBoundary(
                          key: key, child: LiveWidgetPreview(family: f, look: look))),
                ),
              ),
            ));
            await t.pump();
            await t.runAsync(() async {
              for (final e in find.byType(Image).evaluate()) {
                await precacheImage((e.widget as Image).image, e);
              }
            });
            await t.pump(const Duration(seconds: 1));
            expect(t.takeException(), isNull);
          }

          for (final f in LiveFamily.values) {
            await show(f);
            if (f != LiveFamily.names && f != LiveFamily.ramadan) {
              expect(find.textContaining(RegExp(r'^\d+:\d\d:\d\d$')), findsOneWidget);
            } else {
              await t.runAsync(() => container.read(namesProvider.future));
              await t.pump(const Duration(milliseconds: 50));
            }
            if (shots == null) continue;
            await t.runAsync(() async {
              final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
                  .toImage(pixelRatio: 2.5);
              final png = await image.toByteData(format: ui.ImageByteFormat.png);
              File('$shots/live/${lang}_${hour}_${look.name}_${f.name}.png')
                ..createSync(recursive: true)
                ..writeAsBytesSync(png!.buffer.asUint8List());
            });
          }
        }
        await t.pumpWidget(const SizedBox());
        container.dispose();
      }
      await t.pump(const Duration(seconds: 60));
    });
  }

  for (final (size, theme) in [(phone, ThemeMode.dark), (const Size(320, 640), ThemeMode.light)]) {
    for (final r in [
      '/calendar', '/ramadan', '/tasbih', '/azkar/morning', '/names', '/downloads', '/memorize/112', //
      '/mosques', '/settings/notifications',
    ]) {
      testWidgets('more: $r ${size.width.round()}', (t) => open(t, r,
          theme: theme, size: size, name: 'more${r.replaceAll('/', '-')}-${size.width.round()}'));
    }
  }

  // The same way each time, one step further.
  for (final (step, name) in ['next-year', 'dates', 'eid', 'day'].indexed) {
    testWidgets('calendar: $name', (t) => open(t, '/calendar',
        theme: step.isEven ? ThemeMode.dark : ThemeMode.light, size: phone,
        name: 'calendar-$name', during: () async {
      Future<void> tap(Finder f) async {
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      }

      final next = find.byWidgetPredicate((w) => w is KiraIcon && w.asset == KiraIcons.next);
      for (var i = 0; i < 12; i++) {
        await tap(next);
      }
      // The last month is the same month of the next year.
      final button = find.ancestor(of: next, matching: find.byType(IconButton));
      expect(t.widget<IconButton>(button).onPressed, isNull);
      final s = S.of(t.element(find.byType(CalendarScreen)));
      if (step >= 1) {
        await tap(find.text(s.calendarDates));
        for (final e in [s.eventRamadan, s.eventEidFitr, s.eventEidAdha]) {
          expect(find.text(e), findsWidgets);
        }
      }
      if (step >= 2) {
        await tap(find.text(s.eventEidFitr).first);
        expect(find.textContaining(s.eventEidFitr), findsOneWidget);
      }
      if (step >= 3) {
        await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, 900));
        await t.pump(const Duration(milliseconds: 500));
        await tap(find.text('1').first);
        expect(find.text(s.prayerMaghrib), findsNWidgets(2));
      }
    }));
  }

  testWidgets('shooting star', (t) => open(t, '/', theme: ThemeMode.dark, size: phone,
      name: 'sky-meteor', at: hm(23, 40), weather: WeatherKind.clear, meteor: true));

  final looks = {
    'gradient-dark': (const SettingsState(bgStyle: BgStyle.gradient), ThemeMode.dark, hm(22, 0)),
    'gradient-light': (const SettingsState(bgStyle: BgStyle.gradient, gradientShape: GradientShape.glow),
        ThemeMode.light, hm(10, 0)),
    'gradient-light-night': (const SettingsState(bgStyle: BgStyle.gradient, lightPreset: ThemePreset.mint),
        ThemeMode.light, hm(22, 0)),
    'solid-plain': (const SettingsState(bgStyle: BgStyle.solid, liveSky: false, solidStep: 3,
        lightPreset: ThemePreset.dawn), ThemeMode.light, hm(22, 0)),
    'photo-live': (const SettingsState(bgStyle: BgStyle.photo, standardBg: StandardBg.desert,
        darkPreset: ThemePreset.midnight), ThemeMode.dark, hm(22, 0)),
    'photo-plain': (const SettingsState(bgStyle: BgStyle.photo, standardBg: StandardBg.kaaba,
        liveSky: false, darkPreset: ThemePreset.garnet), ThemeMode.dark, hm(22, 0)),
    'palm-night': (const SettingsState(mosqueArt: MosqueArt.palm), ThemeMode.dark, hm(23, 0)),
    'palm-day': (const SettingsState(mosqueArt: MosqueArt.palm), ThemeMode.dark, hm(11, 0)),
    'court-night': (const SettingsState(mosqueArt: MosqueArt.court), ThemeMode.dark, hm(23, 0)),
    'court-day': (const SettingsState(mosqueArt: MosqueArt.court), ThemeMode.dark, hm(11, 0)),
    'no-mosque-night': (const SettingsState(mosque: false), ThemeMode.dark, hm(23, 30)),
    'no-mosque-day': (const SettingsState(mosque: false), ThemeMode.dark, hm(11, 0)),
    'sunrise': (const SettingsState(mosque: false), ThemeMode.dark, hm(8, 55)),
    'sky-sand': (const SettingsState(), ThemeMode.light, hm(12, 0)),
  };
  for (final MapEntry(key: name, value: (look, theme, at)) in looks.entries) {
    testWidgets('background $name', (t) => open(t, '/', theme: theme, size: phone,
        name: 'bg-$name', look: look, at: at, weather: WeatherKind.clear));
    testWidgets('appearance with $name', (t) => open(t, '/settings/appearance', theme: theme,
        size: phone, name: 'app-$name', look: look, at: at, scroll: 640));
  }
  // A landscape and a portrait photo of the user's own.
  final wide = File('assets/images/player_bg.jpg').absolute.path;
  final tall = File('assets/images/bg_kaaba.jpg').absolute.path;
  for (final (name, look, theme) in [
    ('wide', SettingsState(bgStyle: BgStyle.photo, customBgPath: wide), ThemeMode.dark),
    ('tall', SettingsState(bgStyle: BgStyle.photo, customBgPath: tall,
        photoFrame: const PhotoFrame(0.4, -1, 1.5)), ThemeMode.light),
  ]) {
    testWidgets('own photo $name', (t) => open(t, '/', theme: theme, size: phone,
        name: 'own-$name', look: look, at: hm(22, 0), weather: WeatherKind.cloudy));
    testWidgets('own photo $name: placing', (t) => open(t, '/settings/appearance', theme: theme,
        size: phone, name: 'own-$name-frame', look: look, at: hm(22, 0), placing: true, check: () {
          expect(find.byType(PhotoFrameScreen), findsOneWidget);
        }));
    testWidgets('own photo $name: placing on a small phone', (t) => open(t, '/settings/appearance',
        theme: theme, size: const Size(320, 640), name: 'own-$name-frame-small', look: look,
        at: hm(22, 0), placing: true));
  }

  testWidgets('map: arrow and beam follow the compass', (t) => open(t, '/qibla-map',
      theme: ThemeMode.dark, size: phone, name: 'map-aligned', heading: 119.2, check: () {
        expect(find.text('Выровнено по Кибле'), findsOneWidget);
      }));
  testWidgets('rest of the home sheet', (t) => open(t, '/', theme: ThemeMode.dark, size: phone,
      name: 'home-scrolled', at: hm(16, 0), weather: WeatherKind.clear, scroll: 600,
      look: const SettingsState(showTranslit: true, showTranslation: true)));

  final readers = {
    'all': const SettingsState(showTranslit: true, showTranslation: true),
    'translit': const SettingsState(showArabic: false, showTranslit: true),
    'translation': const SettingsState(showArabic: false, showTranslation: true, translationLang: 'fr'),
  };
  for (final MapEntry(key: name, value: look) in readers.entries) {
    testWidgets('reader: $name', (t) => open(t, name == 'all' ? '/reader/1' : '/reader/112',
        theme: ThemeMode.dark, size: phone, name: 'reader-$name', look: look));
    testWidgets('quote: $name', (t) => open(t, '/quote',
        theme: ThemeMode.light, size: const Size(320, 640), name: 'quote-$name', look: look));
  }

  const routes = {
    'home': '/',
    'qibla': '/qibla',
    'map': '/qibla-map',
    'quran': '/quran',
    'details': '/prayer-details',
    'reader': '/reader/36',
    'player': '/player/36',
    'quote': '/quote',
    'settings': '/settings',
    'notifications': '/settings/notifications',
    'adjust': '/settings/adjust',
    'appearance': '/settings/appearance',
    'widgets': '/settings/widgets',
    'about': '/settings/about',
    'language': '/settings/language',
    'onboarding': '/onboarding',
    'location': '/location-setup',
  };

  for (final size in const [Size(393, 852), Size(320, 640)]) {
    testWidgets('about · wallets ${size.width.toInt()}', (t) => open(t, '/settings/about',
        theme: ThemeMode.dark, size: size, name: 'about-wallets-${size.width.toInt()}', during: () async {
      final tile = find.text('ETH · BTC · Gram');
      await t.ensureVisible(tile);
      await t.pump();
      await t.tap(tile);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text(SupportLinks.gramComment), findsOneWidget);
    }));
  }

  testWidgets('about · the last row ends above the navigation bar', (t) => open(t, '/settings/about',
      theme: ThemeMode.dark, size: const Size(393, 852), name: 'about-end', scroll: 5000, check: () {
    final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
    final bar = t.view.padding.bottom / t.view.devicePixelRatio;
    expect(t.getBottomLeft(find.byType(SurfaceCard).last).dy, lessThan(screen - bar));
  }));

  for (final MapEntry(key: name, value: route) in routes.entries) {
    testWidgets('$name · dark', (t) =>
        open(t, route, theme: ThemeMode.dark, size: const Size(393, 852), name: '$name-dark'));
    testWidgets('$name · light', (t) =>
        open(t, route, theme: ThemeMode.light, size: const Size(393, 852), name: '$name-light'));
    testWidgets('$name · small phone', (t) =>
        open(t, route, theme: ThemeMode.dark, size: const Size(320, 640), name: '$name-small'));
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kira/core/models/app_models.dart';
import 'package:kira/core/providers/place_providers.dart';
import 'package:kira/core/providers/settings_provider.dart';
import 'package:kira/core/providers/weather_provider.dart';
import 'package:kira/core/services/place_catalog.dart';
import 'package:kira/core/services/settings_service.dart';
import 'package:kira/core/services/weather_service.dart';
import 'package:kira/features/settings/live_widget_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class _Offline extends WeatherService {
  const _Offline();
  @override
  Future<Weather?> fetch(double lat, double lng) async => null;
}

const _bordeaux = LocationData(
    label: 'Bordeaux', lat: 44.841, lng: -0.58, tzName: 'Europe/Paris');

void main() {
  group('places', () {
    late final PlaceCatalog all;
    setUpAll(() {
      all = PlaceCatalog.parse(File('assets/data/places.txt').readAsStringSync());
    });

    test('small and large places are found in any language and spelling', () {
      expect(all.length, greaterThan(150000));
      for (final (query, label, zone) in [
        ('бордо', 'Bordeaux', 'Europe/Paris'),
        ('merignac', 'Mérignac', 'Europe/Paris'),
        ('Хасавюрт', 'Khasavyurt', 'Europe/Moscow'),
        ('грозный', 'Grozny', 'Europe/Moscow'),
        ('saint denis', 'Saint-Denis', 'Europe/Paris'),
        ('MOSCÚ', 'Moscow', 'Europe/Moscow'),
        ('Казань', 'Kazan', 'Europe/Moscow'),
        ('new york', 'New York', 'America/New_York'),
      ]) {
        final found = all.search(query);
        expect(
            found.any((p) =>
                (p.location.labelEn == label || p.location.label == label) &&
                p.location.tzName == zone),
            isTrue,
            reason: '$query: ${found.take(5).map((p) => p.location.labelEn)}');
      }
      expect(all.search('Paris').first.location.tzName, 'Europe/Paris');
      expect(all.search('Paris').length, greaterThan(3));
      expect(all.search('мос').first.location.labelRu, 'Москва');
      expect(all.search('  '), isEmpty);
      expect(all.search('zzzzqq'), isEmpty);
    });

    test('names and regions come in the language of the app', () {
      final p = all.search('Казань').first;
      expect(p.location.labelFor(const Locale('ru')), 'Казань');
      expect(p.whereabouts(const Locale('ru')), contains('Россия'));
      expect(p.whereabouts(const Locale('fr')), contains('Russie'));
    });

    test('every place has a real time zone and position', () {
      tzdata.initializeTimeZones();
      final zones = <String>{};
      for (var i = 0; i < all.length; i += 7) {
        final l = all[i].location;
        zones.add(l.tzName);
        expect(l.lat.abs() <= 90 && l.lng.abs() <= 180, isTrue);
        expect(l.label, isNotEmpty);
      }
      expect(zones.where((z) => !tz.timeZoneDatabase.locations.containsKey(z)), isEmpty);
    });

    test('a GPS point is named after its town', () {
      expect(all.nearest(44.8378, -0.5792)!.location.labelRu, 'Бордо');
      expect(all.nearest(55.75, 37.62)!.location.labelRu, 'Москва');
      expect(all.nearest(-48, -140), isNull);
    });
  });

  Future<ProviderContainer> start(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues({
      'kira.settings.v1': jsonEncode(const SettingsState(location: _bordeaux).toJson()),
      ...saved,
    });
    final c = ProviderContainer(overrides: [
      sharedPrefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
      weatherServiceProvider.overrideWithValue(const _Offline()),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  String weather(Duration age, {double lat = 44.841}) => jsonEncode({
        'lat': lat,
        'lng': -0.58,
        'w': Weather(celsius: 7, kind: WeatherKind.rain, at: DateTime.now().subtract(age)).toJson(),
      });

  test('the weather is known from the first frame', () async {
    var c = await start({'kira.weather.v1': weather(const Duration(minutes: 50))});
    expect(c.read(weatherProvider)?.kind, WeatherKind.rain);
    c = await start({'kira.weather.v1': weather(const Duration(days: 2))});
    expect(c.read(weatherProvider), isNull, reason: 'too old');
    c = await start({'kira.weather.v1': weather(Duration.zero, lat: 10)});
    expect(c.read(weatherProvider), isNull, reason: 'another place');
    c = await start({'kira.weather.v1': '{oops'});
    expect(c.read(weatherProvider), isNull);
  });

  test('recent places: latest first, no doubles, kept', () async {
    final c = await start({});
    final recent = c.read(recentPlacesProvider.notifier);
    for (var i = 0; i < 8; i++) {
      await recent.add(_bordeaux.copyWith(label: 'P$i', lat: i.toDouble()));
    }
    await recent.add(_bordeaux.copyWith(label: 'P5', lat: 5));
    expect(c.read(recentPlacesProvider).map((p) => p.label), ['P5', 'P7', 'P6', 'P4', 'P3', 'P2']);
    c.invalidate(recentPlacesProvider);
    expect(c.read(recentPlacesProvider).first.label, 'P5');
  });

  test('every home-screen widget can really be added', () {
    const res = 'android/app/src/main/res';
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final providers = Directory('$res/xml')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('appwidget_') && !f.path.contains('_live_'))
        .toList();
    expect(providers.length, 15);
    for (final f in providers) {
      final xml = f.readAsStringSync();
      final activity = RegExp('configure="([^"]+)"').firstMatch(xml)!.group(1)!;
      expect(activity, 'app.kira.kira.WidgetConfigActivity');
      expect(manifest, contains('.WidgetConfigActivity'));
      final layout = RegExp('previewLayout="@layout/([^"]+)"').firstMatch(xml)!.group(1)!;
      final preview = File('$res/layout/$layout.xml').readAsStringSync();
      expect(preview, contains('@drawable/widget_bg_'));
      expect(preview, isNot(contains('android:text=""')), reason: layout);
      final image = RegExp('previewImage="@drawable/([^"]+)"').firstMatch(xml)!.group(1)!;
      expect(File('$res/drawable-nodpi/$image.webp').existsSync(), isTrue);
    }

    // The widgets with a countdown.
    final service = File('lib/core/services/widget_service.dart').readAsStringSync();
    for (final f in LiveFamily.values) {
      final key = f.native.toLowerCase();
      expect(manifest, contains('android:name=".${f.native}Widget"'));
      expect(manifest, contains('@xml/appwidget_live_$key'));
      expect(service, contains("'${f.native}Widget'"));
      final xml = File('$res/xml/appwidget_live_$key.xml').readAsStringSync();
      expect(xml, contains('@layout/widget_$key"'));
      if (f != LiveFamily.sky) expect(xml, contains('"app.kira.kira.WidgetConfigActivity"'));
      for (final lang in ['', '-ru', '-fr', '-es', '-it', '-ar']) {
        expect(File('$res/drawable$lang-nodpi/widget_preview_live_$key.webp').existsSync(), isTrue,
            reason: '$key$lang');
      }
      final layout = File('$res/layout/widget_$key.xml').readAsStringSync();
      if (f != LiveFamily.names) expect(layout, contains('<Chronometer'));
      expect(layout, isNot(contains('<View')), reason: 'not allowed in widgets');
    }
  });
}

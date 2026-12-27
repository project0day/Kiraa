import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/weather_service.dart';
import 'settings_provider.dart';

final weatherServiceProvider = Provider<WeatherService>((ref) => const WeatherService());

/// Weather of the chosen place; null while unknown or switched off.
final weatherProvider = NotifierProvider<WeatherController, Weather?>(WeatherController.new);

class WeatherController extends Notifier<Weather?> {
  static const _fresh = Duration(minutes: 30);
  static const _expired = Duration(hours: 2);

  /// Good enough to begin with while the fresh one is on its way.
  static const _usable = Duration(hours: 12);

  static const _key = 'kira.weather.v1';

  (double, double)? _place;
  int _request = 0;

  @override
  Weather? build() {
    _place = ref.watch(settingsProvider.select((s) {
      final l = s.weather ? s.location : null;
      return l == null ? null : (l.lat, l.lng);
    }));
    _request++;
    if (_place == null) return null;
    final timer = Timer.periodic(const Duration(minutes: 10), (_) => refresh());
    ref.onDispose(timer.cancel);
    Future.microtask(refresh);
    return _remembered();
  }

  /// The last known weather of this place, so that the sky is right from the
  /// first frame. Fresh weather then takes its place.
  Weather? _remembered() {
    try {
      final saved = ref.read(sharedPrefsProvider).getString(_key);
      if (saved == null) return null;
      final j = jsonDecode(saved) as Map<String, dynamic>;
      if (j['lat'] != _place!.$1 || j['lng'] != _place!.$2) return null;
      final w = Weather.fromJson(j['w']);
      final age = w == null ? null : DateTime.now().difference(w.at);
      return age == null || age.isNegative || age > _usable ? null : w;
    } catch (_) {
      return null;
    }
  }

  /// Asks again only when the known weather is getting old.
  Future<void> refresh() async {
    final place = _place;
    if (place == null) return;
    final known = state;
    final now = DateTime.now();
    if (known != null && now.difference(known.at) < _fresh) return;
    final id = ++_request;
    final fetched = await ref.read(weatherServiceProvider).fetch(place.$1, place.$2);
    if (id != _request) return; // the place changed meanwhile
    if (fetched != null) {
      state = fetched;
      await ref.read(sharedPrefsProvider).setString(
            _key,
            jsonEncode({'lat': place.$1, 'lng': place.$2, 'w': fetched.toJson()}),
          );
    } else if (known != null && now.difference(known.at) > _expired) {
      state = null; // rather nothing than yesterday's weather
    }
  }
}

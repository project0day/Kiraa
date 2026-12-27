import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'sky.dart';

enum WeatherKind { clear, partly, cloudy, fog, rain, snow, storm }

/// Current weather of the chosen place.
@immutable
class Weather {
  const Weather({required this.celsius, required this.kind, required this.at});

  final double celsius;
  final WeatherKind kind;
  final DateTime at;

  SkyWeather get sky => switch (kind) {
        WeatherKind.clear => SkyWeather.clear,
        WeatherKind.partly => SkyWeather.partly,
        WeatherKind.cloudy => SkyWeather.cloudy,
        WeatherKind.fog => SkyWeather.fog,
        WeatherKind.rain || WeatherKind.storm => SkyWeather.rain,
        WeatherKind.snow => SkyWeather.snow,
      };

  Map<String, Object?> toJson() =>
      {'c': celsius, 'k': kind.name, 'at': at.millisecondsSinceEpoch};

  static Weather? fromJson(Object? j) {
    try {
      final m = j! as Map<String, dynamic>;
      return Weather(
        celsius: (m['c'] as num).toDouble(),
        kind: WeatherKind.values.byName(m['k'] as String),
        at: DateTime.fromMillisecondsSinceEpoch(m['at'] as int),
      );
    } catch (_) {
      return null;
    }
  }

  /// WMO weather interpretation codes, as Open-Meteo returns them.
  static WeatherKind kindOf(int code) => switch (code) {
        0 || 1 => WeatherKind.clear,
        2 => WeatherKind.partly,
        3 => WeatherKind.cloudy,
        45 || 48 => WeatherKind.fog,
        >= 71 && <= 77 || 85 || 86 => WeatherKind.snow,
        >= 95 => WeatherKind.storm,
        >= 51 && <= 82 => WeatherKind.rain,
        _ => WeatherKind.cloudy,
      };

  /// Null when the answer is not the expected one.
  static Weather? parse(String body, DateTime at) {
    try {
      final now = (jsonDecode(body) as Map<String, dynamic>)['current'] as Map<String, dynamic>;
      return Weather(
        celsius: (now['temperature_2m'] as num).toDouble(),
        kind: kindOf((now['weather_code'] as num).toInt()),
        at: at,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Open-Meteo: no key, no account. Only a point rounded to about ten
/// kilometres leaves the phone.
class WeatherService {
  const WeatherService();

  static double round(double degrees) => (degrees * 10).roundToDouble() / 10;

  Future<Weather?> fetch(double lat, double lng) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': round(lat).toStringAsFixed(1),
        'longitude': round(lng).toStringAsFixed(1),
        'current': 'temperature_2m,weather_code',
      }));
      final response = await request.close();
      if (response.statusCode != 200) return null;
      final body = await response.transform(utf8.decoder).join();
      return Weather.parse(body, DateTime.now());
    } catch (_) {
      return null; // offline: the pill simply shows the city
    } finally {
      client.close(force: true);
    }
  }
}

import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/app_models.dart';

/// The real phase of the moon for a moment (Meeus, "Astronomical
/// Algorithms", ch. 48; the lit part is right to about 1%).
class MoonPhase {
  const MoonPhase(this.phase);

  factory MoonPhase.at(DateTime moment) {
    final jd = moment.millisecondsSinceEpoch / 86400000 + 2440587.5;
    final t = (jd - 2451545.0) / 36525;
    double rad(double deg) => deg * math.pi / 180;
    final d = 297.8501921 + 445267.1114034 * t; // mean elongation
    final sun = rad(357.5291092 + 35999.0502909 * t); // sun's mean anomaly
    final m = rad(134.9633964 + 477198.8675055 * t); // moon's mean anomaly
    final dr = rad(d);
    final elongation = d +
        6.289 * math.sin(m) -
        2.100 * math.sin(sun) +
        1.274 * math.sin(2 * dr - m) +
        0.658 * math.sin(2 * dr) +
        0.214 * math.sin(2 * m) +
        0.110 * math.sin(dr);
    return MoonPhase((elongation / 360) % 1);
  }

  /// 0 new moon → 0.25 first quarter → 0.5 full → 0.75 last quarter → 1.
  final double phase;

  bool get waxing => phase < 0.5;

  /// Lit part of the disc, 0…1.
  double get illuminated => (1 - math.cos(2 * math.pi * phase)) / 2;
}

/// Looks of the sky the weather can give.
enum SkyWeather { clear, partly, cloudy, fog, rain, snow }

/// Colors and bodies of the sky for one minute of one day. Everything is
/// tied to the prayer times of the place: the sun rises at the real
/// sunrise and sets at Maghrib, and full night comes with Isha.
class SkyFrame {
  const SkyFrame({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.night,
    required this.golden,
    this.sun,
    this.moon,
  });

  final Color top;
  final Color middle;
  final Color bottom;

  /// 0 by day → 1 at night.
  final double night;

  /// 1 around sunrise and sunset → 0.
  final double golden;

  /// Way along the arc from sunrise to sunset (null below the horizon).
  final double? sun;

  /// Way along the arc from sunset to sunrise.
  final double? moon;

  static double _mix(double a, double b, double t) => a + (b - a) * t;

  /// Minutes since the local midnight of the schedule's day.
  static Map<PrayerId, double> minutes(List<PrayerEntry> day) {
    final first = day.first.time;
    final midnight = first.subtract(
        Duration(hours: first.hour, minutes: first.minute, seconds: first.second));
    return {
      for (final e in day) e.id: e.time.difference(midnight).inSeconds / 60,
    };
  }

  factory SkyFrame.at(double minute, Map<PrayerId, double> day,
      {SkyWeather weather = SkyWeather.clear}) {
    final fajr = day[PrayerId.fajr]!, sunrise = day[PrayerId.sunrise]!;
    final dhuhr = day[PrayerId.dhuhr]!, asr = day[PrayerId.asr]!;
    final maghrib = day[PrayerId.maghrib]!, isha = day[PrayerId.isha]!;

    // How long the colors of the sunrise stay.
    final morning = math.min(83.0, (dhuhr - sunrise) / 2);

    const nightKey = (0xFF050B1E, 0xFF0C1B3C, 0xFF22335C, 1.0);
    final keys = <(double, (int, int, int, double))>[
      (-1440, nightKey),
      (fajr - 20, nightKey),
      (_mix(fajr, sunrise, 0.46), (0xFF152A55, 0xFF80497A, 0xFFF08648, 0.45)),
      (sunrise, (0xFF3A5C9C, 0xFFF08A50, 0xFFFFC05E, 0.05)),
      (sunrise + morning * 0.42, (0xFF3C74B6, 0xFFEFB280, 0xFFFFD890, 0.0)),
      (sunrise + morning,
          (0xFF2E7EC4, 0xFF7DB8E4, 0xFFD9ECF3, 0.0)),
      (dhuhr, (0xFF1F6FBF, 0xFF69AEE6, 0xFFCBE7F5, 0.0)),
      (asr, (0xFF2F78B8, 0xFF8FBDDB, 0xFFF6E2B8, 0.0)),
      (math.max(maghrib - 43, _mix(asr, maghrib, 0.5)),
          (0xFF3A5F9A, 0xFFEB9A60, 0xFFFFC666, 0.0)),
      (maghrib, (0xFF2C3A74, 0xFFE4643F, 0xFFFFA23E, 0.1)),
      (_mix(maghrib, isha, 0.52), (0xFF141F4A, 0xFF84446A, 0xFFE27044, 0.5)),
      (isha + 16, (0xFF070F28, 0xFF14264C, 0xFF33426E, 1.0)),
      (isha + 90, nightKey),
      (4320, nightKey),
    ];
    var i = 0;
    while (i < keys.length - 2 && minute >= keys[i + 1].$1) {
      i++;
    }
    final (from, a) = keys[i];
    final (to, b) = keys[i + 1];
    final k = to <= from ? 1.0 : ((minute - from) / (to - from)).clamp(0.0, 1.0);
    final night = _mix(a.$4, b.$4, k);

    final grey = Color.lerp(const Color(0xFF8FA3B2), const Color(0xFF101A2C), night)!;
    double near(double t) => (minute - t).abs();
    final golden = math.max(0.0, 1 - math.min(near(maghrib - 23), near(sunrise + 13)) / 90);

    // A low sun shines under the clouds and colors them, so they grey the
    // sky less then; heavy rain hides most of it.
    final cover = (1 - golden * (weather == SkyWeather.rain ? 0.35 : 0.7)) * switch (weather) {
      SkyWeather.clear => 0.0,
      SkyWeather.partly => 0.06,
      SkyWeather.cloudy => 0.34,
      SkyWeather.fog => 0.5,
      SkyWeather.snow => 0.5,
      SkyWeather.rain => 0.62,
    };
    Color c(int x, int y) =>
        Color.lerp(Color.lerp(Color(x), Color(y), k)!, grey, cover)!;

    final sun = (minute - sunrise) / (maghrib - sunrise);
    // Before dawn the moon still finishes the arc of the evening before.
    final since = minute >= maghrib ? minute - maghrib : minute + 1440 - maghrib;
    final moon = since / (1440 - maghrib + sunrise);

    return SkyFrame(
      top: c(a.$1, b.$1),
      middle: c(a.$2, b.$2),
      bottom: c(a.$3, b.$3),
      night: night,
      golden: golden,
      sun: sun >= 0 && sun <= 1 ? sun : null,
      moon: moon >= 0 && moon <= 1 ? moon : null,
    );
  }
}

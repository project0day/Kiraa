import 'dart:math' show atan2, cos, pi, sin, sqrt;

import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/material.dart';

import '../constants/assets.dart';

/// Prayer calculation method. Values map 1:1 onto the `adhan` package
/// (adhan 2.0 has no Jafari method — it is not faked, it is absent).
enum CalcMethod {
  mwl,
  isna,
  egypt,
  makkah,
  karachi,
  tehran,
  dubai,
  kuwait,
  qatar,
  singapore,
  turkey,
  france,
  russia,
  morocco,
}

extension CalcMethodX on CalcMethod {
  String get labelKey => switch (this) {
        CalcMethod.mwl => 'methodMWL',
        CalcMethod.isna => 'methodISNA',
        CalcMethod.egypt => 'methodEgypt',
        CalcMethod.makkah => 'methodMakkah',
        CalcMethod.karachi => 'methodKarachi',
        CalcMethod.tehran => 'methodTehran',
        CalcMethod.dubai => 'methodDubai',
        CalcMethod.kuwait => 'methodKuwait',
        CalcMethod.qatar => 'methodQatar',
        CalcMethod.singapore => 'methodSingapore',
        CalcMethod.turkey => 'methodTurkey',
        CalcMethod.france => 'methodFrance',
        CalcMethod.russia => 'methodRussia',
        CalcMethod.morocco => 'methodMorocco',
      };

  /// Method used by the religious authority of the region a timezone
  /// belongs to; Muslim World League everywhere else.
  static CalcMethod forTimezone(String tz) => switch (tz) {
        'Europe/Paris' => CalcMethod.france,
        'Europe/Istanbul' || 'Asia/Istanbul' || 'Turkey' => CalcMethod.turkey,
        'Europe/Moscow' ||
        'Europe/Kaliningrad' ||
        'Europe/Samara' ||
        'Europe/Volgograd' ||
        'Europe/Saratov' ||
        'Europe/Astrakhan' ||
        'Europe/Ulyanovsk' ||
        'Europe/Kirov' ||
        'Asia/Yekaterinburg' ||
        'Asia/Omsk' ||
        'Asia/Novosibirsk' ||
        'Asia/Barnaul' ||
        'Asia/Tomsk' ||
        'Asia/Novokuznetsk' ||
        'Asia/Krasnoyarsk' ||
        'Asia/Irkutsk' ||
        'Asia/Chita' ||
        'Asia/Yakutsk' ||
        'Asia/Vladivostok' ||
        'Asia/Sakhalin' ||
        'Asia/Magadan' ||
        'Asia/Kamchatka' =>
          CalcMethod.russia,
        'Africa/Casablanca' || 'Africa/El_Aaiun' => CalcMethod.morocco,
        'Africa/Cairo' => CalcMethod.egypt,
        'Asia/Riyadh' => CalcMethod.makkah,
        'Asia/Dubai' => CalcMethod.dubai,
        'Asia/Kuwait' => CalcMethod.kuwait,
        'Asia/Qatar' => CalcMethod.qatar,
        'Asia/Tehran' => CalcMethod.tehran,
        'Asia/Karachi' ||
        'Asia/Kolkata' ||
        'Asia/Calcutta' ||
        'Asia/Dhaka' ||
        'Asia/Kabul' =>
          CalcMethod.karachi,
        'Asia/Singapore' || 'Asia/Kuala_Lumpur' || 'Asia/Jakarta' => CalcMethod.singapore,
        'America/New_York' ||
        'America/Detroit' ||
        'America/Chicago' ||
        'America/Denver' ||
        'America/Phoenix' ||
        'America/Los_Angeles' ||
        'America/Toronto' ||
        'America/Montreal' ||
        'America/Winnipeg' ||
        'America/Edmonton' ||
        'America/Vancouver' =>
          CalcMethod.isna,
        _ => CalcMethod.mwl,
      };

  /// Twilight-angle methods the package does not ship.
  static adhan.CalculationParameters _angles(double fajr, double isha) =>
      adhan.CalculationParameters(
        fajrAngle: fajr,
        ishaAngle: isha,
        method: adhan.CalculationMethod.other,
      ).withMethodAdjustments(adhan.PrayerAdjustments(dhuhr: 1));

  adhan.CalculationParameters params({required bool hanafiAsr, required double latitude}) {
    final adhan.CalculationParameters p = switch (this) {
        CalcMethod.mwl => adhan.CalculationMethod.muslim_world_league.getParameters(),
        CalcMethod.isna => adhan.CalculationMethod.north_america.getParameters(),
        CalcMethod.egypt => adhan.CalculationMethod.egyptian.getParameters(),
        CalcMethod.makkah => adhan.CalculationMethod.umm_al_qura.getParameters(),
        CalcMethod.karachi => adhan.CalculationMethod.karachi.getParameters(),
        CalcMethod.tehran => adhan.CalculationMethod.tehran.getParameters(),
        CalcMethod.dubai => adhan.CalculationMethod.dubai.getParameters(),
        CalcMethod.kuwait => adhan.CalculationMethod.kuwait.getParameters(),
        CalcMethod.qatar => adhan.CalculationMethod.qatar.getParameters(),
        CalcMethod.singapore => adhan.CalculationMethod.singapore.getParameters(),
        CalcMethod.turkey => adhan.CalculationMethod.turkey.getParameters(),
        CalcMethod.france => _angles(12, 12), // Musulmans de France (ex-UOIF)
        CalcMethod.russia => _angles(16, 15), // Spiritual Administration of Muslims
        CalcMethod.morocco => _angles(19, 17), // Ministry of Habous
      };
    p.madhab = hanafiAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    // High-latitude safety: where the twilight angle is reached very late
    // or never (Paris, Moscow in summer), Fajr/Isha are bounded to
    // angle/60 of the night. A bound acts on EVERY day it is enabled, so
    // the tighter "1/7 of the night" used before cut perfectly valid times
    // too (Moscow in March, Cairo in June). Interval-based methods have no
    // Isha angle and keep the 1/7 rule.
    p.highLatitudeRule = latitude.abs() <= 48
        ? adhan.HighLatitudeRule.middle_of_the_night
        : p.ishaAngle == null
            ? adhan.HighLatitudeRule.seventh_of_the_night
            : adhan.HighLatitudeRule.twilight_angle;
    return p;
  }
}

/// The six displayed time slots. `sunrise` is informational (not a prayer).
enum PrayerId { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// How the customizable app background is rendered (Appearance settings).
/// `photo` keeps the standard/custom photo pipeline; `solid` and `gradient`
/// paint a user-chosen color (pair) instead — always with a theme-aware
/// scrim on top so overlay text stays readable on ANY chosen color.
enum BgStyle { sky, gradient, solid, photo }

/// How prayer push notifications announce themselves.
///  * [soundAndVibrate] — classic alarm: chime sound + vibration.
///  * [vibrateOnly]     — silent push, vibration only.
///  * [silent]          — quiet push, no sound and no vibration.
enum NotifStyle { soundAndVibrate, vibrateOnly, silent }

extension PrayerIdX on PrayerId {
  String get labelKey => switch (this) {
        PrayerId.fajr => 'prayerFajr',
        PrayerId.sunrise => 'prayerSunrise',
        PrayerId.dhuhr => 'prayerDhuhr',
        PrayerId.asr => 'prayerAsr',
        PrayerId.maghrib => 'prayerMaghrib',
        PrayerId.isha => 'prayerIsha',
      };

  /// Whether a reminder notification can be scheduled for this slot.
  bool get isPrayer => this != PrayerId.sunrise;

  /// Order used for "next prayer" resolution.
  int get order => switch (this) {
        PrayerId.fajr => 0,
        PrayerId.sunrise => 1,
        PrayerId.dhuhr => 2,
        PrayerId.asr => 3,
        PrayerId.maghrib => 4,
        PrayerId.isha => 5,
      };
}

/// A user location: either GPS-detected or a manually chosen city.
@immutable
class LocationData {
  const LocationData({
    required this.label,
    this.labelEn,
    this.labelRu,
    this.labelEs,
    required this.lat,
    required this.lng,
    required this.tzName,
    this.isAuto = false,
  });

  /// Localized label (fr by default).
  final String label;
  final String? labelEn;
  final String? labelRu;
  final String? labelEs;

  /// Latitude / longitude in degrees.
  final double lat;
  final double lng;

  /// IANA timezone (e.g. `Europe/Paris`).
  final String tzName;

  /// Whether the location came from GPS (vs. manual city).
  final bool isAuto;

  String labelFor(Locale locale) {
    final supported = {'en', 'ru', 'es'};
    if (!supported.contains(locale.languageCode)) return label; // fr & others
    return switch (locale.languageCode) {
      'en' => labelEn ?? label,
      'ru' => labelRu ?? label,
      'es' => labelEs ?? label,
      _ => label,
    };
  }

  LocationData copyWith({
    String? label,
    String? labelEn,
    String? labelRu,
    String? labelEs,
    double? lat,
    double? lng,
    String? tzName,
    bool? isAuto,
  }) =>
      LocationData(
        label: label ?? this.label,
        labelEn: labelEn ?? this.labelEn,
        labelRu: labelRu ?? this.labelRu,
        labelEs: labelEs ?? this.labelEs,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        tzName: tzName ?? this.tzName,
        isAuto: isAuto ?? this.isAuto,
      );

  Map<String, Object?> toJson() => {
        'label': label,
        'labelEn': labelEn,
        'labelRu': labelRu,
        'labelEs': labelEs,
        'lat': lat,
        'lng': lng,
        'tz': tzName,
        'auto': isAuto,
      };

  static LocationData? fromJson(Map<String, dynamic>? j) {
    if (j == null) return null;
    return LocationData(
      label: j['label'] as String? ?? '',
      labelEn: j['labelEn'] as String?,
      labelRu: j['labelRu'] as String?,
      labelEs: j['labelEs'] as String?,
      lat: (j['lat'] as num?)?.toDouble() ?? 0,
      lng: (j['lng'] as num?)?.toDouble() ?? 0,
      tzName: j['tz'] as String? ?? 'UTC',
      isAuto: j['auto'] as bool? ?? false,
    );
  }

  adhan.Coordinates get adhanCoords => adhan.Coordinates(lat, lng);
}

/// One prayer time slot resolved to an absolute moment (in the location tz).
@immutable
class PrayerEntry {
  const PrayerEntry({required this.id, required this.time});
  final PrayerId id;

  /// Absolute moment in the location's timezone.
  final DateTime time;
}

/// Result of "what's next" resolution.
@immutable
class NextPrayerInfo {
  const NextPrayerInfo({
    required this.entry,
    required this.remaining,
    required this.isTomorrow,
  });
  final PrayerEntry entry;
  final Duration remaining;
  final bool isTomorrow;
}

/// Static helper for the Qibla bearing (great-circle initial bearing).
class QiblaMath {
  QiblaMath._();

  /// Initial bearing from [lat]/[lng] to the Kaaba, in degrees [0, 360).
  static double bearing(double lat, double lng) {
    const kaabaLat = AppAssets.kaabaLat;
    const kaabaLng = AppAssets.kaabaLng;
    final phi1 = lat * pi / 180;
    final phi2 = kaabaLat * pi / 180;
    final deltaLambda = (kaabaLng - lng) * pi / 180;
    final y = sin(deltaLambda) * cos(phi2);
    final x = cos(phi1) * sin(phi2) - sin(phi1) * cos(phi2) * cos(deltaLambda);
    final deg = atan2(y, x) * 180 / pi;
    return (deg + 360) % 360;
  }

  /// Great-circle distance in km.
  static double distanceKm(double lat, double lng) {
    const kaabaLat = AppAssets.kaabaLat;
    const kaabaLng = AppAssets.kaabaLng;
    const r = 6371.0;
    final dLat = (kaabaLat - lat) * pi / 180;
    final dLng = (kaabaLng - lng) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat * pi / 180) * cos(kaabaLat * pi / 180) * sin(dLng / 2) * sin(dLng / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }
}

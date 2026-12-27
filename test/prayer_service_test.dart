import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kira/core/constants/cities.dart';
import 'package:kira/core/models/app_models.dart';
import 'package:kira/core/services/prayer_service.dart';

/// Independent check: NOAA solar position (no shared code with `adhan`).
/// Returns the UTC minute of day when the sun is at [altitude] degrees.
double? noaaUtcMinutes(DateTime day, double lat, double lng, double altitude,
    {required bool morning}) {
  double rad(double d) => d * pi / 180;
  var minutes = 720 - 4 * lng;
  for (var i = 0; i < 4; i++) {
    final jd = day.millisecondsSinceEpoch / 86400000 + 2440587.5 + minutes / 1440;
    final t = (jd - 2451545) / 36525;
    final l0 = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
    final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
    final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
    final c = sin(rad(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
        sin(rad(2 * m)) * (0.019993 - 0.000101 * t) +
        sin(rad(3 * m)) * 0.000289;
    final omega = 125.04 - 1934.136 * t;
    final lambda = l0 + c - 0.00569 - 0.00478 * sin(rad(omega));
    final eps = 23 + (26 + (21.448 - t * 46.815) / 60) / 60 + 0.00256 * cos(rad(omega));
    final decl = asin(sin(rad(eps)) * sin(rad(lambda)));
    final y = pow(tan(rad(eps / 2)), 2).toDouble();
    final eqTime = 4 *
        180 /
        pi *
        (y * sin(2 * rad(l0)) -
            2 * e * sin(rad(m)) +
            4 * e * y * sin(rad(m)) * cos(2 * rad(l0)) -
            0.5 * y * y * sin(4 * rad(l0)) -
            1.25 * e * e * sin(2 * rad(m)));
    final cosH =
        (sin(rad(altitude)) - sin(rad(lat)) * sin(decl)) / (cos(rad(lat)) * cos(decl));
    if (cosH.abs() > 1) return null;
    final h = acos(cosH) * 180 / pi;
    minutes = 720 - 4 * (lng + (morning ? h : -h)) - eqTime;
  }
  return minutes;
}

LocationData city(String label) => kCities.firstWhere((c) => c.label == label);

void main() {
  final service = PrayerService();

  List<PrayerEntry> times(LocationData loc, CalcMethod m, DateTime d,
          {Map<PrayerId, int> offsets = const {}}) =>
      service.timesForDate(
          loc: loc, method: m, hanafiAsr: false, dateInLocTz: d, offsets: offsets);

  const cairo = LocationData(label: 'C', lat: 30.0444, lng: 31.2357, tzName: 'Africa/Cairo');
  const mecca = LocationData(label: 'M', lat: 21.4225, lng: 39.8262, tzName: 'Asia/Riyadh');
  const paris = LocationData(label: 'P', lat: 48.8566, lng: 2.3522, tzName: 'Europe/Paris');
  const moscow = LocationData(label: 'R', lat: 55.7558, lng: 37.6173, tzName: 'Europe/Moscow');

  test('Fajr, sunrise, Maghrib and Isha match an independent solar model', () {
    void check(LocationData loc, CalcMethod m, DateTime day, double fajr, double? isha) {
      final t = times(loc, m, day);
      void near(PrayerId id, double altitude, bool morning) {
        final expected = noaaUtcMinutes(day, loc.lat, loc.lng, altitude, morning: morning)!;
        final got = t[id.index].time.toUtc().difference(day).inSeconds / 60;
        expect(got, closeTo(expected, 1.6), reason: '${loc.label} $day $id');
      }

      near(PrayerId.fajr, -fajr, true);
      near(PrayerId.sunrise, -0.833, true);
      near(PrayerId.maghrib, -0.833, false);
      if (isha != null) near(PrayerId.isha, -isha, false);
    }

    for (final month in [1, 3, 6, 9, 12]) {
      final day = DateTime.utc(2026, month, 21);
      check(cairo, CalcMethod.egypt, day, 19.5, 17.5);
      check(mecca, CalcMethod.makkah, day, 18.5, null);
    }
    for (final month in [1, 3, 12]) {
      final day = DateTime.utc(2026, month, 21);
      check(paris, CalcMethod.france, day, 12, 12);
      check(moscow, CalcMethod.russia, day, 16, 15);
    }
  });

  test('times are ordered and on the right date: all cities, all year', () {
    for (final loc in kCities) {
      for (var i = 0; i < 366; i += 10) {
        final day = DateTime.utc(2026, 1, 1 + i);
        final t = times(loc, CalcMethodX.forTimezone(loc.tzName), day);
        final why = '${loc.label} $day';
        for (var k = 1; k < t.length; k++) {
          expect(t[k].time.isAfter(t[k - 1].time), isTrue, reason: '$why $k');
        }
        final noon = t[PrayerId.dhuhr.index].time;
        expect((noon.month, noon.day), (day.month, day.day), reason: why);
        expect(noon.hour, inInclusiveRange(10, 15), reason: why);
      }
    }
  });

  test('polar day and night do not break the calculation', () {
    const tromso =
        LocationData(label: 'T', lat: 69.65, lng: 18.96, tzName: 'Europe/Oslo');
    for (final month in [6, 12]) {
      expect(times(tromso, CalcMethod.mwl, DateTime.utc(2026, month, 21)), hasLength(6));
    }
  });

  test('zones far from their meridian keep the local date', () {
    const apia = LocationData(label: 'A', lat: -13.83, lng: -171.77, tzName: 'Pacific/Apia');
    final noon = times(apia, CalcMethod.mwl, DateTime.utc(2026, 5, 10))[2].time;
    expect((noon.month, noon.day), (5, 10));
  });

  test('timezone aliases reported by Android are accepted', () {
    for (final zone in ['Asia/Calcutta', 'Europe/Kiev', 'Not/AZone']) {
      final loc = LocationData(label: zone, lat: 28.6, lng: 77.2, tzName: zone);
      expect(times(loc, CalcMethod.mwl, DateTime.utc(2026, 5, 10)), hasLength(6));
    }
  });

  test('days are consecutive across a DST change', () {
    final days = service.timesForDays(
      loc: paris,
      method: CalcMethod.france,
      hanafiAsr: false,
      firstDay: DateTime.utc(2026, 10, 24),
      count: 3,
    );
    expect([for (final d in days) d[2].time.day], [24, 25, 26]);
    expect([for (final d in days) d[2].time.timeZoneOffset.inHours], [2, 1, 1]);
  });

  test('manual offsets shift only the chosen prayer', () {
    final day = DateTime.utc(2026, 5, 10);
    final base = times(paris, CalcMethod.france, day);
    final moved = times(paris, CalcMethod.france, day, offsets: {PrayerId.asr: -7});
    for (final id in PrayerId.values) {
      expect(moved[id.index].time.difference(base[id.index].time).inMinutes,
          id == PrayerId.asr ? -7 : 0);
    }
  });

  test('sunrise is never the next prayer; after Isha comes Fajr', () {
    final days = service.timesForDays(
        loc: paris,
        method: CalcMethod.france,
        hanafiAsr: false,
        firstDay: DateTime.utc(2026, 5, 10),
        count: 2);
    NextPrayerInfo next(DateTime now) =>
        service.nextPrayer(today: days[0], tomorrow: days[1], now: now)!;
    expect(next(days[0][0].time).entry.id, PrayerId.dhuhr);
    final night = next(days[0][5].time);
    expect((night.entry.id, night.isTomorrow), (PrayerId.fajr, true));
  });

  test('catalog zones resolve to regional methods', () {
    expect(CalcMethodX.forTimezone(city('Paris').tzName), CalcMethod.france);
    expect(CalcMethodX.forTimezone('Europe/Moscow'), CalcMethod.russia);
    expect(CalcMethodX.forTimezone('Europe/Berlin'), CalcMethod.mwl);
  });
}

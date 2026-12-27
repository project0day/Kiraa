import 'package:adhan/adhan.dart' as adhan;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_models.dart';
import 'hijri_date.dart';

/// Real prayer-time engine built on the `adhan` astronomical algorithm.
///
/// Correctness notes (covered by test/prayer_service_test.dart):
///  * Times are computed for the location's **local calendar date**.
///  * Each result is a tz-aware instant in the location's IANA timezone —
///    DST transitions are resolved by the tz database, not by the device.
///  * Display always shows the city-local wall clock.
///  * Countdowns compare absolute instants against the device clock.
///  * Polar day/night never crashes: the nearest latitude where the sun
///    still rises and sets is used instead.
class PrayerService {
  PrayerService() {
    ensureTimeZones();
  }

  static bool _tzReady = false;

  /// Loads the FULL tz database: the default one omits alias names that
  /// Android still reports (Asia/Calcutta, Europe/Kiev…), which made the
  /// whole calculation fail for those users.
  ///
  /// Must run only once: re-initializing resets `tz.local` to UTC.
  static void ensureTimeZones() {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    _tzReady = true;
  }

  static tz.Location zoneOf(LocationData loc) {
    ensureTimeZones();
    try {
      return tz.getLocation(loc.tzName);
    } catch (_) {
      return tz.local; // unknown zone id → device zone
    }
  }

  /// All six slots for the calendar date of [dateInLocTz] (year/month/day
  /// in the location's timezone), returned as tz-aware instants.
  List<PrayerEntry> timesForDate({
    required LocationData loc,
    required CalcMethod method,
    required bool hanafiAsr,
    required DateTime dateInLocTz,
    Map<PrayerId, int> offsets = const {},
  }) {
    final zone = zoneOf(loc);
    final wanted = DateTime.utc(dateInLocTz.year, dateInLocTz.month, dateInLocTz.day);

    var entries = _compute(loc, method, hanafiAsr, wanted, zone, offsets);

    // Zones far from their solar meridian (Samoa, Kiribati…) get the
    // neighbouring day from the UTC-based algorithm: shift it back.
    final noon = entries[PrayerId.dhuhr.index].time;
    final shift = wanted.difference(DateTime.utc(noon.year, noon.month, noon.day)).inDays;
    if (shift != 0) {
      entries = _compute(
          loc, method, hanafiAsr, wanted.add(Duration(days: shift)), zone, offsets);
    }
    return entries;
  }

  /// Consecutive days starting at the location's current date. Steps by
  /// calendar date (never by 24 h), so DST-change days are not skipped.
  List<List<PrayerEntry>> timesForDays({
    required LocationData loc,
    required CalcMethod method,
    required bool hanafiAsr,
    required DateTime firstDay,
    required int count,
    Map<PrayerId, int> offsets = const {},
  }) =>
      [
        for (var i = 0; i < count; i++)
          timesForDate(
            loc: loc,
            method: method,
            hanafiAsr: hanafiAsr,
            offsets: offsets,
            dateInLocTz: DateTime.utc(firstDay.year, firstDay.month, firstDay.day + i),
          ),
      ];

  List<PrayerEntry> _compute(LocationData loc, CalcMethod method, bool hanafiAsr,
      DateTime day, tz.Location zone, Map<PrayerId, int> offsets) {
    final date = adhan.DateComponents(day.year, day.month, day.day);
    final params = method.params(hanafiAsr: hanafiAsr, latitude: loc.lat);

    late adhan.PrayerTimes pt;
    var lat = loc.lat;
    while (true) {
      try {
        pt = adhan.PrayerTimes.utc(adhan.Coordinates(lat, loc.lng), date, params);
        break;
      } catch (_) {
        // No sunrise/sunset here on this date → move toward the equator.
        if (lat.abs() <= 45) rethrow;
        lat -= 0.5 * lat.sign;
      }
    }

    // Umm al-Qura extends the Isha interval from 90 to 120 min in Ramadan.
    final ramadanIsha =
        method == CalcMethod.makkah && HijriDate.fromGregorian(day).month == 9 ? 30 : 0;

    PrayerEntry entry(PrayerId id, DateTime utc) => PrayerEntry(
          id: id,
          time: tz.TZDateTime.from(
              utc.toUtc().add(Duration(minutes: offsets[id] ?? 0)), zone),
        );

    return [
      entry(PrayerId.fajr, pt.fajr),
      entry(PrayerId.sunrise, pt.sunrise),
      entry(PrayerId.dhuhr, pt.dhuhr),
      entry(PrayerId.asr, pt.asr),
      entry(PrayerId.maghrib, pt.maghrib),
      entry(PrayerId.isha, pt.isha.add(Duration(minutes: ramadanIsha))),
    ];
  }

  /// Current calendar moment in the location's timezone.
  DateTime nowIn(LocationData loc) => tz.TZDateTime.now(zoneOf(loc));

  /// Resolves the next upcoming PRAYER from [now] (sunrise is only the end
  /// of Fajr, so it is never announced as the "next prayer").
  /// After Isha → tomorrow's Fajr ([NextPrayerInfo.isTomorrow] = true).
  NextPrayerInfo? nextPrayer({
    required List<PrayerEntry> today,
    required List<PrayerEntry> tomorrow,
    required DateTime now,
  }) {
    for (final (day, isTomorrow) in [(today, false), (tomorrow, true)]) {
      for (final e in day) {
        if (e.id.isPrayer && e.time.isAfter(now)) {
          return NextPrayerInfo(
              entry: e, remaining: e.time.difference(now), isTomorrow: isTomorrow);
        }
      }
    }
    return null;
  }
}

/// The days of the Hijri year that the calendar points out.
enum HijriEvent {
  newYear(1, 1),
  ashura(1, 10),
  ramadan(9, 1),
  eidFitr(10, 1),
  arafah(12, 9),
  eidAdha(12, 10);

  const HijriEvent(this.month, this.day);
  final int month;
  final int day;
}

/// Pure-Dart tabular Islamic (Hijri) calendar conversion.
///
/// Roles in KIRAA:
///  * pre-formats the FALLBACK Hijri string pushed to the home-screen
///    date widgets (the native side normally uses java.time's Umm
///    al-Qura `HijrahDate`; this is the safety net when the desugared
///    chronology is unavailable);
///  * supplies the localized Gregorian + Hijri month-name arrays the
///    widgets render with (names come from the app's locale, not ICU).
///
/// Arithmetic: classical tabular Islamic calendar (30-year cycle,
/// 11 leap days per cycle) built on exact integer epoch-days. The
/// epoch is calibrated so the tabular date matches the Umm al-Qura
/// civil calendar within ±1 day over the modern era (verified against
/// java.time.chrono.HijrahDate: 2025-06-26 → 1 Muharram 1447 exact,
/// 2025-10-19 → 27 Rabi II 1447 exact, 2026-12-31 → 22 Rajab 1448
/// exact; 2024-03-11 → 1 Ramadan 1445 ±1 day).
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  /// Year AH (1..).
  final int year;

  /// Month (1 = Muharram .. 12 = Dhu al-Hijja).
  final int month;

  /// Day of month (1..29/30).
  final int day;

  /// Epoch-day of 1 Muharram 1 AH in the calibrated tabular system
  /// (epoch-days = days since 1970-01-01, proleptic Gregorian).
  static const int epochEpochDay = -492149;

  /// Days added by the user when the month of the mosque began earlier (+)
  /// or later (-) than in the calendar.
  static int adjust = 0;

  /// The Umm al-Qura calendar, 1444 to 1500: bit 0 is Muharram, a set bit is
  /// a month of 30 days. Other years use the tabular calendar.
  static const int _firstYear = 1444;
  static const int _firstDay = 19203;
  static const List<int> _long = [
    2714, 2350, 622, 1373, 2778, 1748, 1701, 2855, 2637, 1197, 1389, 2906, 1876, 3913, 3730, //
    3366, 2646, 854, 1717, 2986, 2962, 2853, 1675, 2715, 1370, 2778, 1460, 3497, 2898, 2714, //
    1334, 630, 1397, 2802, 1748, 1705, 1365, 685, 1213, 2490, 1396, 2921, 2898, 2709, 1325, //
    2653, 1242, 2777, 1714, 3733, 3626, 3222, 2350, 2733, 1386, 3429, 3402,
  ];

  /// Epoch days on which the months of the table begin, and one after the last.
  static final List<int> _starts = () {
    final starts = [_firstDay];
    for (final bits in _long) {
      for (var m = 0; m < 12; m++) {
        starts.add(starts.last + 29 + (bits >> m & 1));
      }
    }
    return starts;
  }();

  /// First day and length of a month, with the correction of the user.
  static (DateTime, int) monthOf(int year, int month) {
    final i = (year - _firstYear) * 12 + month - 1;
    final int start, length;
    if (i >= 0 && i < _starts.length - 1) {
      start = _starts[i];
      length = _starts[i + 1] - start;
    } else {
      start = epochEpochDay + _startOfYear(year) + _startOfMonth(month);
      length = month.isOdd ? 30 : 29;
    }
    return (
      DateTime.fromMillisecondsSinceEpoch((start - adjust) * 86400000, isUtc: true),
      length,
    );
  }

  /// The running Ramadan or the next one: Hijri year, first day, length.
  static (int, DateTime, int) ramadan(DateTime today) {
    var year = fromGregorian(today).year;
    while (true) {
      final (start, length) = monthOf(year, 9);
      if (_epochDay(today) < _epochDay(start) + length) return (year, start, length);
      year++;
    }
  }

  /// The [HijriEvent]s from [from] to [to], both included, in order.
  static List<(DateTime, HijriEvent)> events(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    final found = <(DateTime, HijriEvent)>[];
    for (var year = fromGregorian(a).year; year <= fromGregorian(b).year; year++) {
      for (final e in HijriEvent.values) {
        final day = monthOf(year, e.month).$1.add(Duration(days: e.day - 1));
        if (!day.isBefore(a) && !day.isAfter(b)) found.add((day, e));
      }
    }
    return found;
  }

  /// Epoch-day of a local calendar date (exact integer date math).
  static int _epochDay(DateTime g) =>
      DateTime.utc(g.year, g.month, g.day).millisecondsSinceEpoch ~/
      86400000;

  /// Days from the epoch to the 1st of Muharram of [year] (tabular).
  static int _startOfYear(int year) =>
      354 * (year - 1) + (3 + 11 * year) ~/ 30;

  /// Days from the 1st of Muharram to the 1st of [month] (tabular:
  /// odd months 30 days, even 29).
  static int _startOfMonth(int month) => 29 * (month - 1) + month ~/ 2;

  /// Epoch-day of a local calendar date (exact integer date math).
  /// Public for tests and any date arithmetic callers may need.
  static int epochDayOf(DateTime g) => _epochDay(g);

  /// Days from the epoch to this date (inverse of [fromGregorian]).
  int toDaysSinceEpoch() =>
      _epochDay(monthOf(year, month).$1) + adjust - epochEpochDay + day - 1;

  /// Converts a local calendar date to the Hijri date.
  static HijriDate fromGregorian(DateTime g) {
    final today = _epochDay(g) + adjust;
    if (today >= _starts.first && today < _starts.last) {
      var i = (today - _starts.first) ~/ 30;
      while (_starts[i + 1] <= today) {
        i++;
      }
      return HijriDate(_firstYear + i ~/ 12, i % 12 + 1, today - _starts[i] + 1);
    }
    final l = today - epochEpochDay;

    // Exact year: largest year whose 1 Muharram is <= today.
    // (Linear estimate lands ±1 and the loops settle it immediately.)
    var year = (l * 30) ~/ 10631 + 1;
    while (_startOfYear(year) > l) {
      year--;
    }
    while (_startOfYear(year + 1) <= l) {
      year++;
    }

    final priorDays = l - _startOfYear(year);
    final month = (11 * priorDays + 5) ~/ 325 + 1;
    final day = l - _startOfYear(year) - _startOfMonth(month) + 1;
    return HijriDate(year, month, day);
  }

  /// "21 Chawwal 1447" — ready-to-render label in the app locale.
  String label(String locale) => '$day ${monthNames(locale)[month - 1]} $year';

  /// Hijri month names, transliterated per app language ('fr' default).
  static List<String> monthNames(String locale) => switch (locale) {
        'en' => const [
            'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
            'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Shaban',
            'Ramadan', 'Shawwal', 'Dhu al-Qidah', 'Dhu al-Hijja',
          ],
        'ru' => const [
            'Мухаррам', 'Сафар', 'Раби аль-авваль', 'Раби ас-сани',
            'Джумада аль-уля', 'Джумада ас-сания', 'Раджаб', 'Шаабан',
            'Рамадан', 'Шавваль', 'Зуль-када', 'Зуль-хиджа',
          ],
        'it' => const [
            'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
            'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Shaban',
            'Ramadan', 'Shawwal', 'Dhu al-Qidah', 'Dhu al-Hijja',
          ],
        'ar' => const [
            'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر',
            'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
            'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
          ],
        'es' => const [
            'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
            'Yumada al-Awwal', 'Yumada al-Thani', 'Rayab', 'Shabán',
            'Ramadán', 'Shawwal', 'Dhu al-Qidah', 'Dhu al-Hiyah',
          ],
        _ => const [
            'Mouharram', 'Safar', 'Rabi al-Awwal', 'Rabi ath-Thani',
            'Joumada al-Oula', 'Joumada ath-Thania', 'Rajab', 'Chaabane',
            'Ramadan', 'Chawwal', 'Dhou al-Qida', 'Dhou al-Hijja',
          ],
      };

  /// Gregorian month names for widgets ('d MMMM' rendering, RU genitive).
  static List<String> gregMonthNames(String locale) => switch (locale) {
        'en' => const [
            'January', 'February', 'March', 'April', 'May', 'June',
            'July', 'August', 'September', 'October', 'November', 'December',
          ],
        'ru' => const [
            'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
            'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
          ],
        'it' => const [
            'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
            'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre',
          ],
        'ar' => const [
            'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
            'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
          ],
        'es' => const [
            'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
            'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
          ],
        _ => const [
            'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
            'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
          ],
      };
}

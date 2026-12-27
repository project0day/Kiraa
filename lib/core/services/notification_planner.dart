import '../models/app_models.dart';

/// Which reminder an event represents.
enum NotifKind { atTime, pre15, pre30, kahf, suhoor, azkarMorning, azkarEvening }

/// One scheduled reminder, fully resolved (deterministic id, instant and
/// already-localized content).
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.fireAt,
    required this.prayer,
    required this.kind,
    required this.title,
    required this.body,
    this.sound = 'prayer_chime',
    this.route,
  });

  /// Deterministic: managed range [1000, 1400).
  final int id;
  final DateTime fireAt;
  final PrayerId prayer;
  final NotifKind kind;

  /// Localized at planning time (notifications fire without the app running).
  final String title;
  final String body;

  /// Name of the file in res/raw.
  final String sound;

  /// Screen that a tap opens; null is the home screen.
  final String? route;
}

/// Pure, fully unit-testable planning of reminder events.
///
/// Rules:
///  * only prayer slots enabled by the user get reminders;
///  * several days are planned ahead ([horizonDays]) so reminders keep
///    coming even when the app is not opened for a while;
///  * events strictly in the past (or now) are skipped;
///  * total events are capped ([maxEvents]) to respect OS pending limits;
///  * an id depends only on date + prayer + kind, so tomorrow's plan
///    reuses today's ids and unchanged reminders are left untouched.
class NotificationPlanner {
  static const int horizonDays = 14;
  static const int idBase = 1000;
  static const int idRangeSize = 400;
  static const int _idsPerDay = 28;

  static bool isManaged(int id) => id >= idBase && id < idBase + idRangeSize;

  /// Plans reminder events and resolves localized content via [content].
  static List<PlannedNotification> plan({
    required DateTime now,
    required List<List<PrayerEntry>> days,
    required Set<PrayerId> enabledPrayers,
    required bool pre15,
    required bool pre30,
    required PlannedContent Function(PrayerEntry entry, NotifKind kind) content,
    Map<NotifKind, DateTime?> Function(List<PrayerEntry> day)? others,
    PlannedContent Function(List<PrayerEntry> day, NotifKind kind)? othersContent,
    int maxEvents = 150,
  }) {
    final slots = <(NotifKind, Duration)>[
      (NotifKind.atTime, Duration.zero),
      if (pre15) (NotifKind.pre15, const Duration(minutes: 15)),
      if (pre30) (NotifKind.pre30, const Duration(minutes: 30)),
    ];
    final events = <PlannedNotification>[];

    for (final day in days.take(horizonDays)) {
      if (day.isEmpty) continue;
      final d = day[PrayerId.dhuhr.index].time; // always on the calendar date
      final epochDay =
          DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
      final dayBase = idBase + (epochDay % horizonDays) * _idsPerDay;

      for (final entry in day) {
        if (!enabledPrayers.contains(entry.id)) continue;
        for (final (kind, offset) in slots) {
          final fireAt = entry.time.subtract(offset);
          if (!fireAt.isAfter(now)) continue;
          final c = content(entry, kind);
          events.add(PlannedNotification(
            id: dayBase + entry.id.order * 3 + kind.index,
            fireAt: fireAt,
            prayer: entry.id,
            kind: kind,
            title: c.title,
            body: c.body,
            sound: c.sound,
          ));
        }
      }

      for (final MapEntry(key: kind, value: at) in (others?.call(day) ?? const {}).entries) {
        if (at == null || !at.isAfter(now)) continue;
        final c = othersContent!(day, kind);
        events.add(PlannedNotification(
          id: dayBase + 15 + kind.index, // prayers use 0 to 17
          fireAt: at,
          prayer: PrayerId.dhuhr,
          kind: kind,
          title: c.title,
          body: c.body,
          route: c.route,
        ));
      }
    }

    // Closest first — when the cap forces a cut, farthest events drop.
    events.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return events.length <= maxEvents ? events : events.sublist(0, maxEvents);
  }
}

/// Localized content for a planned reminder.
class PlannedContent {
  const PlannedContent(this.title, this.body, {this.sound = 'prayer_chime', this.route});
  final String title;
  final String body;
  final String sound;
  final String? route;
}

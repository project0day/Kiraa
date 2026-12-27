import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import '../services/hijri_date.dart';
import '../services/notification_planner.dart';
import '../services/notification_service.dart';
import 'extras_provider.dart';
import 'prayer_providers.dart';
import 'settings_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Bridges prayer data + user settings into the notification system.
///
/// Re-plans the full schedule whenever any input changes: location,
/// method/madhab, per-prayer toggles, pre-reminders, master switch,
/// midnight rollover, locale change and app resume ([reschedule]).
final notificationSchedulerProvider =
    NotifierProvider<NotificationScheduler, bool>(NotificationScheduler.new);

class NotificationScheduler extends Notifier<bool> {
  Future<void>? _running;
  bool _again = false;

  @override
  bool build() {
    ref.listen(prayerProvider, (prev, next) {
      // Compare the instants, not just the day: a new city or method on
      // the same day must move the reminders too.
      if (!listEquals(_instants(prev), _instants(next))) reschedule();
    });
    ref.listen(settingsProvider, (prev, next) {
      if (prev?.localeCode != next.localeCode) reschedule();
    });
    ref.listen(extrasProvider, (_, _) => reschedule());
    return true;
  }

  static List<int> _instants(PrayerState? s) =>
      [for (final e in s?.today ?? const <PrayerEntry>[]) e.time.millisecondsSinceEpoch];

  /// Safe to call at any time and as often as needed. A request arriving
  /// while a pass is running triggers one more pass with the latest
  /// settings (it used to be dropped, leaving a stale schedule).
  Future<void> reschedule() {
    _again = true;
    return _running ??= _drain().whenComplete(() => _running = null);
  }

  Future<void> _drain() async {
    while (_again) {
      _again = false;
      try {
        await _pass();
      } catch (e) {
        debugPrint('KIRAA notifications: reschedule failed: $e');
      }
    }
  }

  Future<void> _pass() async {
    final settings = ref.read(settingsProvider);
    final prayer = ref.read(prayerProvider);
    final service = ref.read(notificationServiceProvider);
    final loc = prayer.location;

    if (!settings.notificationsEnabled || !prayer.hasData || loc == null) {
      await service.applySchedule(const [], style: settings.notifStyle);
      return;
    }

    final x = ref.read(extrasProvider);
    final s = lookupS(resolveLocale(settings.localeCode));
    final prayers = ref.read(prayerServiceProvider);
    final events = NotificationPlanner.plan(
      now: DateTime.now(),
      days: prayers.timesForDays(
        loc: loc,
        method: settings.effectiveMethod,
        hanafiAsr: settings.hanafiAsr,
        offsets: settings.offsets,
        firstDay: prayers.nowIn(loc),
        count: NotificationPlanner.horizonDays,
      ),
      enabledPrayers: settings.prayerNotifs,
      pre15: settings.pre15,
      pre30: settings.pre30,
      // iOS keeps at most 64 pending notifications per app.
      maxEvents: defaultTargetPlatform == TargetPlatform.iOS ? 60 : 150,
      content: (entry, kind) {
        final name = entry.id == PrayerId.dhuhr && entry.time.weekday == DateTime.friday
            ? s.prayerJumua
            : _prayerLabel(s, entry.id);
        final hm = '${entry.time.hour.toString().padLeft(2, '0')}:'
            '${entry.time.minute.toString().padLeft(2, '0')}';
        return PlannedContent(
          '$name · $hm',
          switch (kind) {
            NotifKind.atTime => s.notifTimeFor(name),
            NotifKind.pre15 => s.notifSoon(name, 15),
            _ => s.notifSoon(name, 30),
          },
          sound: kind == NotifKind.atTime ? x.soundFor(entry.id) : 'prayer_chime',
        );
      },
      others: (day) {
        final noon = day[PrayerId.dhuhr.index].time;
        final fajr = day[PrayerId.fajr.index].time;
        return {
          if (x.kahf && noon.weekday == DateTime.friday)
            NotifKind.kahf: noon.subtract(const Duration(hours: 3)),
          if (x.suhoor && HijriDate.fromGregorian(noon).month == 9)
            NotifKind.suhoor: fajr.subtract(const Duration(minutes: 45)),
          if (x.azkar) ...{
            NotifKind.azkarMorning: fajr.add(const Duration(minutes: 30)),
            NotifKind.azkarEvening:
                day[PrayerId.asr.index].time.add(const Duration(minutes: 30)),
          },
        };
      },
      othersContent: (day, kind) {
        final fajr = day[PrayerId.fajr.index].time;
        final hm = '${fajr.hour.toString().padLeft(2, '0')}:'
            '${fajr.minute.toString().padLeft(2, '0')}';
        return switch (kind) {
          NotifKind.kahf => PlannedContent(s.prayerJumua, s.kahfBody, route: '/reader/18'),
          NotifKind.suhoor =>
            PlannedContent(s.ramadanTitle, s.suhoorBody(hm), route: '/ramadan'),
          NotifKind.azkarMorning =>
            PlannedContent(s.azkarTitle, s.azkarMorningBody, route: '/azkar/morning'),
          _ => PlannedContent(s.azkarTitle, s.azkarEveningBody, route: '/azkar/evening'),
        };
      },
    );

    // Asked once; the reminders are scheduled either way, so they start
    // showing as soon as the user allows notifications.
    await service.ensurePermission();
    await service.applySchedule(events, style: settings.notifStyle, loud: x.loud);
  }

  /// 'system' follows the device language (French when unsupported) —
  /// the same rule as the UI.
  static Locale resolveLocale(String code) {
    final lang = code == 'system' ? PlatformDispatcher.instance.locale.languageCode : code;
    return S.supportedLocales.firstWhere(
      (l) => l.languageCode == lang,
      orElse: () => const Locale('fr'),
    );
  }

  String _prayerLabel(S s, PrayerId id) => switch (id) {
        PrayerId.fajr => s.prayerFajr,
        PrayerId.sunrise => s.prayerSunrise,
        PrayerId.dhuhr => s.prayerDhuhr,
        PrayerId.asr => s.prayerAsr,
        PrayerId.maghrib => s.prayerMaghrib,
        PrayerId.isha => s.prayerIsha,
      };
}

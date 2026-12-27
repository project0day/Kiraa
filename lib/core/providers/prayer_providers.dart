import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/prayer_service.dart';
import 'settings_provider.dart';

/// Fully resolved prayer data for the active location/date.
@immutable
class PrayerState {
  const PrayerState({
    this.location,
    this.today = const [],
    this.tomorrow = const [],
    this.next,
    this.locationNow,
    this.error,
  });

  final LocationData? location;
  final List<PrayerEntry> today;
  final List<PrayerEntry> tomorrow;
  final NextPrayerInfo? next;

  /// Current moment in the location's timezone (for date display).
  final DateTime? locationNow;

  /// Non-null when calculation failed — the UI shows an actionable error
  /// instead of fake times.
  final String? error;

  bool get hasData => today.isNotEmpty && error == null;
}

final prayerServiceProvider = Provider<PrayerService>((ref) => PrayerService());

final prayerProvider = NotifierProvider<PrayerController, PrayerState>(PrayerController.new);

class PrayerController extends Notifier<PrayerState> {
  Timer? _timer;
  String? _lastDayKey;

  @override
  PrayerState build() {
    ref.listen(settingsProvider, (prev, next) {
      final locChanged = prev?.location != next.location;
      final methodChanged = prev?.effectiveMethod != next.effectiveMethod ||
          prev?.hanafiAsr != next.hanafiAsr ||
          !mapEquals(prev?.offsets, next.offsets);
      if (locChanged || methodChanged) refresh();
    });

    _schedule();
    ref.onDispose(() => _timer?.cancel());

    return _compute();
  }

  /// Every 20 s and right on the minute, for the clock of the city: updates
  /// the countdown, detects date rollover.
  void _schedule() {
    final now = DateTime.now();
    final toMinute = 60000 - now.second * 1000 - now.millisecond + 30;
    _timer = Timer(Duration(milliseconds: toMinute < 20000 ? toMinute : 20000), () {
      _schedule();
      _tick();
    });
  }

  /// Recomputes from settings (also called on app resume).
  void refresh() {
    state = _compute();
  }

  void _tick() {
    final s = state;
    if (s.location == null || s.today.isEmpty) return;
    final now = DateTime.now();
    final dayKey = _dayKey(s.location!);
    if (dayKey != _lastDayKey) {
      refresh(); // midnight rollover (in location tz) → new schedule
    } else {
      final svc = ref.read(prayerServiceProvider);
      final next = svc.nextPrayer(today: s.today, tomorrow: s.tomorrow, now: now);
      state = PrayerState(
        location: s.location,
        today: s.today,
        tomorrow: s.tomorrow,
        next: next,
        locationNow: svc.nowIn(s.location!),
        error: null,
      );
    }
  }

  String _dayKey(LocationData loc) {
    final svc = ref.read(prayerServiceProvider);
    final locNow = svc.nowIn(loc);
    return '${locNow.year}-${locNow.month}-${locNow.day}';
  }

  PrayerState _compute() {
    final settings = ref.read(settingsProvider);
    final loc = settings.location;
    if (loc == null) return const PrayerState();

    final svc = ref.read(prayerServiceProvider);
    try {
      final now = DateTime.now();
      _lastDayKey = _dayKey(loc);
      final locNow = svc.nowIn(loc);

      final [today, tomorrow] = svc.timesForDays(
        loc: loc,
        method: settings.effectiveMethod,
        hanafiAsr: settings.hanafiAsr,
        offsets: settings.offsets,
        firstDay: locNow,
        count: 2,
      );
      final next = svc.nextPrayer(today: today, tomorrow: tomorrow, now: now);

      return PrayerState(
        location: loc,
        today: today,
        tomorrow: tomorrow,
        next: next,
        locationNow: locNow,
      );
    } catch (e) {
      return PrayerState(location: loc, error: e.toString());
    }
  }
}

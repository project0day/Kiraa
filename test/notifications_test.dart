import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kira/core/models/app_models.dart';
import 'package:kira/core/services/notification_planner.dart';
import 'package:kira/core/services/notification_service.dart';
import 'package:kira/core/services/prayer_service.dart';
import 'package:kira/core/services/settings_service.dart';

void main() {
  const paris = LocationData(label: 'P', lat: 48.8566, lng: 2.3522, tzName: 'Europe/Paris');
  final service = PrayerService();
  final five = {...PrayerId.values}..remove(PrayerId.sunrise);

  List<PlannedNotification> plan(DateTime now, {bool pre = false, int max = 1000}) =>
      NotificationPlanner.plan(
        now: now,
        days: service.timesForDays(
            loc: paris,
            method: CalcMethod.france,
            hanafiAsr: false,
            firstDay: DateTime.utc(now.year, now.month, now.day),
            count: NotificationPlanner.horizonDays),
        enabledPrayers: five,
        pre15: pre,
        pre30: pre,
        maxEvents: max,
        content: (e, k) => PlannedContent(e.id.name, k.name),
      );

  final midnight = DateTime.utc(2026, 5, 10);

  test('two weeks ahead, unique managed ids, chronological', () {
    final events = plan(midnight, pre: true);
    expect(events, hasLength(14 * 5 * 3));
    expect(events.map((e) => e.id).toSet(), hasLength(events.length));
    expect(events.every((e) => NotificationPlanner.isManaged(e.id)), isTrue);
    for (var i = 1; i < events.length; i++) {
      expect(events[i].fireAt.isBefore(events[i - 1].fireAt), isFalse);
    }
  });

  test('ids are stable from one day to the next', () {
    final today = {for (final e in plan(midnight)) e.fireAt: e.id};
    final overlap = plan(midnight.add(const Duration(days: 1)))
        .where((e) => today.containsKey(e.fireAt))
        .toList();
    expect(overlap, hasLength(13 * 5));
    for (final e in overlap) {
      expect(e.id, today[e.fireAt]);
    }
  });

  test('past events are skipped and the cap keeps the closest ones', () {
    final noonish = DateTime.utc(2026, 5, 10, 14);
    final events = plan(noonish, max: 4);
    expect(events, hasLength(4));
    expect(events.first.fireAt.isAfter(noonish), isTrue);
    expect(events.first.prayer, PrayerId.asr);
  });

  test('each style owns a channel (Android channels are immutable)', () {
    expect(NotifStyle.values.map(NotificationService.channelIdFor).toSet(), hasLength(3));
  });

  test('manifest declares the receivers that show scheduled notifications', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final needle in [
      'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver',
      'android.intent.action.BOOT_COMPLETED',
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.USE_EXACT_ALARM',
    ]) {
      expect(manifest, contains(needle));
    }
  });

  test('settings: old installs migrate, new fields survive a round trip', () {
    final old = SettingsState.fromJson({'method': 'mwl'});
    expect(old.methodAuto, isTrue);
    expect(SettingsState.fromJson({'method': 'karachi'}).effectiveMethod, CalcMethod.karachi);
    final s = old.copyWith(location: paris, offsets: {PrayerId.fajr: -3});
    final back = SettingsState.fromJson(s.toJson().cast<String, dynamic>());
    expect(back.offsets, {PrayerId.fajr: -3});
    expect(back.effectiveMethod, CalcMethod.france);
  });
}

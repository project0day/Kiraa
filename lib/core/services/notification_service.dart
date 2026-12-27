import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/app_models.dart';
import 'notification_planner.dart';

/// Wrapper around flutter_local_notifications implementing the full
/// reminder chain: channels (sound + vibration), runtime permissions
/// (Android 13+ POST_NOTIFICATIONS), exact-alarm policy (Android 12+),
/// scheduling, cancel and real test actions.
///
/// The Android receivers that actually display scheduled notifications
/// are declared in AndroidManifest.xml — the plugin does not add them.
class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  static const String _channelName = 'Prayer reminders';
  static const String _channelDesc = 'Reminders at prayer time and advance notices';
  static const String _legacyChannelId = 'kira_prayers';
  static const Color _brand = Color(0xFFD9B77A);

  static const int _soundTestId = 999;
  static const int _vibrationTestId = 998;
  static const int _scheduledTestId = 997;

  final FlutterLocalNotificationsPlugin _plugin;

  static final Int64List vibrationPattern = Int64List.fromList([0, 600, 300, 600]);

  Future<void>? _init;

  /// The screen asked for by the last tapped notification.
  static final tapped = ValueNotifier<String?>(null);

  static void _onTap(String? payload) {
    final route = payload?.split('|route=');
    if (route != null && route.length == 2 && route[1].isNotEmpty) tapped.value = route[1];
  }

  static const List<String> adhans = ['adhan_medina', 'adhan_doha', 'adhan_azeez', 'adhan_fajr'];

  /// An adhan has its own channels: normal, and one at the volume of the
  /// alarm clock, which also sounds while the phone is silent.
  static String _channelOf(NotifStyle style, String sound, bool loud) =>
      style == NotifStyle.soundAndVibrate && adhans.contains(sound)
          ? 'kiraa_$sound${loud ? '_loud' : ''}_v1'
          : channelIdFor(style);

  /// False until every reminder was handed to the OS once in this process:
  /// a force-stop wipes the alarms while the plugin still lists them as
  /// pending, so the first pass never trusts that list.
  bool _fullPassDone = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// One channel PER STYLE. Android channels are immutable, and deleting
  /// then recreating the same id restores the old settings — a single
  /// channel could therefore never change its sound or vibration.
  static String channelIdFor(NotifStyle style) => switch (style) {
        NotifStyle.soundAndVibrate => 'kiraa_prayer_sound_v2',
        NotifStyle.vibrateOnly => 'kiraa_prayer_vibrate_v2',
        NotifStyle.silent => 'kiraa_prayer_silent_v2',
      };

  Future<void> initialize() => _init ??= _initialize();

  Future<void> _initialize() async {
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const init = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_kiraa'),
      iOS: darwinInit,
      macOS: darwinInit,
    );
    try {
      await _plugin.initialize(init, onDidReceiveNotificationResponse: (r) => _onTap(r.payload));
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) _onTap(launch!.notificationResponse?.payload);
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _android?.deleteNotificationChannel(_legacyChannelId);
      }
    } catch (e) {
      // Plugin/platform unavailable (e.g. test env) — degrade silently.
      debugPrint('KIRAA notifications: initialize failed: $e');
    }
  }

  /// Creates the channels of [style] for [sounds] and removes the others, so
  /// the system settings page only ever shows those in use.
  Future<void> _applyStyle(NotifStyle style,
      {Set<String> sounds = const {}, bool loud = false}) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final sound = style == NotifStyle.soundAndVibrate;
    final vibrate = style != NotifStyle.silent;
    try {
      final wanted = {for (final n in sounds) _channelOf(style, n, loud)};
      for (final name in adhans) {
        for (final l in [false, true]) {
          final id = _channelOf(NotifStyle.soundAndVibrate, name, l);
          if (!wanted.contains(id)) {
            await _android?.deleteNotificationChannel(id);
            continue;
          }
          await _android?.createNotificationChannel(AndroidNotificationChannel(
            id,
            'Adhan',
            description: _channelDesc,
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound(name),
            audioAttributesUsage:
                l ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
            enableVibration: true,
            vibrationPattern: vibrationPattern,
            enableLights: true,
            ledColor: _brand,
          ));
        }
      }
      for (final other in NotifStyle.values) {
        if (other != style) {
          await _android?.deleteNotificationChannel(channelIdFor(other));
        }
      }
      await _android?.createNotificationChannel(AndroidNotificationChannel(
        channelIdFor(style),
        _channelName,
        description: _channelDesc,
        importance: vibrate ? Importance.max : Importance.defaultImportance,
        playSound: sound,
        sound: sound ? const RawResourceAndroidNotificationSound('prayer_chime') : null,
        enableVibration: vibrate,
        vibrationPattern: vibrate ? vibrationPattern : null,
        enableLights: true,
        ledColor: _brand,
      ));
    } catch (e) {
      debugPrint('KIRAA notifications: channel setup failed: $e');
    }
  }

  NotificationDetails _details(NotifStyle style,
      {String? body, DateTime? when, String soundName = 'prayer_chime', bool loud = false}) {
    final sound = style == NotifStyle.soundAndVibrate;
    final vibrate = style != NotifStyle.silent;
    final darwin = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: sound,
      presentBanner: true,
      presentList: true,
      interruptionLevel:
          sound ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
    );
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelOf(style, soundName, loud),
        adhans.contains(soundName) ? 'Adhan' : _channelName,
        channelDescription: _channelDesc,
        audioAttributesUsage: loud && adhans.contains(soundName)
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
        icon: 'ic_stat_kiraa',
        color: _brand,
        importance: vibrate ? Importance.max : Importance.defaultImportance,
        priority: vibrate ? Priority.max : Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        playSound: sound,
        sound: sound ? RawResourceAndroidNotificationSound(soundName) : null,
        enableVibration: vibrate,
        vibrationPattern: vibrate ? vibrationPattern : null,
        when: when?.millisecondsSinceEpoch,
        styleInformation: body == null ? null : BigTextStyleInformation(body),
      ),
      iOS: darwin,
      macOS: darwin,
    );
  }

  /// Requests notification permission (Android 13+ / iOS).
  /// Returns whether notifications may be shown.
  Future<bool> ensurePermission() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        if (await _android?.areNotificationsEnabled() ?? false) return true;
        return await _android?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
      return true;
    } catch (e) {
      debugPrint('KIRAA notifications: permission check failed: $e');
      return false;
    }
  }

  /// Whether the OS allows exact alarms (Android 12+).
  Future<bool> canScheduleExact() async {
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _android?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Opens the system dialog to allow exact alarms (Android 12+).
  Future<void> requestExactAlarmPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('KIRAA notifications: exact alarm request failed: $e');
    }
  }

  /// Number of prayer reminders currently waiting in the OS schedule.
  Future<int?> pendingCount() async {
    await initialize();
    try {
      final all = await _plugin.pendingNotificationRequests();
      return all.where((p) => NotificationPlanner.isManaged(p.id)).length;
    } catch (_) {
      return null;
    }
  }

  /// Makes the OS schedule match [events]: stale reminders are cancelled,
  /// new or changed ones scheduled, identical ones left alone.
  Future<void> applySchedule(List<PlannedNotification> events,
      {NotifStyle style = NotifStyle.soundAndVibrate, bool loud = false}) async {
    await initialize();
    await _applyStyle(style, sounds: {for (final e in events) e.sound}, loud: loud);
    final exact = await canScheduleExact();

    String payloadOf(PlannedNotification e) =>
        'prayer:${e.prayer.name}|${e.fireAt.millisecondsSinceEpoch}|${style.name}|$exact'
        '|${_channelOf(style, e.sound, loud)}|route=${e.route ?? ''}';

    final current = <int, PendingNotificationRequest>{};
    try {
      for (final p in await _plugin.pendingNotificationRequests()) {
        if (NotificationPlanner.isManaged(p.id)) current[p.id] = p;
      }
      final wanted = {for (final e in events) e.id};
      for (final id in current.keys) {
        if (!wanted.contains(id)) await _plugin.cancel(id);
      }
    } catch (e) {
      debugPrint('KIRAA notifications: cancel pass failed: $e');
    }

    var failures = 0;
    for (final e in events) {
      final payload = payloadOf(e);
      final old = current[e.id];
      if (_fullPassDone &&
          old != null &&
          old.payload == payload &&
          old.title == e.title &&
          old.body == e.body) {
        continue;
      }
      final ok = await _schedule(
        id: e.id,
        title: e.title,
        body: e.body,
        at: e.fireAt,
        details: _details(style, body: e.body, when: e.fireAt, soundName: e.sound, loud: loud),
        payload: payload,
        exact: exact,
      );
      if (!ok) failures++;
    }
    _fullPassDone = failures == 0;
    debugPrint('KIRAA notifications: ${events.length} planned, '
        '$failures failed (exact=$exact)');
  }

  /// Exact when allowed; an exact alarm refused by the OS is retried as an
  /// inexact one — a slightly late reminder beats no reminder.
  Future<bool> _schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required NotificationDetails details,
    required String payload,
    required bool exact,
  }) async {
    final when = tz.TZDateTime.from(at, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return true; // just passed

    for (final mode in [
      if (exact) AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ]) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          details,
          payload: payload,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: mode,
        );
        return true;
      } catch (e) {
        debugPrint('KIRAA notifications: schedule $id ($mode) failed: $e');
      }
    }
    return false;
  }

  Future<void> _showNow(int id, String title, String body, NotifStyle style) async {
    await ensurePermission();
    // A test may need another style's channel; the user's own channel is
    // re-applied on the next reschedule.
    try {
      await _plugin.show(id, title, body, _details(style, body: body), payload: 'test');
    } catch (e) {
      debugPrint('KIRAA notifications: test failed: $e');
    }
  }

  /// Immediate notification with the prayer sound.
  Future<void> testSound({required String title, required String body}) =>
      _showNow(_soundTestId, title, body, NotifStyle.soundAndVibrate);

  /// Immediate notification with vibration only.
  Future<void> testVibration({required String title, required String body}) =>
      _showNow(_vibrationTestId, title, body, NotifStyle.vibrateOnly);

  /// Goes through the very same alarm path as real prayer reminders, so
  /// the user can lock the phone and check that they do arrive.
  Future<bool> testScheduled({
    required String title,
    required String body,
    required NotifStyle style,
    String sound = 'prayer_chime',
    bool loud = false,
    Duration delay = const Duration(seconds: 10),
  }) async {
    if (!await ensurePermission()) return false;
    await _applyStyle(style, sounds: {sound}, loud: loud);
    final at = DateTime.now().add(delay);
    return _schedule(
      id: _scheduledTestId,
      title: title,
      body: body,
      at: at,
      details: _details(style, body: body, when: at, soundName: sound, loud: loud),
      payload: 'test',
      exact: await canScheduleExact(),
    );
  }
}

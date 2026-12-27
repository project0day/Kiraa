import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'app/app.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/notification_scheduler.dart';
import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/prayer_service.dart';
import 'shared/widgets/sky_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The same digits in dates as in the prayer times.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [
      ('Phosphor Icons', 'phosphor'),
      ('Aref Ruqaa', 'aref_ruqaa'),
      ('d3-celestial', 'd3_celestial'),
    ]) {
      yield LicenseEntryWithLineBreaks(
          [name], await rootBundle.loadString('assets/licenses/$file.txt'));
    }
  });

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Timezone bootstrap: the notification plugin schedules tz-aware
  // instants, so the local timezone must be the DEVICE zone (DST-aware).
  // Without this, tz.local falls back to UTC — reminders still land on
  // the right instant, but edge cases (DST days, planner comparisons)
  // are only correct with the real zone loaded.
  PrayerService.ensureTimeZones();
  try {
    tz.setLocalLocation(tz.getLocation(await LocationService.deviceTimezone()));
  } catch (_) {
    // flutter_timezone unavailable (test env) — UTC fallback is safe:
    // instants are preserved either way.
  }

  // Notification plugin + channel bootstrap (before the UI needs them).
  final notifications = NotificationService();
  await notifications.initialize();

  final prefs = await SharedPreferences.getInstance();

  // Loads while the first frame is prepared, so the sky comes complete.
  unawaited(SkyAssets.load());

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const KiraApp(),
    ),
  );
}

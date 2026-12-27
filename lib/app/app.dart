import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_theme.dart';
import '../core/l10n/app_localizations.dart';
import '../core/providers/extras_provider.dart';
import '../core/providers/notification_scheduler.dart';
import '../core/providers/prayer_providers.dart';
import '../core/providers/settings_provider.dart';
import '../core/providers/weather_provider.dart';
import '../core/services/location_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/widget_service.dart';
import 'router.dart';

/// Root widget: theme (Dark/Light only), locale (fr default), router.
class KiraApp extends ConsumerStatefulWidget {
  const KiraApp({super.key});

  @override
  ConsumerState<KiraApp> createState() => _KiraAppState();
}

class _KiraAppState extends ConsumerState<KiraApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _followTraveller();
      _openTapped();
    });
    NotificationService.tapped.addListener(_openTapped);
  }

  @override
  void dispose() {
    NotificationService.tapped.removeListener(_openTapped);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App resume: the date may have changed while backgrounded —
    // refresh prayer data, which re-applies the notification schedule.
    if (state == AppLifecycleState.resumed) {
      ref.read(prayerProvider.notifier).refresh();
      ref.read(weatherProvider.notifier).refresh();
      ref.read(notificationSchedulerProvider.notifier).reschedule();
      _followTraveller();
    }
  }

  /// Opens the screen a notification was about.
  void _openTapped() {
    final route = NotificationService.tapped.value;
    if (route == null || !mounted) return;
    NotificationService.tapped.value = null;
    ref.read(routerProvider).push(route);
  }

  /// GPS users who changed city get correct times without doing anything.
  Future<void> _followTraveller() async {
    final current = ref.read(settingsProvider).location;
    if (current == null || !current.isAuto) return;
    final moved = await const LocationService().refreshSilently(current);
    // Ignore the fix if the user picked another place in the meantime.
    if (moved != null && mounted && identical(ref.read(settingsProvider).location, current)) {
      await ref.read(settingsProvider.notifier).setLocation(moved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.watch(extrasProvider); // sets the Hijri correction before any date

    final locale = settings.localeCode == 'system'
        ? null
        : Locale(settings.localeCode);

    final mode = settings.themeMode;

    // Own accent color (Appearance): null → the accent of the theme.
    final accent =
        settings.accentColor == null ? null : Color(settings.accentColor!);

    return MaterialApp.router(
      title: 'KIRAA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(settings.lightPreset, accent: accent),
      darkTheme: AppTheme.build(settings.darkPreset, accent: accent),
      themeMode: mode,
      locale: locale,
      supportedLocales: S.supportedLocales,
      // French is the default when the device locale isn't supported.
      localeResolutionCallback: (deviceLocale, supported) {
        if (deviceLocale == null) return const Locale('fr');
        for (final l in supported) {
          if (l.languageCode == deviceLocale.languageCode) return l;
        }
        return const Locale('fr');
      },
      localizationsDelegates: S.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Edge-to-edge with icons matching the current theme brightness.
        final isDark = Theme.of(context).brightness == Brightness.dark;
        // Screens over a picture (Home) override it for themselves.
        final style = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        );
        return AnnotatedRegion(value: style, child: _WidgetSync(child: child));
      },
    );
  }
}

/// Keeps the Android home-screen widgets (KIRAA widgets, v1.3.0) in
/// sync: pushes the prayer payload whenever prayer data changes and
/// every time the app resumes. Sits BELOW MaterialApp/localizations so
/// localized labels (city, prayer names, countdown phrasing) are
/// available. All plugin errors are swallowed inside [WidgetService].
class _WidgetSync extends ConsumerStatefulWidget {
  const _WidgetSync({required this.child});

  final Widget? child;

  @override
  ConsumerState<_WidgetSync> createState() => _WidgetSyncState();
}

class _WidgetSyncState extends ConsumerState<_WidgetSync> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) WidgetService.update(context, ref);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Prayer data (re)loaded or location/method changed → refresh widgets.
    ref.listen(prayerProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) WidgetService.update(context, ref);
      });
    });
    ref.listen(extrasProvider.select((x) => x.hijri), (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) WidgetService.update(context, ref);
      });
    });
    // The mosque of the sky widget.
    ref.listen(settingsProvider.select((s) => s.mosqueArt), (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) WidgetService.update(context, ref);
      });
    });
    return widget.child ?? const SizedBox.shrink();
  }
}

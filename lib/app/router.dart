import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/settings_provider.dart';
import '../features/home/home_screen.dart';
import '../features/location/location_setup_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/more/azkar_screen.dart';
import '../features/more/mosques_screen.dart';
import '../features/more/names_screen.dart';
import '../features/more/ramadan_screen.dart';
import '../features/more/tasbih_screen.dart';
import '../features/quran/downloads_screen.dart';
import '../features/quran/memorize_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/prayer_details/prayer_details_screen.dart';
import '../features/qibla/qibla_compass_screen.dart';
import '../features/qibla/qibla_map_screen.dart';
import '../features/quran/audio_player_screen.dart';
import '../features/quran/quran_screen.dart';
import '../features/quran/quran_reader_screen.dart';
import '../features/quote/quote_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/adjust_screen.dart';
import '../features/settings/appearance_screen.dart';
import '../features/settings/language_screen.dart';
import '../features/settings/notifications_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/widgets_screen.dart';
import '../features/shell/main_shell.dart';

/// Central navigation. One shell with the bottom bar for the 3 tabs;
/// every nested screen is a top-level route with a themed app bar + back.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final settings = ref.read(settingsProvider);
      final path = state.matchedLocation;

      if (!settings.onboarded) {
        return path == '/onboarding' ? null : '/onboarding';
      }
      if (settings.location == null) {
        return path == '/location-setup' ? null : '/location-setup';
      }
      // Setup complete — leave the main flow alone.
      // NOTE: /location-setup must stay reachable here: Settings opens it
      // deliberately to CHANGE an existing location. Redirecting it back
      // to '/' pushed a second shell and rendered an empty window.
      if (path == '/onboarding') return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/location-setup',
        builder: (context, state) => const LocationSetupScreen(),
      ),
      GoRoute(
        path: '/quote',
        builder: (context, state) => const QuoteScreen(),
      ),

      // ── Nested screens (no bottom bar, themed back button) ────────────
      GoRoute(
        path: '/prayer-details',
        builder: (context, state) => const PrayerDetailsScreen(),
      ),
      GoRoute(
        path: '/qibla-map',
        builder: (context, state) => const QiblaMapScreen(),
      ),
      GoRoute(
        path: '/reader/:surah',
        builder: (context, state) =>
            QuranReaderScreen(surah: int.tryParse(state.pathParameters['surah'] ?? '1') ?? 1),
      ),
      GoRoute(
        path: '/player/:surah',
        builder: (context, state) =>
            AudioPlayerScreen(surah: int.tryParse(state.pathParameters['surah'] ?? '1') ?? 1),
      ),

      GoRoute(
        path: '/memorize/:surah',
        builder: (context, state) => MemorizeScreen(
          surah: (int.tryParse(state.pathParameters['surah'] ?? '') ?? 1).clamp(1, 114),
          from: int.tryParse(state.uri.queryParameters['from'] ?? '') ?? 1,
        ),
      ),
      GoRoute(path: '/downloads', builder: (_, _) => const DownloadsScreen()),
      GoRoute(path: '/calendar', builder: (_, _) => const CalendarScreen()),
      GoRoute(path: '/ramadan', builder: (_, _) => const RamadanScreen()),
      GoRoute(path: '/tasbih', builder: (_, _) => const TasbihScreen()),
      GoRoute(path: '/names', builder: (_, _) => const NamesScreen()),
      GoRoute(path: '/mosques', builder: (_, _) => const MosquesScreen()),
      GoRoute(
        path: '/azkar/:set',
        builder: (_, state) => AzkarScreen(initial: state.pathParameters['set'] ?? 'morning'),
      ),

      // ── Settings stack ────────────────────────────────────────────────
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'language',
            builder: (context, state) => const LanguageScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: 'appearance',
            builder: (context, state) => const AppearanceScreen(),
          ),
          GoRoute(
            path: 'adjust',
            builder: (context, state) => const AdjustScreen(),
          ),
          GoRoute(
            path: 'widgets',
            builder: (context, state) => const WidgetsScreen(),
          ),
          GoRoute(
            path: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
        ],
      ),

      // ── Main shell (3 tabs + bottom bar) ──────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/qibla', builder: (context, state) => const QiblaCompassScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/quran', builder: (context, state) => const QuranScreen()),
          ]),
        ],
      ),
    ],
  );
});

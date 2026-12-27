import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/weather_provider.dart';
import '../../core/services/hijri_date.dart';
import '../../core/services/sky.dart';
import '../../core/services/weather_service.dart';
import '../../shared/labels.dart';
import '../more/more_grid.dart';
import '../../shared/widgets/ayah.dart';
import '../../shared/widgets/home_backdrop.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Home tab: the living sky over a sheet with the next prayer and today's
/// schedule; reminders and the verse of the day follow below.
/// All times come from the real adhan engine (PrayerProvider) — never static.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final prayer = ref.watch(prayerProvider);

    if (prayer.error != null) {
      return KiraScaffold(
        body: ErrorPanel(
          title: s.errorGenericTitle,
          body: s.errorCalcBody,
          retryLabel: s.retry,
          onRetry: () => ref.read(prayerProvider.notifier).refresh(),
        ),
      );
    }
    if (prayer.location == null) {
      return KiraScaffold(body: _buildNoLocation(context, s));
    }

    final settings = ref.watch(settingsProvider);
    final weather = ref.watch(weatherProvider);
    final kira = context.kira;
    final now = prayer.locationNow ?? DateTime.now();
    final frame = SkyFrame.at(
      now.hour * 60 + now.minute + now.second / 60,
      SkyFrame.minutes(prayer.today),
      weather: weather?.sky ?? SkyWeather.clear,
    );
    final moon = MoonPhase.at(now);
    final light = HomeBackdrop.isDark(settings, kira, frame);

    final horizon = HomeBackdrop.horizonOf(context);

    return _HomeStack(
      horizon: horizon,
      lightIcons: light,
      backdrop: (onFrame) => Semantics(
        image: true,
        label: HomeBackdrop.isLive(settings) && frame.moon != null
            ? s.moonToday(moonName(s, moon), (moon.illuminated * 100).round())
            : null,
        // New weather comes in gently instead of jumping.
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 1800),
          layoutBuilder: (now, before) => Stack(fit: StackFit.expand, children: [...before, ?now]),
          child: HomeBackdrop(
            key: ValueKey(weather?.sky ?? SkyWeather.clear),
            settings: settings,
            frame: frame,
            moon: moon,
            horizon: horizon,
            weather: weather?.sky ?? SkyWeather.clear,
            moment: now,
            latitude: prayer.location!.lat,
            longitude: prayer.location!.lng,
            onFrame: onFrame,
          ),
        ),
      ),
      header: _Header(prayer: prayer, weather: weather, night: frame.night >= 0.5),
      sheet: _Sheet(prayer: prayer, now: now, moon: moon),
    );
  }

  Widget _buildNoLocation(BuildContext context, S s) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppInsets.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StarMedallion(size: 92, child: KiraIcon(KiraIcons.pinOff, size: 40)),
            const SizedBox(height: AppInsets.l),
            Text(
              s.locSubtitle,
              textAlign: TextAlign.center,
              style: AppStyles.muted(context, 14, h: 1.6),
            ),
            const SizedBox(height: AppInsets.xxl),
            GoldButton(
              label: s.changeLocationBtn,
              icon: KiraIcons.pin,
              onTap: () => context.push('/location-setup'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picture at the back, sheet sliding over it. The city goes up together
/// with the sheet, which then fills the status bar zone with its color.
class _HomeStack extends StatefulWidget {
  const _HomeStack({
    required this.horizon,
    required this.lightIcons,
    required this.backdrop,
    required this.header,
    required this.sheet,
  });

  final double horizon;
  final bool lightIcons;
  final Widget Function(VoidCallback onFrame) backdrop;
  final Widget header;
  final Widget sheet;

  @override
  State<_HomeStack> createState() => _HomeStackState();
}

class _HomeStackState extends State<_HomeStack> {
  bool _covered = false;

  /// While the sheet moves the sky lives on at its own pace, and the frames
  /// of the sheet in between reuse its last picture: painting the whole sky
  /// for each of them would make the sheet stutter.
  final _picture = SnapshotController();

  /// Behind the sheet the sky may rest.
  final _seen = ValueNotifier(true);

  void _skyMoved() {
    if (_picture.allowSnapshotting) _picture.clear();
  }

  @override
  void dispose() {
    _picture.dispose();
    _seen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final height = MediaQuery.sizeOf(context).height;
    final light = _covered ? Theme.of(context).brightness == Brightness.dark : widget.lightIcons;

    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
        statusBarBrightness: light ? Brightness.dark : Brightness.light,
      ),
      child: KiraScaffold(
        fullBleed: true,
        body: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.axis != Axis.vertical) return false;
            if (n is ScrollStartNotification) _picture.allowSnapshotting = true;
            if (n is ScrollEndNotification) _picture.allowSnapshotting = false;
            final covered = n.metrics.pixels > widget.horizon - top;
            if (covered != _covered) setState(() => _covered = covered);
            _seen.value = !covered;
            return false;
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: SnapshotWidget(
                  controller: _picture,
                  autoresize: true,
                  child: ValueListenableBuilder(
                    valueListenable: _seen,
                    builder: (_, seen, child) => TickerMode(enabled: seen, child: child!),
                    child: widget.backdrop(_skyMoved),
                  ),
                ),
              ),
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: widget.horizon,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppInsets.l,
                              top + AppInsets.s,
                              AppInsets.l,
                              0,
                            ),
                            child: widget.header,
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(minHeight: height - widget.horizon),
                        child: RepaintBoundary(child: widget.sheet),
                      ),
                    ],
                  ),
                ),
              ),
              if (_covered)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: top,
                  child: ColoredBox(color: context.kira.bgTop),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// City with the weather, and the way into the settings. Dark glass in
/// every theme: it lies on the sky or on the user's picture.
class _Header extends StatelessWidget {
  const _Header({required this.prayer, required this.weather, required this.night});

  final PrayerState prayer;
  final Weather? weather;
  final bool night;

  static const _glass = Color(0x9E061C28);
  static const _edge = BorderSide(color: Color(0x2EFFFFFF));
  static const _gold = Color(0xFFE0BE82);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final city = prayer.location?.labelFor(Localizations.localeOf(context)) ?? '—';
    final style = AppStyles.body(context, 15, w: FontWeight.w600, color: AppColors.ivory);
    final w = weather;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Material(
              color: _glass,
              shape: const StadiumBorder(side: _edge),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/location-setup'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: const EdgeInsets.fromLTRB(14, 5, 17, 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const KiraIcon(KiraIcons.pin, size: 20, color: _gold),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style.copyWith(height: 1.2),
                            ),
                            // The time there, whatever the phone is set to.
                            if (prayer.locationNow != null)
                              Text(
                                formatHm(prayer.locationNow!),
                                maxLines: 1,
                                style: style.copyWith(
                                  fontSize: 14,
                                  height: 1.2,
                                  color: _gold,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (w != null) ...[
                        Container(
                          width: 1,
                          height: 20,
                          margin: const EdgeInsets.symmetric(horizontal: 11),
                          color: const Color(0x40FFFFFF),
                        ),
                        KiraIcon(
                          weatherIcon(w.kind, night: night),
                          size: 20,
                          color: AppColors.ivory,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${w.celsius.round()}° ${weatherName(s, w.kind)}',
                          maxLines: 1,
                          style: style,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: s.settingsTitle,
          child: Semantics(
            button: true,
            label: s.settingsTitle,
            child: Material(
              color: _glass,
              shape: const CircleBorder(side: _edge),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/settings'),
                child: const SizedBox.square(
                  dimension: 46,
                  child: Center(child: KiraIcon(KiraIcons.gear, size: 23, color: AppColors.ivory)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Sheet extends ConsumerWidget {
  const _Sheet({required this.prayer, required this.now, required this.moon});

  final PrayerState prayer;
  final DateTime now;
  final MoonPhase moon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final next = prayer.next;
    final date = DateFormat('EEEE, d MMMM', s.localeName).format(now);
    final hijri = HijriDate.fromGregorian(now).label(s.localeName);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kira.bgTop, Color.lerp(kira.bgTop, kira.bgBottom, dark ? 0.85 : 0.5)!],
        ),
        border: Border(top: BorderSide(color: kira.accentGold.withValues(alpha: 0.55))),
        boxShadow: const [
          BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, -6)),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          9,
          18,
          MediaQuery.paddingOf(context).bottom + AppInsets.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle: there is more below.
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: kira.accentGold.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 7),
            if (next != null) _Next(next: next, onTap: () => context.push('/prayer-details')),
            const SizedBox(height: 13),
            for (final row in [prayer.today.take(3), prayer.today.skip(3)]) ...[
              Row(
                children: [
                  for (final (i, e) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _PrayerTile(
                        entry: e,
                        next: next != null && next.entry.id == e.id,
                        time: next != null && next.isTomorrow && next.entry.id == e.id
                            ? next.entry.time
                            : e.time,
                        // After Isha the whole row belongs to tomorrow.
                        past: next != null && !next.isTomorrow && e.time.isBefore(now),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            Text(
              '${date[0].toUpperCase()}${date.substring(1)} · $hijri',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppStyles.muted(context, 13, w: FontWeight.w500),
            ),
            // The rest starts below the edge of the screen.
            SizedBox(height: MediaQuery.paddingOf(context).bottom + 28),
            const MoreGrid(),
            const SizedBox(height: AppInsets.xxl),
            SectionLabel(s.remindersTitle, onMore: () => context.push('/settings/notifications')),
            _Reminders(today: prayer.today),
            const SizedBox(height: AppInsets.xxl),
            _VerseOfDay(date: now),
            const SizedBox(height: AppInsets.xl),
            Text(
              s.moonToday(moonName(s, moon), (moon.illuminated * 100).round()),
              textAlign: TextAlign.center,
              style: AppStyles.muted(context, 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _Next extends StatelessWidget {
  const _Next({required this.next, required this.onTap});

  final NextPrayerInfo next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.l),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    next.isTomorrow ? '${s.nextPrayerLabel} · ${s.tomorrow}' : s.nextPrayerLabel,
                    maxLines: 1,
                    style: AppStyles.gold(context, 13),
                  ),
                ),
                Text(
                  prayerNameOn(s, next.entry.id, next.entry.time),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.display(context, 31, h: 1.2),
                ),
                Text(
                  timeLeft(s, next.remaining),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.muted(context, 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatHm(next.entry.time),
            textScaler: TextScaler.noScaling,
            style: AppStyles.body(
              context,
              MediaQuery.sizeOf(context).width < 350 ? 44 : 54,
              w: FontWeight.w700,
              h: 1,
            ).copyWith(letterSpacing: -2, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.entry,
    required this.time,
    required this.next,
    required this.past,
  });

  final PrayerEntry entry;
  final DateTime time;
  final bool next;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final dark = scheme.brightness == Brightness.dark;
    final fg = next
        ? scheme.onPrimary
        : past
        ? scheme.onSurfaceVariant.withValues(alpha: 0.82)
        : scheme.onSurface;
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      selected: next,
      label: '${prayerNameOn(s, entry.id, time)}, ${formatHm(time)}',
      excludeSemantics: true,
      child: Material(
        color: next
            ? kira.accentGold
            : dark
            ? const Color(0x12FFFFFF)
            : const Color(0x8CFFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: next
                ? kira.accentGold
                : dark
                ? const Color(0x24FFFFFF)
                : kira.accentGold.withValues(alpha: 0.22),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/prayer-details'),
          child: SizedBox(
            height: 86,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: [
                    KiraIcon(prayerIcon(entry.id), size: 23, color: fg),
                    const SizedBox(height: 2),
                    Text(
                      prayerNameOn(s, entry.id, time),
                      style: AppStyles.body(context, 13, w: FontWeight.w600, color: fg),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatHm(time),
                      style: AppStyles.body(
                        context,
                        18,
                        w: FontWeight.w700,
                        color: fg,
                      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One tap switches the reminder of a prayer.
class _Reminders extends ConsumerWidget {
  const _Reminders({required this.today});
  final List<PrayerEntry> today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    final prayers = today.where((e) => e.id.isPrayer).toList();
    return Row(
      children: [
        for (final (i, e) in prayers.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(
              builder: (context) {
                final on = settings.notificationsEnabled && settings.prayerNotifs.contains(e.id);
                return ChoiceTile(
                  selected: on,
                  label: prayerName(s, e.id),
                  height: 70,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    if (!settings.notificationsEnabled) {
                      context.push('/settings/notifications');
                      return;
                    }
                    ref.read(settingsProvider.notifier).togglePrayerNotif(e.id, !on);
                  },
                  child: Builder(
                    builder: (context) => KiraIcon(
                      on ? KiraIcons.bell : KiraIcons.bellOff,
                      size: 22,
                      color: IconTheme.of(context).color!,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _VerseOfDay extends ConsumerWidget {
  const _VerseOfDay({required this.date});

  /// The verse follows the location's calendar date, like the schedule.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final list = ref.watch(surahsProvider).valueOrNull;
    if (list == null) return const SizedBox.shrink();
    final (surahN, verseN) = verseOfTheDay(list, date);
    final surah = list[surahN - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(s.verseOfDay, onMore: () => context.push('/quote')),
        SurfaceCard(
          padding: EdgeInsets.zero,
          onTap: () => context.push('/quote'),
          child: OrnateFrame(
            padding: const EdgeInsets.fromLTRB(28, 26, 28, 24),
            child: Column(
              children: [
                AyahText(surah: surah, verse: verseN, size: 22, centered: true, maxLines: 4),
                const SizedBox(height: AppInsets.m),
                const OrnamentDivider(width: 150),
                const SizedBox(height: AppInsets.s),
                Text(
                  '${surah.title(s.localeName)} · ${s.verseLabel(verseN)}',
                  style: AppStyles.gold(context, 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

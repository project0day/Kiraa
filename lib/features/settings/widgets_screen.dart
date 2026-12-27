import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/compass_providers.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/services/hijri_date.dart';
import '../../core/services/widget_service.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import 'live_widget_preview.dart';

enum _Family {
  next('Next', false),
  schedule('Schedule', true),
  date('Date', false),
  qibla('Qibla', false),
  quote('Quote', true);

  const _Family(this.native, this.wide);

  final String native;
  final bool wide;
}

/// Colors of the native widgets (res/drawable/widget_bg_*.xml).
enum _Look {
  dark('Dark', [Color(0xFF091B26), Color(0xFF091B26)], Color(0xFF224152), Color(0xFFF5F0E6),
      Color(0xFFA8B6BC), Color(0xFFD9B77A)),
  light('Light', [Color(0xFFFAF7EF), Color(0xFFFAF7EF)], Color(0xFFD8CCB0), Color(0xFF1B2A33),
      Color(0xFF5C6B73), Color(0xFF8F6A2A)),
  gold('Gold', [Color(0xFF0D332F), Color(0xFF06131D)], Color(0xFFD9B77A), Color(0xFFF5F0E6),
      Color(0xFFE8CE9A), Color(0xFFD9B77A));

  const _Look(this.native, this.fill, this.edge, this.text, this.muted, this.accent);

  final String native;
  final List<Color> fill;
  final Color edge;
  final Color text;
  final Color muted;
  final Color accent;
}

/// The home-screen widgets as they will look, each with a button that puts
/// it on the home screen.
class WidgetsScreen extends ConsumerStatefulWidget {
  const WidgetsScreen({super.key});

  @override
  ConsumerState<WidgetsScreen> createState() => _WidgetsScreenState();
}

class _WidgetsScreenState extends ConsumerState<WidgetsScreen> {
  LiveLook _look = LiveLook.dark;

  /// The classic widgets have no glass.
  _Look get _classic => switch (_look) {
        LiveLook.light => _Look.light,
        LiveLook.gold => _Look.gold,
        _ => _Look.dark,
      };

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 6)));

  Future<void> _add(String provider) async {
    final s = S.of(context);
    await WidgetService.update(context, ref); // so that it comes filled in
    final asked = await WidgetService.pin(provider, theme: _look.name);
    if (mounted) _say(asked ? s.widgetsPinAsked : s.widgetsHowTo);
  }

  /// Glass only shows on top of something.
  Widget _onWallpaper(Widget preview) => _look != LiveLook.glass
      ? preview
      : Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2B6078), Color(0xFF5C8C8C), Color(0xFFB08E62)],
            ),
          ),
          child: preview,
        );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final titles = {
      _Family.next: s.widgetFamilyNext,
      _Family.schedule: s.widgetFamilyTimes,
      _Family.date: s.widgetFamilyDate,
      _Family.qibla: s.widgetFamilyQibla,
      _Family.quote: s.widgetFamilyQuote,
    };

    final liveTitles = {
      LiveFamily.count: s.widgetLiveCount,
      LiveFamily.ring: s.widgetLiveRing,
      LiveFamily.strip: s.widgetLiveStrip,
      LiveFamily.mini: s.widgetLiveMini,
      LiveFamily.sky: s.widgetLiveSky,
      LiveFamily.day: s.widgetLiveDay,
      LiveFamily.arc: s.widgetLiveArc,
      LiveFamily.five: s.widgetLiveFive,
      LiveFamily.ramadan: s.widgetLiveRamadan,
      LiveFamily.names: s.widgetLiveNames,
    };
    Widget section(String text) => Padding(
          padding: const EdgeInsets.only(bottom: AppInsets.m),
          child: Text(text, style: AppStyles.display(context, 20)),
        );
    Widget card(String title, Widget preview, String provider) => Padding(
          padding: const EdgeInsets.only(bottom: AppInsets.m),
          child: SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AppStyles.body(context, 15, w: FontWeight.w600)),
                const SizedBox(height: AppInsets.m),
                Center(child: preview),
                const SizedBox(height: AppInsets.m),
                OutlinedButton(
                  onPressed: () => _add(provider),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kira.accentGold,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  child: Text(s.widgetsAddBtn),
                ),
              ],
            ),
          ),
        );

    return KiraScaffold(
      appBar: KiraAppBar(title: s.widgetsScreenTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppInsets.xl, AppInsets.m, AppInsets.xl,
            AppInsets.xxxl + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(s.widgetsIntro, style: AppStyles.muted(context, 14, h: 1.5)),
          const SizedBox(height: AppInsets.l),
          Row(
            children: [
              for (final (look, label) in [
                (LiveLook.dark, s.themeDark),
                (LiveLook.light, s.themeLight),
                (LiveLook.gold, s.accentDefault),
                (LiveLook.glass, s.widgetGlass),
              ]) ...[
                if (look != LiveLook.dark) const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
                    ),
                    selected: _look == look,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _look = look),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppInsets.l),
          section(s.widgetsLiveTitle),
          for (final f in LiveFamily.values)
            card(liveTitles[f]!, _onWallpaper(LiveWidgetPreview(family: f, look: _look)),
                '${f.native}Widget'),
          const SizedBox(height: AppInsets.s),
          section(s.widgetsClassicTitle),
          for (final f in _Family.values)
            card(titles[f]!, _Preview(family: f, look: _classic),
                '${f.native}${_classic.native}Widget'),
          const SizedBox(height: AppInsets.s),
          Text(s.widgetsHowTo, style: AppStyles.muted(context, 13, h: 1.5)),
          const SizedBox(height: AppInsets.l),
          GoldButton(
            label: s.widgetsRefreshBtn,
            icon: KiraIcons.refresh,
            expanded: true,
            onTap: () async {
              await WidgetService.update(context, ref);
              if (mounted) _say(s.widgetsRefreshDone);
            },
          ),
        ],
      ),
    );
  }
}

/// A picture of the native widget with the user's own data.
class _Preview extends ConsumerWidget {
  const _Preview({required this.family, required this.look});

  final _Family family;
  final _Look look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final prayer = ref.watch(prayerProvider);
    final now = prayer.locationNow ?? DateTime.now();
    final city = prayer.location?.labelFor(Localizations.localeOf(context)) ?? '—';
    final next = prayer.next;
    final date = DateFormat('d MMMM', s.localeName).format(now);
    TextStyle t(double size, Color c, [FontWeight w = FontWeight.w400]) =>
        AppStyles.body(context, size, w: w, color: c).copyWith(height: 1.25);
    final app = Text('KIRAA', style: t(11, look.accent, FontWeight.w700).copyWith(letterSpacing: 3));
    Widget line(String text, TextStyle style) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, maxLines: 1, style: style),
        );

    final content = switch (family) {
      _Family.next => [
          app,
          line(city, t(11, look.muted)),
          const SizedBox(height: 4),
          line(next == null ? '—' : prayerNameOn(s, next.entry.id, next.entry.time), t(18, look.text, FontWeight.w700)),
          line(next == null ? '—' : formatHm(next.entry.time), t(30, look.accent, FontWeight.w700)),
          if (next != null) line(timeLeft(s, next.remaining), t(12, look.muted)),
        ],
      _Family.date => [
          app,
          const SizedBox(height: 6),
          line(date, t(21, look.text, FontWeight.w700)),
          line(HijriDate.fromGregorian(now).label(s.localeName), t(12, look.accent)),
          const SizedBox(height: 4),
          line(city, t(11, look.muted)),
        ],
      _Family.qibla => [
          app,
          const SizedBox(height: 8),
          if (ref.watch(qiblaProvider) case final qibla?) ...[
            Transform.rotate(
              angle: qibla.bearing * math.pi / 180,
              child: Icon(Icons.navigation_rounded, size: 40, color: look.accent),
            ),
            line('${qibla.bearing.round()}°',
                t(24, look.text, FontWeight.w700)),
          ],
          line(city, t(11, look.muted)),
        ],
      _Family.schedule => [
          Row(children: [
            app,
            const SizedBox(width: 8),
            Expanded(
              child: Text('$city · $date',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: t(11, look.muted)),
            ),
          ]),
          const SizedBox(height: 6),
          for (final e in prayer.today)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(prayerNameOn(s, e.id, e.time), style: t(13, _isNext(prayer, e.id) ? look.accent : look.text)),
                  Text(formatHm(e.time),
                      style: t(13, _isNext(prayer, e.id) ? look.accent : look.muted, FontWeight.w700)),
                ],
              ),
            ),
        ],
      _Family.quote => () {
          final surahs = ref.watch(surahsProvider).valueOrNull;
          if (surahs == null) return [app];
          final (sn, vn) = verseOfTheDay(surahs, now);
          final su = surahs[sn - 1];
          return [
            Row(children: [
              app,
              const SizedBox(width: 8),
              Expanded(
                child: Text('${su.title(s.localeName)} · $sn:$vn',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: t(11, look.muted)),
              ),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Text(su.verses[vn - 1],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: AppStyles.arabic(context, 17).copyWith(color: look.text, height: 1.7)),
              ),
            ),
          ];
        }(),
    };

    return MediaQuery.withNoTextScaling(
      child: ExcludeSemantics(
        child: Container(
          width: family.wide ? 300 : 158,
          height: family == _Family.schedule ? 208 : 158,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: look.edge),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: look.fill,
            ),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: content),
        ),
      ),
    );
  }

  static bool _isNext(PrayerState p, PrayerId id) =>
      p.next != null && !p.next!.isTomorrow && p.next!.entry.id == id;
}

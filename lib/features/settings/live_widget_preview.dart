import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/azkar_provider.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/hijri_date.dart';
import '../../shared/labels.dart';

/// The widgets with a countdown in seconds (KiraLiveWidgets.kt).
enum LiveFamily {
  count('Count', Size(158, 158)),
  ring('Ring', Size(158, 158)),
  strip('Strip', Size(316, 72)),
  mini('Mini', Size(158, 72)),
  sky('Sky', Size(316, 158)),
  day('Day', Size(316, 158)),
  arc('Arc', Size(316, 158)),
  five('Five', Size(316, 158)),
  ramadan('Ramadan', Size(316, 158)),
  names('Names', Size(158, 158));

  const LiveFamily(this.native, this.size);

  final String native;
  final Size size;
}

/// Colors of the live widgets: LiveLook in KiraLiveWidgets.kt.
enum LiveLook {
  dark([Color(0xFF091B26), Color(0xFF091B26)], Color(0xFF224152), Color(0xFFF5F0E6),
      Color(0xFFA8B6BC), Color(0xFFD9B77A), Color(0x59D9B77A), Color(0xFF0A2622)),
  light([Color(0xFFFAF7EF), Color(0xFFFAF7EF)], Color(0xFFD8CCB0), Color(0xFF1B2A33),
      Color(0xFF5C6B73), Color(0xFF855F20), Color(0x59855F20), Color(0xFFFFFFFF)),
  gold([Color(0xFF0D332F), Color(0xFF06131D)], Color(0xFFD9B77A), Color(0xFFF5F0E6),
      Color(0xFFE8CE9A), Color(0xFFD9B77A), Color(0x80D9B77A), Color(0xFF0A2622)),
  glass([Color(0x6B06131D), Color(0x6B06131D)], Color(0x38FFFFFF), Color(0xFFFFFFFF),
      Color(0xFFE3EAEC), Color(0xFFF0D49B), Color(0x59FFFFFF), Color(0xFF0A2622));

  const LiveLook(
      this.fill, this.edge, this.text, this.muted, this.accent, this.line, this.onAccent);

  final List<Color> fill;
  final Color edge;
  final Color text;
  final Color muted;
  final Color accent;
  final Color line;
  final Color onAccent;
}

const _arabic = {
  PrayerId.fajr: 'الفجر',
  PrayerId.sunrise: 'الشروق',
  PrayerId.dhuhr: 'الظهر',
  PrayerId.asr: 'العصر',
  PrayerId.maghrib: 'المغرب',
  PrayerId.isha: 'العشاء',
};

/// A live widget as the home screen will show it, with the user's own data.
class LiveWidgetPreview extends ConsumerStatefulWidget {
  const LiveWidgetPreview({super.key, required this.family, required this.look});

  final LiveFamily family;
  final LiveLook look;

  @override
  ConsumerState<LiveWidgetPreview> createState() => _LiveWidgetPreviewState();
}

class _LiveWidgetPreviewState extends ConsumerState<LiveWidgetPreview> {
  late final Timer _second;
  final _since = Stopwatch()..start(); // since the last prayer state

  @override
  void initState() {
    super.initState();
    _second = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _second.cancel();
    super.dispose();
  }

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final s = math.max(0, d.inSeconds);
    return s >= 3600
        ? '${s ~/ 3600}:${two(s ~/ 60 % 60)}:${two(s % 60)}'
        : '${two(s ~/ 60)}:${two(s % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(prayerProvider, (_, _) => _since.reset());
    final s = S.of(context);
    final family = widget.family;
    final look = family == LiveFamily.sky ? LiveLook.glass : widget.look;
    final prayer = ref.watch(prayerProvider);
    final next = prayer.next;
    final now = prayer.locationNow ?? DateTime.now();
    final city = prayer.location?.labelFor(Localizations.localeOf(context)) ?? '—';
    final date = DateFormat('d MMMM', s.localeName).format(now);
    final prayers = prayer.today.where((e) => e.id != PrayerId.sunrise).toList();
    final name = next == null ? '—' : prayerNameOn(s, next.entry.id, next.entry.time);
    final time = next == null ? '—' : formatHm(next.entry.time);
    final left = next == null ? '—' : _clock(next.remaining - _since.elapsed);

    TextStyle t(double size, Color c, [FontWeight w = FontWeight.w400]) =>
        AppStyles.body(context, size, w: w, color: c)
            .copyWith(height: 1.2, fontFeatures: const [FontFeature.tabularFigures()], fontFamilyFallback: const ['Amiri']);
    Widget fit(Widget child, [Alignment at = Alignment.center]) =>
        FittedBox(fit: BoxFit.scaleDown, alignment: at, child: child);
    Widget txt(String text, double size, Color c, [FontWeight w = FontWeight.w400]) =>
        fit(Text(text, maxLines: 1, style: t(size, c, w)));
    Widget script(String text, double size, Color c, [Alignment at = Alignment.center]) => fit(Text(
          text,
          textDirection: TextDirection.rtl,
          style: TextStyle(
              fontFamily: 'ArefRuqaa',
              fontWeight: FontWeight.w700,
              fontSize: size,
              height: 1.25,
              color: c),
        ), at);
    Widget arabic(PrayerId? id, double size, Color c, [Alignment at = Alignment.center]) =>
        script(
            id == PrayerId.dhuhr &&
                    (next == null ? now : next.entry.time).weekday == DateTime.friday
                ? 'الجمعة'
                : _arabic[id] ?? '',
            size,
            c,
            at);
    final id = next?.entry.id;
    Widget title(Color text, Color accent, [Alignment at = Alignment.center]) => fit(
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(name, style: t(17, text, FontWeight.w600)),
            const SizedBox(width: 9),
            arabic(id, 26, accent),
            const SizedBox(width: 9),
            Text(time, style: t(17, text, FontWeight.w600)),
          ]),
          at,
        );
    Widget block() => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title(look.text, look.accent),
            Container(
                height: 1, color: look.line, margin: const EdgeInsets.only(top: 6, bottom: 7)),
            txt(left, 35, look.accent, FontWeight.w700),
            const SizedBox(height: 5),
            txt(city, 12, look.muted),
          ],
        );

    final content = switch (family) {
      LiveFamily.count => Padding(padding: const EdgeInsets.all(12), child: block()),
      LiveFamily.ring => Padding(
          padding: const EdgeInsets.all(11),
          child: CustomPaint(
            painter: _Ring(look, _progress(prayer, now)),
            child: Center(
              child: SizedBox(
                width: 108,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  arabic(id, 28, look.accent),
                  txt(left, 24, look.text, FontWeight.w700),
                  const SizedBox(height: 2),
                  txt('$name · $time', 12, look.muted),
                ]),
              ),
            ),
          ),
        ),
      LiveFamily.strip => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            SizedBox(width: 50, child: arabic(id, 31, look.accent)),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  txt(name, 15, look.text, FontWeight.w600),
                  const SizedBox(height: 2),
                  txt(city, 12, look.muted),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(flex: 6, child: txt(left, 28, look.accent, FontWeight.w700)),
            const SizedBox(width: 10),
            Text(time, style: t(19, look.text, FontWeight.w600)),
          ]),
        ),
      LiveFamily.mini => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            Expanded(flex: 38, child: arabic(id, 30, look.accent, Alignment.centerRight)),
            const SizedBox(width: 9),
            Expanded(
              flex: 62,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  txt(left, 22, look.text, FontWeight.w700),
                  const SizedBox(height: 2),
                  txt('$name · $time', 11, look.muted),
                ],
              ),
            ),
          ]),
        ),
      LiveFamily.sky => _sky(
          prayer,
          now,
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(Colors.white, const Color(0xFFF6DDA8), Alignment.centerLeft),
              const SizedBox(height: 4),
              txt(left, 38, Colors.white, FontWeight.w700),
              const SizedBox(height: 4),
              txt('$city · $date', 13, Colors.white),
            ],
          ),
        ),
      LiveFamily.day => Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: block()),
            Container(
                width: 1,
                color: look.line,
                margin: const EdgeInsets.fromLTRB(12, 8, 10, 8)),
            Expanded(
              child: Column(children: [
                for (final e in prayers)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: e.id == id ? look.accent : null,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        Expanded(
                          child: fit(
                              Text(prayerNameOn(s, e.id, e.time),
                                  style: t(13, e.id == id ? look.onAccent : look.text,
                                      FontWeight.w600)),
                              Alignment.centerLeft),
                        ),
                        Text(formatHm(e.time),
                            style: t(13, e.id == id ? look.onAccent : look.muted,
                                FontWeight.w600)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      LiveFamily.arc => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Column(children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _Arc(look, prayer.today, next, now),
              ),
            ),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  title(look.text, look.accent, Alignment.centerLeft),
                  txt(city, 12, look.muted),
                ]),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: fit(Text(left, style: t(31, look.accent, FontWeight.w700)),
                    Alignment.centerRight),
              ),
            ]),
          ]),
        ),
      LiveFamily.five => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(children: [
                Expanded(
                  child: fit(Text('$city · $date', style: t(13, look.muted)),
                      Alignment.centerLeft),
                ),
                const SizedBox(width: 8),
                Text(left, style: t(21, look.accent, FontWeight.w700)),
              ]),
            ),
            const SizedBox(height: 7),
            Row(children: [
              for (final e in prayers)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
                    decoration: BoxDecoration(
                      color: e.id == id ? look.accent : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(children: [
                      arabic(e.id, 22, e.id == id ? look.onAccent : look.accent),
                      const SizedBox(height: 2),
                      txt(prayerNameOn(s, e.id, e.time), 11, e.id == id ? look.onAccent : look.text,
                          FontWeight.w600),
                      const SizedBox(height: 2),
                      txt(formatHm(e.time), 14, e.id == id ? look.onAccent : look.muted,
                          FontWeight.w700),
                    ]),
                  ),
                ),
            ]),
          ]),
        ),
      LiveFamily.ramadan => () {
          final (_, start, length) = HijriDate.ramadan(now);
          final number =
              DateTime.utc(now.year, now.month, now.day).difference(start).inDays + 1;
          DateTime? at(List<PrayerEntry> day, PrayerId id) =>
              day.where((e) => e.id == id).firstOrNull?.time;
          final target = [
            (at(prayer.today, PrayerId.fajr), s.ramadanToSuhoor),
            (at(prayer.today, PrayerId.maghrib), s.ramadanToIftar),
            (at(prayer.tomorrow, PrayerId.fajr), s.ramadanToSuhoor),
          ].where((t) => t.$1?.isAfter(now) ?? false).firstOrNull;
          final running = number >= 1 && number <= length;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(children: [
              Row(children: [
                Expanded(child: script('رمضان', 25, look.accent, Alignment.centerLeft)),
                Expanded(
                  flex: 2,
                  child: fit(
                      Text(
                          running
                              ? '${s.ramadanDayN(number)} · ${target?.$2 ?? ''}'
                              : s.ramadanDays,
                          style: t(14, look.muted)),
                      Alignment.centerRight),
                ),
              ]),
              Expanded(
                child: Center(
                  child: txt(
                      running && target != null
                          ? _clock(target.$1!.difference(now) - _since.elapsed)
                          : '${1 - number}',
                      38,
                      look.accent,
                      FontWeight.w700),
                ),
              ),
              Container(
                  height: 1, color: look.line, margin: const EdgeInsets.only(top: 4, bottom: 6)),
              Row(children: [
                for (final (label, id) in [
                  (s.suhoorLabel, PrayerId.fajr),
                  (s.iftarLabel, PrayerId.maghrib),
                ])
                  Expanded(
                    child: Column(children: [
                      txt(label, 12, look.muted),
                      txt(at(prayer.today, id) == null ? '—' : formatHm(at(prayer.today, id)!), 18,
                          look.text, FontWeight.w700),
                    ]),
                  ),
              ]),
            ]),
          );
        }(),
      LiveFamily.names => () {
          final n = ref.watch(namesProvider).valueOrNull?[nameOfTheDay(now)];
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              txt(s.nameOfDay, 12, look.muted),
              Expanded(child: Center(child: script(n?.arabic ?? '', 42, look.accent))),
              txt(n?.sound(s.localeName) ?? '', 16, look.text, FontWeight.w600),
              const SizedBox(height: 2),
              Text(n?.meaning(s.localeName) ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: t(11, look.muted)),
            ]),
          );
        }(),
    };

    final card = SizedBox.fromSize(
      size: family.size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: look.edge),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight, colors: look.fill),
            ),
            child: content,
          ),
        ),
      ),
    );
    return MediaQuery.withNoTextScaling(
      // Android never mirrors the widgets of this app.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ExcludeSemantics(child: FittedBox(fit: BoxFit.scaleDown, child: card)),
      ),
    );
  }

  /// How much of the time between two prayers has passed.
  double _progress(PrayerState p, DateTime now) {
    final next = p.next;
    if (next == null) return 0;
    final before = p.today
        .where((e) => e.id != PrayerId.sunrise && !e.time.isAfter(now))
        .lastOrNull;
    final from = before?.time ??
        p.today.lastOrNull?.time.subtract(const Duration(days: 1)) ??
        now;
    final past = now.difference(from).inSeconds;
    final whole = past + next.remaining.inSeconds;
    return whole <= 0 ? 0 : (past / whole).clamp(0.0, 1.0);
  }

  Widget _sky(PrayerState p, DateTime now, Widget child) {
    DateTime? at(PrayerId id) => p.today.where((e) => e.id == id).firstOrNull?.time;
    final rise = at(PrayerId.sunrise), set = at(PrayerId.maghrib);
    bool near(DateTime? t) => t != null && now.difference(t).inMinutes.abs() < 40;
    final day = rise == null || set == null || (!now.isBefore(rise) && now.isBefore(set));
    final art = ref.watch(settingsProvider.select((s) => s.mosqueArt));
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .6, 1],
          colors: near(rise) || near(set)
              ? const [Color(0xFF1D3357), Color(0xFF8A5A78), Color(0xFFF0A868)]
              : day
                  ? const [Color(0xFF1C5F80), Color(0xFF5FA0AE), Color(0xFFEBC48C)]
                  : const [Color(0xFF040E1E), Color(0xFF0C2440), Color(0xFF1D4560)],
        ),
      ),
      child: Stack(fit: StackFit.expand, children: [
        Positioned(
            right: -6, bottom: -5, height: 161, child: Image.asset(day ? art.day : art.night)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              stops: [0, .48, .74],
              colors: [Color(0xB8041C28), Color(0x8C041C28), Color(0x00041C28)],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
          child: Row(children: [
            Expanded(flex: 56, child: child),
            const Spacer(flex: 44),
          ]),
        ),
      ]),
    );
  }
}

class _Ring extends CustomPainter {
  const _Ring(this.look, this.done);

  final LiveLook look;
  final double done;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCircle(
        center: size.center(Offset.zero), radius: size.shortestSide / 2 - 3.5);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round
      ..color = look.line;
    canvas.drawOval(box, p);
    canvas.drawArc(box, -math.pi / 2, math.max(.03, 2 * math.pi * done), false,
        p..color = look.accent);
  }

  @override
  bool shouldRepaint(_Ring old) => old.done != done || old.look != look;
}

/// The way of the sun with the prayers on it.
class _Arc extends CustomPainter {
  const _Arc(this.look, this.day, this.next, this.now);

  final LiveLook look;
  final List<PrayerEntry> day;
  final NextPrayerInfo? next;
  final DateTime now;

  @override
  void paint(Canvas canvas, Size size) {
    if (day.length < 6) return;
    final first = day.first.time;
    final span = math.max(1, day.last.time.difference(first).inSeconds);
    double t(DateTime at) => at.difference(first).inSeconds / span;
    Offset on(double t) => Offset(14 + (size.width - 28) * t,
        size.height - 9 - (size.height - 24) * math.sin(math.pi * t));
    final line = Path()..moveTo(on(0).dx, on(0).dy);
    for (var i = 1; i <= 60; i++) {
      line.lineTo(on(i / 60).dx, on(i / 60).dy);
    }
    canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = look.line);
    final today = next != null && !next!.isTomorrow;
    for (final e in day) {
      if (e.id == PrayerId.sunrise) continue;
      final coming = e.id == next?.entry.id;
      final at = on(t(e.time));
      final p = Paint()..color = coming || (today && e.time.isBefore(now)) ? look.accent : look.muted;
      canvas.drawCircle(at, coming ? 6.5 : 4.5, p);
      if (coming) {
        canvas.drawCircle(
            at,
            10,
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5);
      }
    }
    final at = t(now);
    if (today && at >= 0 && at <= 1) {
      final sun = !now.isBefore(day[1].time) && now.isBefore(day[4].time);
      final c = sun ? const Color(0xFFF5B942) : const Color(0xFFB9C9D6);
      canvas.drawCircle(on(at), 14, Paint()..color = c.withValues(alpha: .28));
      canvas.drawCircle(on(at), 8, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_Arc old) => old.now != now || old.look != look || old.next != next;
}

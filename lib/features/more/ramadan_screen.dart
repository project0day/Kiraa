import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/azkar_provider.dart';
import '../../core/providers/extras_provider.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/hijri_date.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/ornaments.dart';
import 'package:intl/intl.dart' show DateFormat;

/// The countdown to suhoor or iftar and the calendar of the fast.
class RamadanScreen extends ConsumerWidget {
  const RamadanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;
    final lang = s.localeName;
    final prayer = ref.watch(prayerProvider);
    final settings = ref.watch(settingsProvider);
    final extras = ref.watch(extrasProvider);
    final dua = ref.watch(azkarProvider).valueOrNull?.texts['iftar'];
    final loc = prayer.location;
    final now = prayer.locationNow ?? DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final (year, start, length) = HijriDate.ramadan(today);
    final running = today.difference(start).inDays + 1; // 1 is the first day

    List<PrayerEntry> times(DateTime day) => ref.read(prayerServiceProvider).timesForDate(
          loc: loc!,
          method: settings.effectiveMethod,
          hanafiAsr: settings.hanafiAsr,
          offsets: settings.offsets,
          dateInLocTz: day,
        );
    DateTime at(DateTime day, PrayerId id) => times(day)[id.index].time;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.ramadanTitle),
      body: loc == null
          ? Center(child: Text(s.errorCalcBody, style: AppStyles.muted(context, 14)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.xxxl),
              children: [
                OrnateFrame(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
                  child: Column(children: [
                    const GoldCalligraphy('رمضان كريم', size: 40),
                    const SizedBox(height: 6),
                    Text('$year', style: AppStyles.muted(context, 13)),
                    const SizedBox(height: 12),
                    const OrnamentDivider(),
                    const SizedBox(height: 16),
                    if (running < 1) ...[
                      Text(s.ramadanDays, style: AppStyles.muted(context, 14)),
                      const SizedBox(height: 4),
                      Text('${1 - running}', style: AppStyles.display(context, 58)),
                      Text(
                          '${DateFormat('d MMMM', lang).format(start)} – '
                          '${DateFormat('d MMMM y', lang).format(start.add(Duration(days: length - 1)))}',
                          style: AppStyles.gold(context, 14)),
                    ] else ...[
                      Text(s.ramadanDayN(running), style: AppStyles.gold(context, 15)),
                      const SizedBox(height: 10),
                      _Countdown(
                        targets: [
                          (at(today, PrayerId.fajr), s.ramadanToSuhoor),
                          (at(today, PrayerId.maghrib), s.ramadanToIftar),
                          if (running < length)
                            (at(today.add(const Duration(days: 1)), PrayerId.fajr), s.ramadanToSuhoor),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(children: [
                      for (final (label, id) in [
                        (s.suhoorLabel, PrayerId.fajr),
                        (s.iftarLabel, PrayerId.maghrib),
                      ])
                        Expanded(
                          child: Column(children: [
                            Text(label, style: AppStyles.muted(context, 12.5)),
                            const SizedBox(height: 3),
                            Text(formatHm(at(running < 1 ? start : today, id)),
                                style: AppStyles.display(context, 24)),
                          ]),
                        ),
                    ]),
                  ]),
                ),
                if (dua != null) ...[
                  const SizedBox(height: AppInsets.xl),
                  SectionLabel(s.iftarDua),
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppInsets.l),
                    child: DuaView(dua: dua),
                  ),
                ],
                const SizedBox(height: AppInsets.xl),
                SectionLabel(s.ramadanCalendar),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: Column(children: [
                    _Line(['', '', s.suhoorLabel, s.iftarLabel], head: true),
                    for (var i = 0; i < length; i++)
                      () {
                        final day = start.add(Duration(days: i));
                        final t = times(day);
                        return _Line([
                          '${i + 1}',
                          DateFormat('EEE, d MMM', lang).format(day),
                          formatHm(t[PrayerId.fajr.index].time),
                          formatHm(t[PrayerId.maghrib.index].time),
                        ], today: i + 1 == running, past: i + 1 < running);
                      }(),
                  ]),
                ),
                const SizedBox(height: AppInsets.xl),
                SectionLabel(s.hijriShift),
                SurfaceCard(
                  padding: const EdgeInsets.all(AppInsets.l),
                  child: Row(children: [
                    Expanded(
                      child: Text(s.hijriShiftDesc, style: AppStyles.muted(context, 13, h: 1.4)),
                    ),
                    const SizedBox(width: 8),
                    for (final step in [-1, 1]) ...[
                      if (step == 1)
                        SizedBox(
                          width: 36,
                          child: Text(
                              extras.hijri > 0 ? '+${extras.hijri}' : '${extras.hijri}',
                              textAlign: TextAlign.center,
                              style: AppStyles.display(context, 20)),
                        ),
                      IconButton(
                        onPressed: (extras.hijri + step).abs() > 2
                            ? null
                            : () => ref
                                .read(extrasProvider.notifier)
                                .set(extras.copyWith(hijri: extras.hijri + step)),
                        icon: KiraIcon(step < 0 ? KiraIcons.minus : KiraIcons.plus,
                            size: 22, color: kira.accentGold),
                      ),
                    ],
                  ]),
                ),
              ],
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.cells, {this.head = false, this.today = false, this.past = false});
  final List<String> cells;
  final bool head;
  final bool today;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    TextStyle style(bool strong) => head || past
        ? AppStyles.muted(context, head ? 11.5 : 13.5)
        : AppStyles.body(context, 13.5,
                w: strong || today ? FontWeight.w700 : FontWeight.w500,
                color: today ? kira.accentGold : null)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: today
          ? BoxDecoration(
              color: kira.accentGold.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(AppRadius.s))
          : null,
      child: Row(children: [
        SizedBox(width: 28, child: Text(cells[0], style: style(false))),
        Expanded(flex: 4, child: Text(cells[1], maxLines: 1, style: style(false))),
        for (final c in cells.skip(2))
          Expanded(flex: 3, child: Text(c, textAlign: TextAlign.end, style: style(true))),
      ]),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.targets});
  final List<(DateTime, String)> targets;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _second;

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

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final next = widget.targets.where((t) => t.$1.isAfter(now)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final left = next.$1.difference(now).inSeconds;
    String two(int n) => n.toString().padLeft(2, '0');
    return Column(children: [
      Text(next.$2, style: AppStyles.muted(context, 14)),
      const SizedBox(height: 4),
      FittedBox(
        child: Text('${left ~/ 3600}:${two(left ~/ 60 % 60)}:${two(left % 60)}',
            style: AppStyles.display(context, 52)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
      ),
    ]);
  }
}

/// A dua: Arabic, transcription, translation, source.
class DuaView extends StatelessWidget {
  const DuaView({super.key, required this.dua});
  final DuaText dua;

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context).localeName;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(dua.arabic,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: AppStyles.arabic(context, 24)),
      const SizedBox(height: 8),
      if (lang != 'ar') ...[
        Text(dua.sound(lang),
            textAlign: TextAlign.center,
            style: AppStyles.gold(context, 14, w: FontWeight.w500, h: 1.45)),
        const SizedBox(height: 8),
        Text(dua.meaning(lang),
            textAlign: TextAlign.center, style: AppStyles.body(context, 14, h: 1.5)),
      ],
      if (dua.source.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(dua.source, textAlign: TextAlign.center, style: AppStyles.muted(context, 11.5)),
      ],
    ]);
  }
}

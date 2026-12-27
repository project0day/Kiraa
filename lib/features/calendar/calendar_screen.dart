import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/extras_provider.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/hijri_date.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

String _eventName(S s, HijriEvent e) => switch (e) {
      HijriEvent.newYear => s.eventNewYear,
      HijriEvent.ashura => s.eventAshura,
      HijriEvent.ramadan => s.eventRamadan,
      HijriEvent.eidFitr => s.eventEidFitr,
      HijriEvent.arafah => s.eventArafah,
      HijriEvent.eidAdha => s.eventEidAdha,
    };

String _capital(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

/// The prayer times of every day from this month to the same month next
/// year, and the important dates of the Hijri calendar in that time.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  /// This month and the twelve after it.
  static const int months = 13;

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  PageController _pages = PageController();
  int _month = 0;
  bool _dates = false;

  /// The day that the month shown first scrolls to; null is today.
  DateTime? _target;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int month) => _pages.animateToPage(month,
      duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);

  /// From the list of dates to the month of one of them.
  void _open(int month, [DateTime? day]) {
    _pages.dispose();
    setState(() {
      _target = day;
      _pages = PageController(initialPage: month);
      _month = month;
      _dates = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    ref.watch(extrasProvider.select((x) => x.hijri));
    final loc = ref.watch(prayerProvider.select((p) => p.location));
    final today = ref.watch(prayerProvider.select((p) {
      final now = p.locationNow ?? DateTime.now();
      return DateTime.utc(now.year, now.month, now.day);
    }));

    return KiraScaffold(
      appBar: KiraAppBar(title: s.calendarTitle),
      body: loc == null
          ? Center(child: Text(s.errorCalcBody, style: AppStyles.muted(context, 14)))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppInsets.l, AppInsets.s, AppInsets.l, 0),
                child: Row(children: [
                  for (final (i, label) in [s.calendarTimes, s.calendarDates].indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _Tab(
                        label: label,
                        selected: _dates == (i == 1),
                        onTap: () {
                          if (_dates == (i == 1)) return;
                          i == 0 ? _open(_month) : setState(() => _dates = true);
                        },
                      ),
                    ),
                  ],
                ]),
              ),
              if (_dates)
                Expanded(
                  child: _Dates(
                    today: today,
                    onOpen: (day) =>
                        _open((day.year - today.year) * 12 + day.month - today.month, day),
                  ),
                )
              else ...[
                _MonthBar(
                  month: DateTime.utc(today.year, today.month + _month),
                  onBack: _month == 0 ? null : () => _go(_month - 1),
                  onNext: _month == CalendarScreen.months - 1 ? null : () => _go(_month + 1),
                ),
                const _Head(),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: CalendarScreen.months,
                    onPageChanged: (i) => setState(() => _month = i),
                    itemBuilder: (_, i) => _Month(
                      key: ValueKey(i),
                      first: DateTime.utc(today.year, today.month + i),
                      today: today,
                      focus: _target ?? today,
                      location: loc,
                    ),
                  ),
                ),
              ],
            ]),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: kira.accentGold.withValues(alpha: selected ? .2 : 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.m),
          side: BorderSide(color: kira.accentGold.withValues(alpha: selected ? .6 : .25)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: AppStyles.body(context, 14,
                      w: selected ? FontWeight.w700 : FontWeight.w500)),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.month, required this.onBack, required this.onNext});
  final DateTime month;
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final gold = context.kira.accentGold;
    final names = HijriDate.monthNames(s.localeName);
    final a = HijriDate.fromGregorian(month);
    final b = HijriDate.fromGregorian(DateTime.utc(month.year, month.month + 1, 0));
    final hijri = a.year == b.year
        ? '${names[a.month - 1]} – ${names[b.month - 1]} ${b.year}'
        : '${names[a.month - 1]} ${a.year} – ${names[b.month - 1]} ${b.year}';

    Widget arrow(String icon, String tip, VoidCallback? onTap) => IconButton(
          onPressed: onTap,
          tooltip: tip,
          icon: KiraIcon(icon, size: 18, color: gold.withValues(alpha: onTap == null ? .3 : 1)),
        );

    final tips = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppInsets.s, AppInsets.m, AppInsets.s, AppInsets.s),
      child: Row(children: [
        arrow(KiraIcons.back, tips.previousMonthTooltip, onBack),
        Expanded(
          child: Column(children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(_capital(DateFormat('LLLL y', s.localeName).format(month)),
                  style: AppStyles.display(context, 23)),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(hijri, style: AppStyles.gold(context, 12.5)),
            ),
          ]),
        ),
        arrow(KiraIcons.next, tips.nextMonthTooltip, onNext),
      ]),
    );
  }
}

/// Width of the date; the six times share the rest.
const double _dateWidth = 54;
const EdgeInsets _rowPadding = EdgeInsets.symmetric(horizontal: 8);
const double _side = 12;

class _Head extends StatelessWidget {
  const _Head();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final size = MediaQuery.sizeOf(context).width < 360 ? 9.0 : 11.5;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_side, 4, _side, 6),
      child: Padding(
        padding: _rowPadding,
        child: Row(children: [
          const SizedBox(width: _dateWidth),
          for (final id in PrayerId.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(prayerName(s, id),
                      style: AppStyles.muted(context, size, w: FontWeight.w600)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Month extends ConsumerStatefulWidget {
  const _Month({super.key, required this.first, required this.today, required this.focus, required this.location});
  final DateTime first;
  final DateTime today;

  /// Brought into view if it is in this month.
  final DateTime focus;
  final LocationData location;

  @override
  ConsumerState<_Month> createState() => _MonthState();
}

class _MonthState extends ConsumerState<_Month> {
  static const double _rowHeight = 46;
  final _focusKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _focusKey.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: .2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final settings = ref.watch(settingsProvider);
    final count = DateTime.utc(widget.first.year, widget.first.month + 1, 0).day;
    final last = DateTime.utc(widget.first.year, widget.first.month, count);
    final days = ref.read(prayerServiceProvider).timesForDays(
          loc: widget.location,
          method: settings.effectiveMethod,
          hanafiAsr: settings.hanafiAsr,
          offsets: settings.offsets,
          firstDay: widget.first,
          count: count,
        );
    final events = {for (final (day, e) in HijriDate.events(widget.first, last)) day.day: e};
    final weekday = DateFormat('EEE', s.localeName);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(_side, 0, _side, context.listBottom),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(children: [
          for (var i = 0; i < count; i++)
            () {
              final day = DateTime.utc(widget.first.year, widget.first.month, i + 1);
              final hijri = HijriDate.fromGregorian(day);
              final event = events[i + 1];
              final isToday = day == widget.today;
              final past = day.isBefore(widget.today);
              final friday = day.weekday == DateTime.friday;
              // The first day of a Hijri month names it.
              final note = [
                if (hijri.day == 1) hijri.label(s.localeName),
                if (event != null) _eventName(s, event),
              ].join(' · ');
              final color = isToday ? kira.accentGold : null;
              return InkWell(
                key: day == widget.focus ? _focusKey : null,
                onTap: () => _showDay(context, day, hijri, event, days[i]),
                child: Container(
                  constraints: const BoxConstraints(minHeight: _rowHeight),
                  padding: _rowPadding,
                  decoration: isToday || event != null
                      ? BoxDecoration(
                          color: kira.accentGold.withValues(alpha: isToday ? .18 : .08))
                      : null,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(note, style: AppStyles.gold(context, 11.5)),
                        ),
                      SizedBox(
                        height: note.isEmpty ? _rowHeight : 38,
                        child: Row(children: [
                          SizedBox(
                            width: _dateWidth,
                            child: Row(children: [
                                SizedBox(
                                  width: 24,
                                  child: Text('${i + 1}',
                                      style: past
                                          ? AppStyles.muted(context, 16)
                                          : AppStyles.body(context, 16,
                                              w: FontWeight.w700, color: color)),
                                ),
                                Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(weekday.format(day),
                                        style: friday && !past
                                            ? AppStyles.gold(context, 10.5, w: FontWeight.w700)
                                            : AppStyles.muted(context, 10.5)),
                                    Text('${hijri.day}', style: AppStyles.muted(context, 10.5)),
                                  ],
                                ))),
                              ]),
                          ),
                          for (final e in days[i])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    formatHm(e.time),
                                    style: (past || !e.id.isPrayer
                                            ? AppStyles.muted(context, 13.5)
                                            : AppStyles.body(context, 13.5,
                                                w: isToday ? FontWeight.w700 : FontWeight.w500,
                                                color: color))
                                        .copyWith(
                                            fontFeatures: const [FontFeature.tabularFigures()]),
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ],
                  ),
                ),
              );
            }(),
        ]),
      ),
    );
  }

  Future<void> _showDay(BuildContext context, DateTime day, HijriDate hijri, HijriEvent? event,
      List<PrayerEntry> times) {
    final s = S.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppInsets.xxl, 0, AppInsets.xxl, AppInsets.l),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_capital(DateFormat('EEEE, d MMMM y', s.localeName).format(day)),
                textAlign: TextAlign.center, style: AppStyles.display(sheet, 21)),
            const SizedBox(height: 4),
            Text(hijri.label(s.localeName),
                textAlign: TextAlign.center, style: AppStyles.gold(sheet, 14)),
            if (event != null) ...[
              const SizedBox(height: 4),
              Text(_eventName(s, event),
                  textAlign: TextAlign.center,
                  style: AppStyles.body(sheet, 15, w: FontWeight.w700)),
            ],
            const SizedBox(height: AppInsets.m),
            const OrnamentDivider(),
            const SizedBox(height: AppInsets.s),
            for (final e in times)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  IconTile(prayerIcon(e.id), size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(prayerNameOn(s, e.id, day),
                        style: e.id.isPrayer
                            ? AppStyles.body(sheet, 15.5, w: FontWeight.w600)
                            : AppStyles.muted(sheet, 15.5)),
                  ),
                  Text(formatHm(e.time),
                      style: AppStyles.body(sheet, 17, w: FontWeight.w700).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Dates extends StatelessWidget {
  const _Dates({required this.today, required this.onOpen});
  final DateTime today;
  final ValueChanged<DateTime> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final events = HijriDate.events(
        today, DateTime.utc(today.year, today.month + CalendarScreen.months, 0));
    final format = DateFormat('EEE, d MMMM y', s.localeName);
    return ListView(
      padding: EdgeInsets.fromLTRB(AppInsets.l, AppInsets.l, AppInsets.l, context.listBottom),
      children: [
        for (final (day, event) in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SurfaceCard(
              onTap: () => onOpen(day),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(children: [
                IconTile(
                    switch (event) {
                      HijriEvent.ramadan => KiraIcons.moon,
                      HijriEvent.eidFitr || HijriEvent.eidAdha => KiraIcons.star,
                      HijriEvent.arafah => KiraIcons.mosque,
                      _ => KiraIcons.calendar,
                    },
                    size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_eventName(s, event),
                        style: AppStyles.body(context, 15, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(_capital(format.format(day)), style: AppStyles.muted(context, 13)),
                    const SizedBox(height: 2),
                    Text(HijriDate.fromGregorian(day).label(s.localeName),
                        style: AppStyles.muted(context, 12)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text(
                    switch (day.difference(today).inDays) {
                      0 => s.today,
                      1 => s.tomorrow,
                      final days => s.calendarIn(days),
                    },
                    style: AppStyles.gold(context, 12.5)),
              ]),
            ),
          ),
        const SizedBox(height: AppInsets.s),
        Text(s.calendarNote, style: AppStyles.muted(context, 12.5, h: 1.5)),
      ],
    );
  }
}

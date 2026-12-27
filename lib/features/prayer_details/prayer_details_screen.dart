import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/app_theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Full prayer schedule: today's 6 slots + tomorrow's Fajr, method/madhab
/// info, location & timezone. Opened from Home — with a themed Back button.
class PrayerDetailsScreen extends ConsumerWidget {
  const PrayerDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final prayer = ref.watch(prayerProvider);
    final settings = ref.watch(settingsProvider);
    final locale = Localizations.localeOf(context);

    if (prayer.error != null) {
      return KiraScaffold(
        appBar: KiraAppBar(title: s.scheduleTitle),
        body: ErrorPanel(
          title: s.errorGenericTitle,
          body: s.errorCalcBody,
          retryLabel: s.retry,
          onRetry: () => ref.read(prayerProvider.notifier).refresh(),
        ),
      );
    }

    final loc = prayer.location;
    if (loc == null || prayer.today.isEmpty) {
      return KiraScaffold(
        appBar: KiraAppBar(title: s.scheduleTitle),
        body: Center(child: Text(s.errorCalcBody, style: AppStyles.muted(context, 14))),
      );
    }

    final dateFmt = DateFormat('EEEE d MMMM y', s.localeName);
    final tomorrowFajr = prayer.tomorrow.where((e) => e.id == PrayerId.fajr).firstOrNull;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.scheduleTitle, actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 11),
          child: RoundIconButton(
            icon: KiraIcons.calendar,
            tooltip: s.calendarTitle,
            onTap: () => context.push('/calendar'),
          ),
        ),
      ]),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.l, AppInsets.xxl, context.listBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SurfaceCard(
              child: Column(
                children: [
                  Text(dateFmt.format(prayer.locationNow ?? DateTime.now()),
                      style: AppStyles.gold(context, 12, w: FontWeight.w700).copyWith(letterSpacing: 1.4)),
                  const SizedBox(height: AppInsets.s),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KiraIcon(KiraIcons.pin, size: 18, color: kira.accentGold),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(loc.labelFor(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.body(context, 16, w: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const OrnamentDivider(),
                  const SizedBox(height: 8),
                  Text(
                    '${loc.lat.toStringAsFixed(3)}°, ${loc.lng.toStringAsFixed(3)}° · ${loc.tzName}',
                    style: AppStyles.muted(context, 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppInsets.xl),

            // ── Today's slots ────────────────────────────────────────
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: AppInsets.m),
              child: Column(
                children: [
                  for (var i = 0; i < prayer.today.length; i++) ...[
                    _ScheduleRow(
                      icon: prayerIcon(prayer.today[i].id),
                      name: prayerNameOn(s, prayer.today[i].id, prayer.today[i].time),
                      time: formatHm(prayer.today[i].time),
                      isNext: prayer.next?.entry.id == prayer.today[i].id && !prayer.next!.isTomorrow,
                      arabic: prayerNameArabic(prayer.today[i].id),
                      isSunrise: prayer.today[i].id == PrayerId.sunrise,
                    ),
                    if (i < prayer.today.length - 1)
                      Divider(indent: 70, endIndent: 20, color: scheme.outlineVariant),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppInsets.m),
            Text(s.sunriseNote, style: AppStyles.muted(context, 12, h: 1.5)),
            const SizedBox(height: AppInsets.xl),

            // ── Tomorrow's Fajr ───────────────────────────────────────
            if (tomorrowFajr != null) ...[
              SectionLabel(s.tomorrow),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: AppInsets.l, vertical: AppInsets.s),
                child: _ScheduleRow(
                  icon: prayerIcon(PrayerId.fajr),
                  name: prayerName(s, PrayerId.fajr),
                  arabic: prayerNameArabic(PrayerId.fajr),
                  time: formatHm(tomorrowFajr.time),
                  isNext: prayer.next?.entry.id == PrayerId.fajr && prayer.next!.isTomorrow,
                  isSunrise: false,
                ),
              ),
              const SizedBox(height: AppInsets.xl),
            ],

            // ── Calculation info ──────────────────────────────────────
            SectionLabel(s.scheduleMethod),
            _InfoRow(label: s.scheduleMethod, value: methodName(s, settings.effectiveMethod)),
            _InfoRow(
                label: s.scheduleAsr,
                value: settings.hanafiAsr ? s.madhabHanafi : s.madhabStandard),
            _InfoRow(label: s.scheduleTimezone, value: loc.tzName),
            if (settings.offsets.isNotEmpty)
              _InfoRow(label: s.adjustLabel, value: s.adjustActive),
          ],
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.icon,
    required this.arabic,
    required this.name,
    required this.time,
    required this.isNext,
    required this.isSunrise,
  });

  final String icon;
  final String arabic;
  final String name;
  final String time;
  final bool isNext;
  final bool isSunrise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppInsets.s, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: AppInsets.m, vertical: AppInsets.s + 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.m),
        gradient: isNext
            ? LinearGradient(colors: [
                kira.accentGold.withValues(alpha: 0.26),
                kira.accentGold.withValues(alpha: 0.08),
              ])
            : null,
        border: isNext
            ? Border.all(color: kira.accentGold.withValues(alpha: 0.5), width: 0.9)
            : null,
      ),
      child: Row(
        children: [
          IconTile(icon, size: 38),
          const SizedBox(width: AppInsets.m),
          Expanded(
            child: Text(
              name,
              style: AppStyles.body(
                context,
                15,
                w: isNext ? FontWeight.w700 : FontWeight.w500,
                color: isNext ? kira.onSelectedContainer : scheme.onSurface,
              ),
            ),
          ),
          Text(
            arabic,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppTheme.calligraphyFont,
              fontSize: 20,
              height: 1.4,
              color: kira.accentGold.withValues(alpha: isNext ? 1 : 0.75),
            ),
          ),
          const SizedBox(width: AppInsets.l),
          Text(
            time,
            style: AppStyles.body(
              context,
              17,
              w: FontWeight.w700,
              color: isNext ? kira.onSelectedContainer : scheme.onSurface,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppInsets.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppStyles.muted(context, 13)),
          ),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.end,
                style: AppStyles.body(context, 13, w: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

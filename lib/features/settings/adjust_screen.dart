import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/labels.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Per-slot correction in minutes, to match the timetable of the local
/// mosque. Applies to the schedule, the reminders and the widgets.
class AdjustScreen extends ConsumerWidget {
  const AdjustScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final offsets = ref.watch(settingsProvider.select((st) => st.offsets));
    final today = ref.watch(prayerProvider).today;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.adjustLabel),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppInsets.xl, AppInsets.m, AppInsets.xl, AppInsets.xxxl),
        children: [
          Text(s.adjustDesc,
              textAlign: TextAlign.center, style: AppStyles.muted(context, 14, h: 1.5)),
          const SizedBox(height: AppInsets.xl),
          for (final e in today)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AdjustRow(entry: e, minutes: offsets[e.id] ?? 0),
            ),
        ],
      ),
    );
  }
}

class _AdjustRow extends ConsumerWidget {
  const _AdjustRow({required this.entry, required this.minutes});

  final PrayerEntry entry;
  final int minutes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final kira = context.kira;

    void change(int by) {
      HapticFeedback.selectionClick();
      ref.read(settingsProvider.notifier).setOffset(entry.id, minutes + by);
    }

    return SurfaceCard(
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          IconTile(prayerIcon(entry.id)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prayerName(s, entry.id),
                    style: AppStyles.body(context, 15, w: FontWeight.w600)),
                Text(formatHm(entry.time), style: AppStyles.muted(context, 13)),
              ],
            ),
          ),
          RoundIconButton(
              icon: KiraIcons.minus, iconSize: 16, tooltip: '−1', onTap: () => change(-1)),
          SizedBox(
            width: 48,
            child: Text(
              minutes > 0 ? '+$minutes' : '$minutes',
              textAlign: TextAlign.center,
              style: AppStyles.body(context, 17,
                  w: FontWeight.w700, color: minutes == 0 ? null : kira.accentGold),
            ),
          ),
          RoundIconButton(
              icon: KiraIcons.plus, iconSize: 16, tooltip: '+1', onTap: () => change(1)),
        ],
      ),
    );
  }
}

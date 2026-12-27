import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/azkar_provider.dart';
import '../../core/providers/prayer_providers.dart';
import '../../shared/widgets/ornaments.dart';

/// The 99 names of Allah, with one of them for the day.
class NamesScreen extends ConsumerWidget {
  const NamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final lang = s.localeName;
    final names = ref.watch(namesProvider).valueOrNull ?? const <DivineName>[];
    final now = ref.watch(prayerProvider.select((p) => p.locationNow)) ?? DateTime.now();
    final today = nameOfTheDay(now);
    return KiraScaffold(
      appBar: KiraAppBar(title: s.namesTitle),
      body: names.isEmpty
          ? null
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                  AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.xxxl),
              itemCount: names.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  final n = names[today];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppInsets.xl),
                    child: OrnateFrame(
                      child: Column(children: [
                        Text(s.nameOfDay, style: AppStyles.muted(context, 13)),
                        const SizedBox(height: 10),
                        GoldCalligraphy(n.arabic, size: 52),
                        const SizedBox(height: 10),
                        if (lang != 'ar') Text(n.sound(lang),
                            textAlign: TextAlign.center, style: AppStyles.display(context, 22)),
                        const SizedBox(height: 4),
                        if (lang != 'ar') Text(n.meaning(lang),
                            textAlign: TextAlign.center,
                            style: AppStyles.muted(context, 15, h: 1.4)),
                      ]),
                    ),
                  );
                }
                final n = names[i - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [
                      StarMedallion(
                        size: 42,
                        filled: i - 1 == today,
                        child: Text('$i',
                            style: AppStyles.body(context, 12,
                                w: FontWeight.w700,
                                color: i - 1 == today
                                    ? Theme.of(context).colorScheme.surface
                                    : context.kira.accentGold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(n.sound(lang), style: AppStyles.body(context, 15, w: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(n.meaning(lang), style: AppStyles.muted(context, 13, h: 1.35)),
                        ]),
                      ),
                      const SizedBox(width: 10),
                      GoldCalligraphy(n.arabic, size: 27),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}

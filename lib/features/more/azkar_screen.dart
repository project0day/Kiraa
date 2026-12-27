import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../core/providers/azkar_provider.dart';
import '../../core/providers/quran_providers.dart';
import '../../shared/widgets/ayah.dart';
import 'ramadan_screen.dart' show DuaView;
import 'package:flutter/services.dart';

/// Morning, evening, after the prayer, before sleep: a tap on a card counts.
class AzkarScreen extends ConsumerStatefulWidget {
  const AzkarScreen({super.key, required this.initial});
  final String initial;

  @override
  ConsumerState<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends ConsumerState<AzkarScreen> {
  /// What was already said, until the app is closed or the day ends.
  static final _said = <String, Map<int, int>>{};

  late var _set =
      const ['morning', 'evening', 'prayer', 'sleep'].contains(widget.initial) ? widget.initial : 'morning';
  final _scroll = ScrollController();

  Map<int, int> get _counts {
    final now = DateTime.now();
    return _said['$_set ${now.year}-${now.month}-${now.day}'] ??= {};
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _count(int i, int times) {
    final n = _counts[i] ?? 0;
    if (n >= times) return;
    setState(() => _counts[i] = n + 1);
    n + 1 == times ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final steps = ref.watch(azkarProvider).valueOrNull?.sets[_set] ?? const <AzkarStep>[];
    final surahs = ref.watch(surahsProvider).valueOrNull;
    final counts = _counts;
    final done = [
      for (final (i, step) in steps.indexed)
        if ((counts[i] ?? 0) >= step.times) i,
    ].length;
    return KiraScaffold(
      appBar: KiraAppBar(title: s.azkarTitle),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.s, AppInsets.xxl, AppInsets.m),
          child: ChoiceBar<String>(
            values: {
              'morning': s.azkarMorning,
              'evening': s.azkarEvening,
              'prayer': s.azkarPrayer,
              'sleep': s.azkarSleep,
            },
            selected: _set,
            onChanged: (v) {
              setState(() => _set = v);
              if (_scroll.hasClients) _scroll.jumpTo(0);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: steps.isEmpty ? 0 : done / steps.length,
              minHeight: 5,
              color: kira.accentGold,
              backgroundColor: kira.accentGold.withValues(alpha: .16),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(
                AppInsets.xxl, AppInsets.l, AppInsets.xxl, AppInsets.xxxl),
            children: [
              for (final (i, step) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppInsets.m),
                  child: _card(context, i, step, surahs, counts[i] ?? 0),
                ),
              if (steps.isNotEmpty && done == steps.length) ...[
                const SizedBox(height: AppInsets.m),
                Text(s.azkarDone,
                    textAlign: TextAlign.center, style: AppStyles.display(context, 19)),
              ],
              if (done > 0) ...[
                const SizedBox(height: AppInsets.l),
                TextButton(
                  onPressed: () {
                    setState(counts.clear);
                    _scroll.jumpTo(0);
                  },
                  child: Text(s.azkarAgain, style: AppStyles.gold(context, 14)),
                ),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  Widget _card(BuildContext context, int i, AzkarStep step, List<Surah>? surahs, int said) {
    final kira = context.kira;
    final done = said >= step.times;
    final verses = step.verses;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: done ? .5 : 1,
      child: SurfaceCard(
        onTap: () => _count(i, step.times),
        padding: const EdgeInsets.fromLTRB(AppInsets.l, AppInsets.l, AppInsets.l, AppInsets.m),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (step.dua case final dua?) DuaView(dua: dua),
          if (verses != null && surahs != null) ...[
            for (var v = verses.$2; v <= verses.$3; v++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AyahText(
                    surah: surahs[verses.$1 - 1], verse: v, size: 24, centered: true),
              ),
            Text(
                '${surahs[verses.$1 - 1].title(S.of(context).localeName)} · ${verses.$1}:${verses.$2}'
                '${verses.$3 > verses.$2 ? '–${verses.$3}' : ''}',
                textAlign: TextAlign.center,
                style: AppStyles.muted(context, 11.5)),
          ],
          const SizedBox(height: AppInsets.m),
          Center(
            child: Container(
              constraints: const BoxConstraints(minWidth: 92),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: kira.accentGold.withValues(alpha: .14),
              ),
              child: done
                  ? KiraIcon(KiraIcons.check, size: 20, color: kira.success)
                  : Text('$said / ${step.times}',
                      textAlign: TextAlign.center,
                      style: AppStyles.gold(context, 15, w: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}

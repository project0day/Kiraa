import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/assets.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../shared/widgets/ayah.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Full-screen verse: premium photography, Amiri calligraphy, reference,
/// deterministic "another verse" rotation.
class QuoteScreen extends ConsumerStatefulWidget {
  const QuoteScreen({super.key});

  @override
  ConsumerState<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends ConsumerState<QuoteScreen> {
  int _rotation = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final surahs = ref.watch(surahsProvider);
    final lang = ref.watch(quranLocaleProvider);
    // The verse-of-the-day follows the location's calendar date, consistent
    // with Home (and testable with a fixed clock).
    final locNow = ref.watch(prayerProvider).locationNow ?? DateTime.now();

    return KiraScaffold(
      appBar: KiraAppBar(title: s.quoteTitle),
      // The screen paints its own full-screen photo from y = 0 — one
      // continuous image behind the transparent app bar (no color shift).
      fullBleed: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              AppAssets.quoteBg,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  DecoratedBox(decoration: BoxDecoration(color: scheme.surface)),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.18, 0.8],
                  colors: [
                    kira.bottomScrim.withValues(alpha: 0.55),
                    kira.bottomScrim.withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
          ),
          surahs.when(
            loading: () => Center(child: CircularProgressIndicator(color: kira.accentGold)),
            error: (e, _) => ErrorPanel(
              title: s.errorGenericTitle,
              body: e.toString(),
              retryLabel: s.retry,
              onRetry: () => ref.invalidate(surahsProvider),
            ),
            data: (list) {
              final (surahN, verseN) = _pick(list, _rotation, locNow);
              final su = list[surahN - 1];

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Basmala(width: 210),
                      const SizedBox(height: AppInsets.xl),
                      // Long verses scroll instead of overflowing.
                      Flexible(
                        child: SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: OrnateFrame(
                            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                            child: SingleChildScrollView(
                              child: SizedBox(
                                width: double.infinity,
                                child: AyahText(
                                    surah: su, verse: verseN, size: 27, centered: true),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppInsets.xxl),
                      Text(
                        '${su.nameTranslit} · ${su.meaning(lang)} · ${s.verseLabel(verseN)}',
                        textAlign: TextAlign.center,
                        style: AppStyles.goldOverlay(context, 13.5, w: FontWeight.w600),
                      ),
                      const SizedBox(height: AppInsets.xxxl),
                      GoldButton(
                        label: s.quoteRefresh,
                        icon: KiraIcons.refresh,
                        onTap: () => setState(() => _rotation++),
                      ),
                      const SizedBox(height: AppInsets.xxl),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Deterministic per-day verse + manual rotation offset.
  (int, int) _pick(List<Surah> list, int rotation, DateTime now) {
    final base = verseOfTheDay(list, now);
    if (rotation == 0) return base;
    var total = 0;
    for (final su in list) {
      total += su.verseCount;
    }
    var idx = 0;
    for (var i = 0; i < base.$1 - 1; i++) {
      idx += list[i].verseCount;
    }
    idx += base.$2 - 1;
    idx = (idx + rotation * 37) % total;
    var acc = 0;
    for (final su in list) {
      if (acc + su.verseCount > idx) {
        return (su.number, idx - acc + 1);
      }
      acc += su.verseCount;
    }
    return (1, 1);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/app_theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Quran tab: all 114 surahs, search, continue-reading entry point.
class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final surahs = ref.watch(surahsProvider);
    final settings = ref.watch(settingsProvider);
    final lang = ref.watch(quranLocaleProvider);

    return KiraScaffold(
      appBar: KiraAppBar(title: s.quranTitle, showBack: false, actions: [
        IconButton(
          tooltip: s.downloadsTitle,
          icon: KiraIcon(KiraIcons.download, size: 23, color: kira.accentGold),
          onPressed: () => context.push('/downloads'),
        ),
      ]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppInsets.xxl, AppInsets.m, AppInsets.xxl, AppInsets.s),
            child: TextField(
              decoration: InputDecoration(
                hintText: s.quranSearchHint,
                prefixIcon: const KiraIcon(KiraIcons.search, size: 20),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxl),
            child: surahs.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (list) {
                final last = list[settings.lastSurah - 1];
                return SurfaceCard(
                  onTap: () => context.push('/reader/${settings.lastSurah}'),
                  padding: const EdgeInsets.symmetric(horizontal: AppInsets.l, vertical: AppInsets.m),
                  child: Row(
                    children: [
                      const IconTile(KiraIcons.bookmark),
                      const SizedBox(width: AppInsets.m),
                      Expanded(
                        child: Text(
                          '${last.title(s.localeName)} · ${s.verseLabel(settings.lastVerse)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.body(context, 14.5, w: FontWeight.w600),
                        ),
                      ),
                      KiraIcon(KiraIcons.next, size: 15, color: kira.accentGold),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: surahs.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: kira.accentGold),
              ),
              error: (e, _) => ErrorPanel(
                title: s.errorGenericTitle,
                body: e.toString(),
                retryLabel: s.retry,
                onRetry: () => ref.invalidate(surahsProvider),
              ),
              data: (list) {
                final q = _query.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? list
                    : list
                        .where((su) =>
                            su.nameTranslit.toLowerCase().contains(q) ||
                            su.title('ar').contains(q) ||
                            su.nameAr.contains(_query.trim()) ||
                            su.number.toString() == q)
                        .toList();
                return Builder(builder: (context) {
                  // Clear the floating glass nav bar (extendBody reports its
                  // height through MediaQuery.padding.bottom) + air below.
                  final bottomInset = MediaQuery.paddingOf(context).bottom + AppInsets.xxl;
                  return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                      AppInsets.xxl, AppInsets.m, AppInsets.xxl, bottomInset),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => Divider(indent: 66, color: scheme.outlineVariant, height: 1),
                  itemBuilder: (context, i) {
                    final su = filtered[i];
                    return _SurahTile(surah: su, lang: lang, s: s);
                  },
                );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahTile extends ConsumerWidget {
  const _SurahTile({required this.surah, required this.lang, required this.s});
  final Surah surah;
  final String lang;
  final S s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppInsets.xs, vertical: 2),
      leading: StarMedallion(
        size: 46,
        child: Text(
          surah.number.toString(),
          style: AppStyles.body(context, 12.5, w: FontWeight.w700, color: kira.accentGold),
        ),
      ),
      title: Text(
        surah.title(s.localeName),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.body(context, 15, w: FontWeight.w600),
      ),
      subtitle: Text(
        lang == 'ar'
            ? s.surahVerses(surah.verseCount)
            : '${surah.meaning(lang)} · ${s.surahVerses(surah.verseCount)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.muted(context, 12.5),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            surah.nameAr,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppTheme.calligraphyFont,
              fontSize: 21,
              height: 1.5,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: AppInsets.s),
          RoundIconButton(
            icon: KiraIcons.play,
            size: 38,
            iconSize: 15,
            tooltip: s.openPlayer,
            onTap: () => context.push('/player/${surah.number}'),
          ),
        ],
      ),
      onTap: () => context.push('/reader/${surah.number}'),
    );
  }
}

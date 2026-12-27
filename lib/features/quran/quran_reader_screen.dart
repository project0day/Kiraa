import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/ayah.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';

/// Quran reader: every verse as Arabic, transcription and translation in
/// any combination, adjustable text size, tap-to-bookmark, listen action.
class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({super.key, required this.surah});

  final int surah;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final _scroll = ScrollController();
  int? _markedVerse;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    if (settings.lastSurah == widget.surah) {
      _markedVerse = settings.lastVerse;
    }
  }

  Future<void> _mark(int verse) async {
    await ref.read(settingsProvider.notifier).setReadingPosition(widget.surah, verse);
    setState(() => _markedVerse = verse);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final surahs = ref.watch(surahsProvider);
    final settings = ref.watch(settingsProvider);
    final lang = ref.watch(quranLocaleProvider);
    final fontSize = settings.readerFontSize.clamp(18.0, 40.0);

    return KiraScaffold(
      appBar: KiraAppBar(
        title: s.quranTitle,
        actions: [
          IconButton(
            tooltip: s.ayahDisplayLabel,
            icon: KiraIcon(KiraIcons.textSize, size: 23, color: kira.accentGold),
            onPressed: () => showAyahDisplaySheet(context),
          ),
          IconButton(
            tooltip: s.memorizeTitle,
            icon: KiraIcon(KiraIcons.memorize, size: 23, color: kira.accentGold),
            onPressed: () => context.push('/memorize/${widget.surah}?from=${_markedVerse ?? 1}'),
          ),
          IconButton(
            tooltip: s.openPlayer,
            icon: KiraIcon(KiraIcons.play, size: 19, color: kira.accentGold),
            onPressed: () => context.push('/player/${widget.surah}'),
          ),
        ],
      ),
      body: surahs.when(
        loading: () => Center(child: CircularProgressIndicator(color: kira.accentGold)),
        error: (e, _) => ErrorPanel(
          title: s.errorGenericTitle,
          body: e.toString(),
          retryLabel: s.retry,
          onRetry: () => ref.invalidate(surahsProvider),
        ),
        data: (list) {
          if (widget.surah < 1 || widget.surah > list.length) {
            return Center(child: Text(s.errorGenericTitle, style: AppStyles.muted(context, 14)));
          }
          final su = list[widget.surah - 1];

          return Scrollbar(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                AppInsets.l,
                AppInsets.s,
                AppInsets.l,
                AppInsets.xxxl + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: su.verses.length + 1,
              itemBuilder: (context, i) => i == 0
                  ? _header(context, su, lang, settings.showArabic)
                  : _verse(context, su, i, fontSize),
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, Surah su, String lang, bool arabic) {
    final s = S.of(context);
    // Al-Fatiha has the Basmala as its verse 1, At-Tawbah has none.
    final basmala = widget.surah != 1 && widget.surah != 9;
    final first = ref.watch(surahsProvider).requireValue.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppInsets.m),
      child: Column(
        children: [
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: OrnateFrame(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Center(child: GoldCalligraphy(su.nameAr, size: 34)),
                  ),
                  const SizedBox(height: AppInsets.s),
                  Text(
                    '${su.nameTranslit} · ${su.meaning(lang)}',
                    textAlign: TextAlign.center,
                    style: AppStyles.gold(context, 14, w: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${su.isMeccan ? s.surahMeccan : s.surahMedinan} · ${s.surahVerses(su.verseCount)}',
                    style: AppStyles.muted(context, 13),
                  ),
                ],
              ),
            ),
          ),
          if (basmala) ...[
            const SizedBox(height: AppInsets.l),
            arabic
                ? Basmala(width: 230, color: Theme.of(context).colorScheme.onSurface)
                : AyahText(surah: first, verse: 1, size: 25, centered: true),
          ],
          const SizedBox(height: AppInsets.m),
          Text(s.readerHint, style: AppStyles.muted(context, 13), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _verse(BuildContext context, Surah su, int verse, double fontSize) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final marked = _markedVerse == verse;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppInsets.s),
      child: Material(
        color: marked
            ? kira.selectedContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.l),
          side: BorderSide(
              color: marked ? kira.accentGold : kira.cardBorder.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _mark(verse),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 18, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: marked ? kira.accentGold : null,
                        border: Border.all(color: kira.accentGold, width: 1.2),
                      ),
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text('$verse',
                              style: AppStyles.body(context, 14,
                                  w: FontWeight.w700,
                                  color: marked ? scheme.onPrimary : kira.accentGold)),
                        ),
                      ),
                    ),
                    if (marked) ...[
                      const SizedBox(height: 8),
                      KiraIcon(KiraIcons.bookmark, size: 20, color: kira.accentGold),
                    ],
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: AyahText(
                      surah: su,
                      verse: verse,
                      size: fontSize,
                      verseMark: ' ${_arabicVerseNumber(verse)}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Decorative Eastern-Arabic style verse marker (Uthmani mushaf style).
  String _arabicVerseNumber(int n) {
    const base = '\u06DD';
    final digits = n.toString().split('').map((d) {
      const map = {
        '0': '٠',
        '1': '١',
        '2': '٢',
        '3': '٣',
        '4': '٤',
        '5': '٥',
        '6': '٦',
        '7': '٧',
        '8': '٨',
        '9': '٩',
      };
      return map[d] ?? d;
    }).join();
    return '$base$digits';
  }
}

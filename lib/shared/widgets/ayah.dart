import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/quran_providers.dart';
import '../../core/providers/settings_provider.dart';

/// One verse the way the user reads: Arabic, transcription, translation or
/// any mix of them.
class AyahText extends ConsumerWidget {
  const AyahText({
    super.key,
    required this.surah,
    required this.verse,
    required this.size,
    this.centered = false,
    this.maxLines,
    this.verseMark = '',
  });

  final Surah surah;
  final int verse;

  /// Size of the Arabic letters; the other lines follow it.
  final double size;
  final bool centered;

  /// Limit for each of the lines.
  final int? maxLines;

  /// Appended to the Arabic text.
  final String verseMark;

  /// Keeps "Ар-Рахмӓни" together at the end of a line.
  static String _unbroken(String text) => text.replaceAll('-', '\u2011');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(
      settingsProvider.select((s) => (s.showArabic, s.showTranslit, s.showTranslation)),
    );
    final texts = show.$2 || show.$3 ? ref.watch(ayahTextsProvider) : null;
    final translit = texts?.valueOrNull?.translitOf(surah.number, verse);
    final translation = texts?.valueOrNull?.translationOf(surah.number, verse);
    final align = centered ? TextAlign.center : TextAlign.start;
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;

    final lines = [
      // Never an empty verse: the Arabic stands in when a text fails to load.
      if (show.$1 ||
          (texts?.hasError ?? false) ||
          (texts?.hasValue ?? false) && !(show.$2 && translit != null) && translation == null)
        Text(
          '${surah.verses[verse - 1]}$verseMark',
          textDirection: TextDirection.rtl,
          textAlign: centered ? TextAlign.center : TextAlign.justify,
          maxLines: maxLines,
          overflow: overflow,
          style: AppStyles.arabic(context, size, h: 1.95),
        ),
      if (show.$2 && translit != null)
        Text(
          _unbroken(translit),
          textAlign: align,
          maxLines: maxLines,
          overflow: overflow,
          style: AppStyles.gold(context, size * 0.6, w: FontWeight.w500, h: 1.5),
        ),
      if (show.$3 && translation != null)
        Text(
          translation,
          textAlign: align,
          maxLines: maxLines,
          overflow: overflow,
          style: AppStyles.body(context, size * 0.58, h: 1.5),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, line) in lines.indexed) ...[if (i > 0) SizedBox(height: size * 0.26), line],
      ],
    );
  }
}

/// "How to show verses": opened from the reader and from Settings.
Future<void> showAyahDisplaySheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Theme.of(context).colorScheme.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (_) => const _AyahDisplaySheet(),
);

class _AyahDisplaySheet extends ConsumerWidget {
  const _AyahDisplaySheet();

  static const _languages = {
    'ru': 'Русский',
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
    'it': 'Italiano',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier);
    final lang = ref.watch(translationLangProvider);
    final surahs = ref.watch(surahsProvider).valueOrNull;
    final only =
        [
          settings.showArabic,
          settings.showTranslit,
          settings.showTranslation,
        ].where((v) => v).length ==
        1;

    Widget part(String glyph, String label, bool on, VoidCallback toggle, {String? font}) =>
        Expanded(
          child: ChoiceTile(
            selected: on,
            onTap: on && only ? null : toggle,
            height: 80,
            label: label,
            child: Text(
              glyph,
              style: TextStyle(
                fontFamily: font,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppInsets.xl, AppInsets.xl, AppInsets.xl, AppInsets.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.ayahDisplayLabel, style: AppStyles.display(context, 20)),
            const SizedBox(height: AppInsets.l),
            Row(
              children: [
                part(
                  'ع',
                  s.ayahArabic,
                  settings.showArabic,
                  () => set.setAyahParts(arabic: !settings.showArabic),
                  font: 'Amiri',
                ),
                const SizedBox(width: AppInsets.s),
                part(
                  'Aa',
                  s.ayahTranslit,
                  settings.showTranslit,
                  () => set.setAyahParts(translit: !settings.showTranslit),
                ),
                const SizedBox(width: AppInsets.s),
                part(
                  lang.toUpperCase(),
                  s.ayahTranslation,
                  settings.showTranslation,
                  () => set.setAyahParts(translation: !settings.showTranslation),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.m),
            Text(s.ayahDisplayHint, style: AppStyles.muted(context, 13)),
            if (settings.showTranslation) ...[
              const SizedBox(height: AppInsets.l),
              Text(s.translationLangLabel, style: AppStyles.body(context, 14, w: FontWeight.w600)),
              const SizedBox(height: AppInsets.s),
              ChoiceBar<String>(
                values: _languages,
                selected: lang,
                onChanged: set.setTranslationLang,
              ),
            ],
            const SizedBox(height: AppInsets.l),
            Row(
              children: [
                Text(s.fontSizeLabel, style: AppStyles.body(context, 14, w: FontWeight.w600)),
                Expanded(
                  child: Slider(
                    value: settings.readerFontSize.clamp(18, 40),
                    min: 18,
                    max: 40,
                    divisions: 11,
                    onChanged: set.setReaderFontSize,
                  ),
                ),
              ],
            ),
            if (surahs != null)
              Padding(
                padding: const EdgeInsets.only(top: AppInsets.s),
                child: AyahText(
                  surah: surahs.first,
                  verse: 1,
                  size: settings.readerFontSize,
                  centered: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Large selectable tile: accent-filled when on.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.selected,
    required this.label,
    required this.child,
    this.onTap,
    this.height = 72,
  });

  final bool selected;
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? kira.accentGold : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.l),
          side: BorderSide(color: selected ? kira.accentGold : kira.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: fg),
                child: IconTheme.merge(
                  data: IconThemeData(color: fg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      child,
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppStyles.body(context, 13, w: FontWeight.w600, color: fg),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented choice of a few short words.
class ChoiceBar<T> extends StatelessWidget {
  const ChoiceBar({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kira = context.kira;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(AppRadius.l),
        border: Border.all(color: kira.cardBorder),
      ),
      child: Row(
        children: [
          for (final MapEntry(key: value, value: label) in values.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: Material(
                  color: value == selected ? kira.accentGold : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(value),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppStyles.body(
                            context,
                            14.5,
                            w: FontWeight.w600,
                            color: value == selected ? scheme.onPrimary : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

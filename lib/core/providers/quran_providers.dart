import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/quran_service.dart';
import 'notification_scheduler.dart';
import 'settings_provider.dart';

export '../services/quran_service.dart' show Surah, verseOfTheDay;

final quranServiceProvider = Provider<QuranService>((ref) => QuranService());

/// All 114 surahs (bundled verified Uthmani text — offline-capable).
final surahsProvider = FutureProvider<List<Surah>>((ref) {
  return ref.watch(quranServiceProvider).load();
});

/// Locale code for Quran display strings ('fr' default).
final quranLocaleProvider = Provider<String>((ref) {
  final code = ref.watch(settingsProvider.select((s) => s.localeCode));
  return NotificationScheduler.resolveLocale(code).languageCode;
});

/// The active location (for Qibla calculations).
final locationProvider = Provider<LocationData?>((ref) {
  return ref.watch(settingsProvider.select((s) => s.location));
});

/// Transcription and translation of every verse, in the order of the Quran;
/// null for the parts the user has not switched on.
class AyahTexts {
  const AyahTexts({this.translit, this.translation, this.starts = const []});

  final List<String>? translit;
  final List<String>? translation;

  /// Index of the first verse of each surah.
  final List<int> starts;

  String? translitOf(int surah, int verse) => translit?[starts[surah - 1] + verse - 1];
  String? translationOf(int surah, int verse) => translation?[starts[surah - 1] + verse - 1];
}

/// Language of the translation: the chosen one, or that of the app.
final translationLangProvider = Provider<String>((ref) {
  final own = ref.watch(settingsProvider.select((s) => s.translationLang));
  return own ?? ref.watch(quranLocaleProvider);
});

final _ayahFileProvider = FutureProvider.family<List<String>, String>(
    (ref, name) => ref.watch(quranServiceProvider).loadLines(name));

final ayahTextsProvider = FutureProvider<AyahTexts>((ref) async {
  final (translit, translation) = ref.watch(
      settingsProvider.select((s) => (s.showTranslit, s.showTranslation)));
  // Russian readers get the Cyrillic transcription, everyone else the Latin.
  final script = ref.watch(quranLocaleProvider) == 'ru' ? 'cyrillic' : 'latin';
  final lang = ref.watch(translationLangProvider);
  final a = translit ? ref.watch(_ayahFileProvider('translit_$script').future) : null;
  // The Arabic text is not translated into Arabic.
  final b = translation && lang != 'ar' ? ref.watch(_ayahFileProvider('ayah_$lang').future) : null;
  final starts = <int>[];
  var n = 0;
  for (final s in await ref.watch(surahsProvider.future)) {
    starts.add(n);
    n += s.verseCount;
  }
  return AyahTexts(translit: await a, translation: await b, starts: starts);
});

import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/assets.dart';

/// Surah metadata + ayah texts loaded from the bundled verified JSON asset.
class Surah {
  const Surah({
    required this.number,
    required this.nameAr,
    required this.nameTranslit,
    required this.meaningEn,
    required this.meaningFr,
    required this.meaningRu,
    required this.meaningEs,
    this.meaningIt = '',
    required this.isMeccan,
    required this.verseCount,
    required this.hasEmbeddedBismillah,
    required this.verses,
  });

  final int number;
  final String nameAr;
  final String nameTranslit;
  final String meaningEn;
  final String meaningFr;
  final String meaningRu;
  final String meaningEs;
  final String meaningIt;
  final bool isMeccan;
  final int verseCount;

  /// Whether the source text had the Bismillah embedded in verse 1
  /// (it was stripped and is displayed separately).
  final bool hasEmbeddedBismillah;

  final List<String> verses;

  /// The name to read: Arabic letters without the vowels, else Latin ones.
  String title(String lang) => lang == 'ar'
      ? nameAr
          .replaceAll(RegExp('[\u064B-\u0653\u0670\u06D6-\u06ED\u0640]'), '')
          .replaceAll('\u0671', '\u0627')
          .replaceFirst(RegExp(r'^سورة\s+'), '')
      : nameTranslit;

  /// `Al-Faatiha · The Opening`; an Arabic reader needs no meaning.
  String heading(String lang) => lang == 'ar' ? title(lang) : '${title(lang)} · ${meaning(lang)}';

  String meaning(String lang) => switch (lang) {
        'it' => meaningIt,
        'en' => meaningEn,
        'ru' => meaningRu,
        'es' => meaningEs,
        _ => meaningFr,
      };
}

/// Loads and caches the Quran text. Pure Dart — easily testable.
class QuranService {
  List<Surah>? _cache;

  Future<List<Surah>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(AppAssets.quranData);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['surahs'] as List).map((s) {
      final j = s as Map<String, dynamic>;
      return Surah(
        number: j['n'] as int,
        nameAr: j['ar'] as String,
        nameTranslit: j['tr'] as String,
        meaningEn: j['en'] as String,
        meaningFr: j['fr'] as String,
        meaningRu: j['ru'] as String,
        meaningEs: j['es'] as String,
        meaningIt: j['it'] as String? ?? '',
        isMeccan: j['type'] == 'meccan',
        verseCount: j['count'] as int,
        hasEmbeddedBismillah: j['b'] == 1,
        verses: (j['ayahs'] as List).cast<String>(),
      );
    }).toList();
    _cache = list;
    return list;
  }

  /// One line per verse: a translation or a transcription.
  Future<List<String>> loadLines(String name) async =>
      (jsonDecode(await rootBundle.loadString('assets/data/$name.json')) as List)
          .cast<String>();
}

/// Deterministic verse-of-the-day selection: same verse for the same date.
(int, int) verseOfTheDay(List<Surah> surahs, DateTime date) {
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
  var total = 0;
  for (final s in surahs) {
    total += s.verseCount;
  }
  final target = (dayOfYear * 733 + date.year * 97) % total;
  var acc = 0;
  for (final s in surahs) {
    if (acc + s.verseCount > target) {
      return (s.number, target - acc + 1);
    }
    acc += s.verseCount;
  }
  // unreachable, but keep total safety
  return (1, 1);
}

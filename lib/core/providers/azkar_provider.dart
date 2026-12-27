import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One dua: the Arabic text, how it sounds and what it means.
class DuaText {
  const DuaText(this._j);
  final Map<String, dynamic> _j;

  String get arabic => _j['ar'] as String;
  String get source => _j['src'] as String? ?? '';

  /// Both are empty for a reader of Arabic, who needs neither.
  String sound(String lang) =>
      switch (lang) { 'ar' => '', 'ru' => _j['cy'] as String, _ => _j['la'] as String };
  String meaning(String lang) => lang == 'ar' ? '' : (_j[lang] ?? _j['en']) as String;
}

/// A step of the azkar: a dua, or verses of the Quran, said [times] times.
class AzkarStep {
  const AzkarStep({this.dua, this.verses, required this.times});
  final DuaText? dua;

  /// Surah, first and last verse.
  final (int, int, int)? verses;
  final int times;
}

class Azkar {
  const Azkar(this.texts, this.sets);
  final Map<String, DuaText> texts;
  final Map<String, List<AzkarStep>> sets;
}

final azkarProvider = FutureProvider<Azkar>((ref) async {
  final j = jsonDecode(await rootBundle.loadString('assets/data/azkar.json')) as Map<String, dynamic>;
  final texts = {
    for (final MapEntry(:key, :value) in (j['texts'] as Map<String, dynamic>).entries)
      key: DuaText(value as Map<String, dynamic>),
  };
  return Azkar(texts, {
    for (final MapEntry(:key, :value) in (j['sets'] as Map<String, dynamic>).entries)
      key: [
        for (final step in (value as List).cast<Map<String, dynamic>>())
          AzkarStep(
            dua: texts[step['d']],
            verses: step['q'] == null
                ? null
                : ((step['q'] as List)[0] as int, (step['q'] as List)[1] as int,
                    (step['q'] as List)[2] as int),
            times: step['n'] as int,
          ),
      ],
  });
});

/// One of the 99 names of Allah.
class DivineName {
  const DivineName(this.arabic, this.latin, this.cyrillic, this.meanings);
  final String arabic;
  final String latin;
  final String cyrillic;
  final Map<String, String> meanings;

  /// Both are empty for a reader of Arabic, who needs neither.
  String sound(String lang) => switch (lang) { 'ar' => '', 'ru' => cyrillic, _ => latin };
  String meaning(String lang) => lang == 'ar' ? '' : meanings[lang] ?? meanings['en']!;
}

final namesProvider = FutureProvider<List<DivineName>>((ref) async {
  final lines = const LineSplitter()
      .convert(await rootBundle.loadString('assets/data/names.txt'))
      .where((l) => l.trim().isNotEmpty);
  return [
    for (final p in lines.map((l) => l.split('|')))
      DivineName(p[0], p[1], p[2], {'en': p[3], 'ru': p[4], 'fr': p[5], 'es': p[6], 'it': p[7]}),
  ];
});

/// Changes every midnight; NamesWidget in Kotlin counts the same way.
int nameOfTheDay(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 86400000 % 99;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/hijri_date.dart';
import 'settings_provider.dart';

/// Whose adhan is heard; the names are those of the files in res/raw.
enum AdhanVoice {
  medina('adhan_medina'),
  doha('adhan_doha'),
  azeez('adhan_azeez'),
  chime('prayer_chime');

  const AdhanVoice(this.sound);
  final String sound;
}

/// The adhan, the reminders beside the prayers and the Hijri correction.
@immutable
class Extras {
  const Extras({
    this.voice = AdhanVoice.medina,
    this.adhanFor = const {
      PrayerId.fajr,
      PrayerId.dhuhr,
      PrayerId.asr,
      PrayerId.maghrib,
      PrayerId.isha,
    },
    this.loud = false,
    this.kahf = true,
    this.azkar = false,
    this.suhoor = true,
    this.hijri = 0,
  });

  final AdhanVoice voice;
  final Set<PrayerId> adhanFor;

  /// The adhan sounds at the volume of the alarm, even on a silent phone.
  final bool loud;
  final bool kahf;
  final bool azkar;
  final bool suhoor;

  /// Days added to the Hijri calendar.
  final int hijri;

  /// Fajr has words of its own, so it has a recording of its own.
  String soundFor(PrayerId id) => voice == AdhanVoice.chime || !adhanFor.contains(id)
      ? AdhanVoice.chime.sound
      : id == PrayerId.fajr
          ? 'adhan_fajr'
          : voice.sound;

  Extras copyWith({
    AdhanVoice? voice,
    Set<PrayerId>? adhanFor,
    bool? loud,
    bool? kahf,
    bool? azkar,
    bool? suhoor,
    int? hijri,
  }) =>
      Extras(
        voice: voice ?? this.voice,
        adhanFor: adhanFor ?? this.adhanFor,
        loud: loud ?? this.loud,
        kahf: kahf ?? this.kahf,
        azkar: azkar ?? this.azkar,
        suhoor: suhoor ?? this.suhoor,
        hijri: hijri ?? this.hijri,
      );

  Map<String, Object?> toJson() => {
        'voice': voice.name,
        'for': [for (final p in adhanFor) p.name],
        'loud': loud,
        'kahf': kahf,
        'azkar': azkar,
        'suhoor': suhoor,
        'hijri': hijri,
      };

  static Extras fromJson(Map<String, dynamic> j) {
    const d = Extras();
    final names = j['for'];
    return Extras(
      voice: AdhanVoice.values.asNameMap()[j['voice']] ?? d.voice,
      adhanFor: names is List
          ? {for (final p in PrayerId.values) if (names.contains(p.name)) p}
          : d.adhanFor,
      loud: j['loud'] as bool? ?? d.loud,
      kahf: j['kahf'] as bool? ?? d.kahf,
      azkar: j['azkar'] as bool? ?? d.azkar,
      suhoor: j['suhoor'] as bool? ?? d.suhoor,
      hijri: ((j['hijri'] as num?)?.toInt() ?? 0).clamp(-2, 2),
    );
  }
}

final extrasProvider = NotifierProvider<ExtrasNotifier, Extras>(ExtrasNotifier.new);

class ExtrasNotifier extends Notifier<Extras> {
  static const _key = 'kira.extras.v1';

  @override
  Extras build() {
    var x = const Extras();
    try {
      final raw = ref.read(sharedPrefsProvider).getString(_key);
      if (raw != null) x = Extras.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
    HijriDate.adjust = x.hijri;
    return x;
  }

  Future<void> set(Extras x) async {
    HijriDate.adjust = x.hijri;
    state = x;
    await ref.read(sharedPrefsProvider).setString(_key, jsonEncode(x.toJson()));
  }
}

import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

import '../models/app_models.dart';

/// Every place on Earth with at least about a thousand people (GeoNames,
/// CC BY 4.0), searchable offline in four languages. The most populous come
/// first in the file, so they come first in the results too.
class PlaceCatalog {
  PlaceCatalog._(
    this._text,
    this._start,
    this._keys,
    this._keyStart,
    this._lat,
    this._lng,
    this._zones,
    this._countries,
    this._regions,
  );

  static const asset = 'assets/data/places.txt';

  final String _text;
  final Int32List _start;

  /// Simplified names, one line per place: `|paris|париж|`.
  final String _keys;
  final Int32List _keyStart;
  final Int32List _lat; // thousandths of a degree
  final Int32List _lng;
  final List<String> _zones;
  final List<List<String>> _countries;
  final List<List<String>> _regions;

  int get length => _start.length;

  static Future<PlaceCatalog> load() async {
    final text = await rootBundle.loadString(asset, cache: false);
    return Isolate.run(() => PlaceCatalog.parse(text));
  }

  /// Three lines of tables (time zones, countries, regions), then one line
  /// per place: name, en, ru, fr, es, lat, lng, zone, country, region.
  static PlaceCatalog parse(String text) {
    final starts = <int>[], keyStarts = <int>[], lat = <int>[], lng = <int>[];
    final keys = StringBuffer();
    final head = <String>[];
    var at = 0;
    while (at < text.length) {
      var end = text.indexOf('\n', at);
      if (end < 0) end = text.length;
      final line = text.substring(at, end);
      if (head.length < 3) {
        head.add(line);
      } else if (line.isNotEmpty) {
        final f = line.split('|');
        starts.add(at);
        keyStarts.add(keys.length);
        keys.write('|');
        for (var i = 0; i < 5; i++) {
          if (f[i].isNotEmpty) keys.write('${simplify(f[i])}|');
        }
        keys.write('\n');
        lat.add(int.parse(f[5]));
        lng.add(int.parse(f[6]));
      }
      at = end + 1;
    }
    List<List<String>> table(String s) => [for (final r in s.split(';')) r.split('|')];
    return PlaceCatalog._(
      text,
      Int32List.fromList(starts),
      keys.toString(),
      Int32List.fromList(keyStarts),
      Int32List.fromList(lat),
      Int32List.fromList(lng),
      head[0].split('|'),
      table(head[1]),
      table(head[2]),
    );
  }

  static final Map<int, String> _plain = () {
    const groups = {
      'a': 'àáâãäåāăąǎạảấầẩẫậắằẳẵặ',
      'c': 'çćĉċč',
      'd': 'ďđḑḍ',
      'e': 'èéêëēĕėęěẹẻẽếềểễệə',
      'g': 'ĝğġģǧ',
      'h': 'ĥħḩḥẖ',
      'i': 'ìíîïĩīĭįıǐịỉ',
      'j': 'ĵ',
      'k': 'ķḵ',
      'l': 'ĺļľŀł',
      'n': 'ñńņňŋ',
      'o': 'òóôõöøōŏőơǒọỏốồổỗộớờởỡợ',
      'q': 'ʠ',
      'r': 'ŕŗřṟ',
      's': 'śŝşšșṣ',
      't': 'ţťŧțṭṯ',
      'u': 'ùúûüũūŭůűųưǔụủứừửữự',
      'w': 'ŵ',
      'y': 'ýÿŷỳỵỷỹ',
      'z': 'źżžẓ',
      'ae': 'æ',
      'oe': 'œ',
      'ss': 'ß',
      'th': 'þ',
      'е': 'ё',
      ' ': '-‐‑–—_.,',
      '': "'’‘ʻʼ`´ʿʾ\u200e\u200f",
    };
    return {
      for (final MapEntry(key: to, value: from) in groups.entries)
        for (final c in from.runes) c: to,
    };
  }();

  /// Lower case without accents, hyphens and apostrophes: `L'Haÿ-les-Roses`
  /// and `lhay les roses` are the same.
  static String simplify(String s) {
    final out = StringBuffer();
    var space = true;
    for (final c in s.toLowerCase().runes) {
      if (c >= 0x300 && c <= 0x36f) continue; // combining accents
      final to = _plain[c] ?? String.fromCharCode(c);
      if (to == ' ') {
        if (!space) out.write(' ');
        space = true;
      } else if (to.isNotEmpty) {
        out.write(to);
        space = false;
      }
    }
    return out.toString().trimRight();
  }

  /// The exact name first, then names that begin with [query], then names
  /// with a word that does; the largest places first in each.
  List<Place> search(String query, {int limit = 60}) {
    final q = simplify(query);
    if (q.isEmpty) return const [];
    final found = <int>{};
    // A few letters are rarely the whole name of a hamlet.
    for (final pattern in [if (q.length > 3) '|$q|', '|$q', ' $q']) {
      var at = 0;
      while (found.length < limit) {
        at = _keys.indexOf(pattern, at);
        if (at < 0) break;
        final i = _lineOf(at);
        found.add(i);
        at = i + 1 < length ? _keyStart[i + 1] : _keys.length;
      }
    }
    return [for (final i in found) this[i]];
  }

  int _lineOf(int offset) {
    var lo = 0, hi = length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      _keyStart[mid] <= offset ? lo = mid : hi = mid - 1;
    }
    return lo;
  }

  /// The place a point belongs to: near, and rather a town than a hamlet.
  /// Null when nothing is within [km].
  Place? nearest(double lat, double lng, {double km = 40}) {
    final y = (lat * 1000).round(), x = (lng * 1000).round();
    final shrink = math.cos(lat * math.pi / 180);
    final reach = (km / 111.2 * 1000).ceil();
    var best = -1;
    var bestScore = double.infinity;
    for (var i = 0; i < length; i++) {
      final dy = _lat[i] - y;
      if (dy > reach || dy < -reach) continue;
      final dx = (_lng[i] - x) * shrink;
      final d = math.sqrt(dx * dx + dy * dy) * 0.1112;
      if (d > km) continue;
      // The rank stands for the size: the 1000th place counts twice as near
      // as the 100 000th.
      final score = (d + 1) * (1 + math.log(1 + i / 1000));
      if (score < bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best < 0 ? null : this[best];
  }

  Place operator [](int i) {
    final end = _text.indexOf('\n', _start[i]);
    final f = _text.substring(_start[i], end < 0 ? null : end).split('|');
    String? or(int k) => f[k].isEmpty ? null : f[k];
    return Place(
      LocationData(
        label: or(3) ?? f[0],
        labelEn: or(1) ?? f[0],
        labelRu: or(2) ?? f[0],
        labelEs: or(4) ?? f[0],
        lat: _lat[i] / 1000,
        lng: _lng[i] / 1000,
        tzName: _zones[int.parse(f[7])],
      ),
      _countries[int.parse(f[8])],
      f[9].isEmpty ? null : _regions[int.parse(f[9])],
    );
  }
}

class Place {
  const Place(this.location, this._country, this._region);

  final LocationData location;
  final List<String> _country; // en, ru, fr, es
  final List<String>? _region; // own name, en, ru, fr, es

  /// `Nouvelle-Aquitaine, France` in the language of the app.
  String whereabouts(Locale locale) {
    final i = switch (locale.languageCode) {
      'ru' => 1,
      'fr' => 2,
      'es' => 3,
      _ => 0,
    };
    final r = _region;
    final region = r == null ? '' : (r[i + 1].isEmpty ? r[0] : r[i + 1]);
    return region.isEmpty ? _country[i] : '$region, ${_country[i]}';
  }
}

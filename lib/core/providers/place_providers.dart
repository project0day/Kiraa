import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/place_catalog.dart';
import 'settings_provider.dart';

/// In memory only while the search is open.
final placeCatalogProvider = FutureProvider.autoDispose((ref) => PlaceCatalog.load());

/// Places chosen by hand, the latest first.
final recentPlacesProvider =
    NotifierProvider<RecentPlaces, List<LocationData>>(RecentPlaces.new);

class RecentPlaces extends Notifier<List<LocationData>> {
  static const _key = 'kira.places.recent';
  static const _most = 6;

  @override
  List<LocationData> build() {
    try {
      final saved = ref.read(sharedPrefsProvider).getStringList(_key) ?? const [];
      return [
        for (final s in saved) ?LocationData.fromJson(jsonDecode(s) as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> add(LocationData place) async {
    bool same(LocationData a) =>
        (a.lat - place.lat).abs() < 0.02 && (a.lng - place.lng).abs() < 0.02;
    state = [place, ...state.where((a) => !same(a))].take(_most).toList();
    await ref
        .read(sharedPrefsProvider)
        .setStringList(_key, [for (final p in state) jsonEncode(p.toJson())]);
  }
}

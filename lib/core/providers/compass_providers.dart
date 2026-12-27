import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import 'quran_providers.dart';

/// Live compass state from the device magnetometer.
@immutable
class CompassState {
  const CompassState({this.heading, this.accuracy, this.available = true});
  final double? heading;
  final double? accuracy;
  final bool available;

  bool get hasHeading => heading != null;
}

/// Streams compass events; degrades gracefully (no sensor → available=false,
/// the UI then directs the user to the map).
final compassProvider = StreamProvider<CompassState>((ref) {
  try {
    final stream = FlutterCompass.events;
    if (stream == null) {
      return Stream.value(const CompassState(available: false));
    }
    return stream
        .map((e) => CompassState(heading: e.heading, accuracy: e.accuracy))
        .handleError((_) => const CompassState(available: false));
  } catch (_) {
    return Stream.value(const CompassState(available: false));
  }
});

/// Qibla bearing + distance for the active location (null when no location).
class QiblaInfo {
  const QiblaInfo({required this.bearing, required this.distanceKm});
  final double bearing;
  final double distanceKm;
}

final qiblaProvider = Provider<QiblaInfo?>((ref) {
  final loc = ref.watch(locationProvider);
  if (loc == null) return null;
  return QiblaInfo(
    bearing: QiblaMath.bearing(loc.lat, loc.lng),
    distanceKm: QiblaMath.distanceKm(loc.lat, loc.lng),
  );
});

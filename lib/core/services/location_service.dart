import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart' as geo;

import '../constants/cities.dart';
import '../models/app_models.dart';
import 'place_catalog.dart';

/// Result of a location attempt — used by the UI to show precise,
/// actionable feedback instead of fake data.
enum LocationOutcome { granted, permissionDenied, serviceDisabled, error }

class LocationResult {
  const LocationResult({required this.outcome, this.location});
  final LocationOutcome outcome;
  final LocationData? location;

  bool get success => location != null;
}

/// GPS + permission flow (geolocator) with IANA timezone resolution.
class LocationService {
  const LocationService();

  /// Checks service + permission, requests when needed, and returns a
  /// resolved [LocationData] or a precise outcome for the UI to handle.
  Future<LocationResult> resolveCurrentLocation() async {
    try {
      if (!await geo.Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(outcome: LocationOutcome.serviceDisabled);
      }
      var permission = await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
      }
      if (!_allowed(permission)) {
        return const LocationResult(outcome: LocationOutcome.permissionDenied);
      }

      geo.Position? position;
      try {
        position = await _position(const Duration(seconds: 20));
      } catch (_) {
        // Indoors the fix can time out: a recent position is just as good
        // for prayer times (10 km ≈ 30 s of difference).
        position = await geo.Geolocator.getLastKnownPosition();
      }
      if (position == null) {
        return const LocationResult(outcome: LocationOutcome.error);
      }
      return LocationResult(
        outcome: LocationOutcome.granted,
        location: await nameOf(position.latitude, position.longitude, await deviceTimezone()),
      );
    } catch (_) {
      return const LocationResult(outcome: LocationOutcome.error);
    }
  }

  /// Follows a travelling user without ever prompting: returns a new
  /// location only when the phone really moved (or changed timezone).
  Future<LocationData?> refreshSilently(LocationData current) async {
    if (!current.isAuto) return null;
    try {
      if (!await geo.Geolocator.isLocationServiceEnabled()) return null;
      if (!_allowed(await geo.Geolocator.checkPermission())) return null;
      final p = await _position(const Duration(seconds: 15));
      final zone = await deviceTimezone();
      final moved = geo.Geolocator.distanceBetween(
          current.lat, current.lng, p.latitude, p.longitude);
      if (moved < 5000 && zone == current.tzName) return null;
      return await nameOf(p.latitude, p.longitude, zone);
    } catch (_) {
      return null;
    }
  }

  static bool _allowed(geo.LocationPermission p) =>
      p == geo.LocationPermission.always || p == geo.LocationPermission.whileInUse;

  Future<geo.Position> _position(Duration limit) => geo.Geolocator.getCurrentPosition(
        locationSettings:
            geo.LocationSettings(accuracy: geo.LocationAccuracy.medium, timeLimit: limit),
      );

  /// Names a GPS point after the town it lies in. Works offline.
  static Future<LocationData> nameOf(double lat, double lng, String tzName) async {
    try {
      final place = (await PlaceCatalog.load()).nearest(lat, lng);
      if (place != null) {
        return place.location.copyWith(lat: lat, lng: lng, tzName: tzName, isAuto: true);
      }
    } catch (_) {}
    return describe(lat, lng, tzName);
  }

  /// Labels GPS coordinates with the closest catalog city (within 40 km),
  /// falling back to the raw coordinates. Works offline.
  static LocationData describe(double lat, double lng, String tzName) {
    LocationData? best;
    var bestDistance = 40000.0;
    for (final c in kCities) {
      final d = geo.Geolocator.distanceBetween(lat, lng, c.lat, c.lng);
      if (d < bestDistance) {
        bestDistance = d;
        best = c;
      }
    }
    return LocationData(
      label: best?.label ?? '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}',
      labelEn: best?.labelEn,
      labelRu: best?.labelRu,
      labelEs: best?.labelEs,
      lat: lat,
      lng: lng,
      tzName: tzName,
      isAuto: true,
    );
  }

  /// The device's IANA zone; a fixed-offset zone when it is unavailable
  /// (an abbreviation like "CET" is not a valid zone id).
  static Future<String> deviceTimezone() async {
    try {
      return await FlutterTimezone.getLocalTimezone();
    } catch (_) {
      final h = DateTime.now().timeZoneOffset.inHours;
      if (h == 0) return 'Etc/UTC';
      return 'Etc/GMT${h > 0 ? '-' : '+'}${h.abs()}'; // POSIX sign is inverted
    }
  }
}

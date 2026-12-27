import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Color, Offset;

/// A star placed in the scene.
class SkyStar {
  const SkyStar(this.position, this.magnitude, this.color);
  final Offset position;

  /// Smaller is brighter: Sirius −1.4, faintest visible ones about 5.
  final double magnitude;
  final Color color;
}

/// The real stars over a place at a moment (positions of the catalogue,
/// J2000), seen facing south — north in the southern hemisphere.
class StarMap {
  StarMap(this._raw);

  /// Flat list of [right ascension, declination, magnitude, colour index],
  /// each multiplied by 50, brightest first.
  factory StarMap.parse(String json) => StarMap((jsonDecode(json) as List).cast<int>());

  final List<int> _raw;
  int get length => _raw.length ~/ 4;

  static const double _rad = math.pi / 180;

  /// Altitude in the middle of the picture, degrees.
  static const double _middle = 38;

  /// Local sidereal time in degrees.
  static double siderealTime(DateTime moment, double longitude) {
    final days = moment.millisecondsSinceEpoch / 86400000 + 2440587.5 - 2451545.0;
    return (280.46061837 + 360.98564736629 * days + longitude) % 360;
  }

  /// (altitude, azimuth from north through east), degrees.
  static (double, double) horizontal(double ra, double dec, double lst, double lat) {
    final h = (lst - ra) * _rad, d = dec * _rad, f = lat * _rad;
    final alt = math.asin(math.sin(f) * math.sin(d) + math.cos(f) * math.cos(d) * math.cos(h));
    final az = math.atan2(
      -math.cos(d) * math.sin(h),
      math.sin(d) * math.cos(f) - math.cos(d) * math.cos(h) * math.sin(f),
    );
    return (alt / _rad, (az / _rad) % 360);
  }

  /// Stereographic projection into the 390 wide scene with the horizon at
  /// 440; null outside the picture.
  static Offset? project(double alt, double az, double lat) {
    if (alt < 0) return null;
    final a = alt * _rad, l = (az - (lat >= 0 ? 180 : 0)) * _rad;
    const m = _middle * _rad;
    final c = math.sin(m) * math.sin(a) + math.cos(m) * math.cos(a) * math.cos(l);
    if (c < 0.1) return null;
    final k = 2 * 363 / (1 + c);
    final x = 195 + k * math.cos(a) * math.sin(l);
    final y = 190 - k * (math.cos(m) * math.sin(a) - math.sin(m) * math.cos(a) * math.cos(l));
    return x < -10 || x > 400 || y < -320 ? null : Offset(x, y);
  }

  List<SkyStar> visible(DateTime moment, double lat, double lng) {
    final lst = siderealTime(moment, lng);
    final out = <SkyStar>[];
    for (var i = 0; i < _raw.length; i += 4) {
      final (alt, az) = horizontal(_raw[i] / 50, _raw[i + 1] / 50, lst, lat);
      final at = project(alt, az, lat);
      if (at != null) out.add(SkyStar(at, _raw[i + 2] / 50, colorOf(_raw[i + 3] / 50)));
    }
    return out;
  }

  /// Middle line of the Milky Way with its brightness, which is strongest
  /// towards the centre of the Galaxy.
  static List<(Offset, double)> milkyWay(DateTime moment, double lat, double lng) {
    final lst = siderealTime(moment, lng);
    final out = <(Offset, double)>[];
    for (var l = 0.0; l < 360; l += 4) {
      // Galactic (l, 0) → equatorial, J2000.
      const ngpRa = 192.85948, ngpDec = 27.12825 * _rad, node = 122.93192;
      final x = (node - l) * _rad;
      final dec = math.asin(math.cos(ngpDec) * math.cos(x));
      final ra = ngpRa + math.atan2(math.sin(x), -math.sin(ngpDec) * math.cos(x)) / _rad;
      final (alt, az) = horizontal(ra, dec / _rad, lst, lat);
      final at = project(alt, az, lat);
      if (at != null) out.add((at, 0.45 + 0.55 * math.pow((1 + math.cos(l * _rad)) / 2, 2)));
    }
    return out;
  }

  /// From blue-white to orange, a little stronger than the eye sees it.
  static Color colorOf(double bv) {
    const blue = Color(0xFFBCD0FF), white = Color(0xFFFFFFFF), orange = Color(0xFFFFC88F);
    return bv < 0.35
        ? Color.lerp(blue, white, ((bv + 0.25) / 0.6).clamp(0, 1))!
        : Color.lerp(white, orange, ((bv - 0.35) / 1.25).clamp(0, 1))!;
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/assets.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/compass_providers.dart';
import '../../core/providers/quran_providers.dart';
import '../../shared/widgets/dark_tiles.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Points of the great circle (the shortest way) between two places.
List<ll.LatLng> greatCircle(ll.LatLng from, ll.LatLng to, {int steps = 64}) {
  List<double> vector(ll.LatLng p) {
    final lat = p.latitudeInRad, lng = p.longitudeInRad;
    return [math.cos(lat) * math.cos(lng), math.cos(lat) * math.sin(lng), math.sin(lat)];
  }

  final a = vector(from), b = vector(to);
  final dot = (a[0] * b[0] + a[1] * b[1] + a[2] * b[2]).clamp(-1.0, 1.0);
  final angle = math.acos(dot);
  if (angle < 1e-6) return [from, to];
  return [
    from,
    for (var i = 1; i < steps; i++)
      () {
        final t = i / steps;
        final p = math.sin((1 - t) * angle), q = math.sin(t * angle);
        final v = [for (var k = 0; k < 3; k++) p * a[k] + q * b[k]];
        return ll.LatLng(
          math.atan2(v[2], math.sqrt(v[0] * v[0] + v[1] * v[1])) * 180 / math.pi,
          math.atan2(v[1], v[0]) * 180 / math.pi,
        );
      }(),
    to,
  ];
}

/// Interactive OSM map: user position with an arrow towards the Qibla, the
/// Kaaba, and the great-circle route between them. The arrow stays visible
/// at any zoom, so the direction can be read against nearby streets too.
///
/// The compass is live here as well: a beam shows where the phone points,
/// the arrow in the panel turns with it and becomes green on the Qibla.
/// "Me" turns the whole map with the user, "Whole route" puts north up.
class QiblaMapScreen extends ConsumerStatefulWidget {
  const QiblaMapScreen({super.key});

  @override
  ConsumerState<QiblaMapScreen> createState() => _QiblaMapScreenState();
}

class _QiblaMapScreenState extends ConsumerState<QiblaMapScreen> {
  static const _kaaba = ll.LatLng(AppAssets.kaabaLat, AppAssets.kaabaLng);
  static const _night = Color(0xFF071820);
  static const _route = Color(0xFFFFD27A);
  static const _green = Color(0xFF58D0A4);

  final _map = MapController();

  /// Continuous heading (never jumps from 359° to 0°); null without sensor.
  final _heading = ValueNotifier<double?>(null);

  /// The map turns with the user, who stays in the middle.
  bool _follow = false;
  bool _aligned = false;

  void _onCompass(double? heading, ll.LatLng me, double bearing) {
    if (heading == null) return;
    final before = _heading.value ?? heading;
    // Shortest way round, smoothed: the magnetometer trembles.
    final step = ((heading - before) % 360 + 540) % 360 - 180;
    final turn = before + step * (step.abs() > 40 ? 1 : 0.3);
    _heading.value = turn;
    if (_follow) _map.moveAndRotate(me, _map.camera.zoom, -turn);
    final aligned = (((bearing - turn) % 360 + 540) % 360 - 180).abs() < 5;
    if (aligned != _aligned) {
      setState(() => _aligned = aligned);
      if (aligned) HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _map.dispose();
    _heading.dispose();
    super.dispose();
  }

  CameraFit _wholeRoute(List<ll.LatLng> route) => CameraFit.coordinates(
    coordinates: route,
    padding: const EdgeInsets.fromLTRB(56, 72, 56, 260),
    maxZoom: 15,
  );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final kira = context.kira;
    final qibla = ref.watch(qiblaProvider);
    final location = ref.watch(locationProvider);

    if (location == null || qibla == null) {
      return KiraScaffold(
        appBar: KiraAppBar(title: s.qiblaMapTitle),
        body: Center(child: Text(s.errorCalcBody, style: AppStyles.muted(context, 14))),
      );
    }

    final me = ll.LatLng(location.lat, location.lng);
    final route = greatCircle(me, _kaaba);
    ref.listen(compassProvider, (_, next) {
      _onCompass(next.value?.heading, me, qibla.bearing);
    });
    final color = _aligned ? _green : _route;
    // Gesture bar or the three system buttons, whichever the phone has.
    final systemBar = MediaQuery.viewPaddingOf(context).bottom;

    return KiraScaffold(
      appBar: KiraAppBar(title: s.qiblaMapTitle),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              // Used for the very first frame, before the fit is applied.
              initialCenter: route[route.length ~/ 2],
              initialZoom: 3,
              initialCameraFit: _wholeRoute(route),
              onPositionChanged: (_, byHand) {
                if (byHand && _follow) setState(() => _follow = false);
              },
              minZoom: 1.5,
              maxZoom: 18,
              backgroundColor: dark ? const Color(0xFF0B2B3A) : const Color(0xFFD5E3E4),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.kira',
                tileBuilder: dark ? darkTiles : null,
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: route,
                    color: color,
                    strokeWidth: 5,
                    borderColor: _night,
                    borderStrokeWidth: 4,
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _kaaba,
                    width: 120,
                    height: 124,
                    rotate: true,
                    child: _Pin(
                      label: s.qiblaKaabaShort,
                      child: Container(
                        width: 54,
                        height: 54,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: _route),
                        child: SvgPicture.asset(KiraIcons.kaaba, width: 36, height: 36),
                      ),
                    ),
                  ),
                  Marker(
                    point: me,
                    width: 150,
                    height: 150,
                    child: ValueListenableBuilder(
                      valueListenable: _heading,
                      builder: (context, heading, _) => CustomPaint(
                        painter: _DirectionPainter(
                          bearing: qibla.bearing * math.pi / 180,
                          heading: heading == null ? null : heading * math.pi / 180,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: AppInsets.l,
            right: AppInsets.l,
            bottom: systemBar + AppInsets.l,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MapButton(
                      icon: KiraIcons.crosshair,
                      label: s.qiblaMapMe,
                      active: _follow,
                      onTap: () {
                        setState(() => _follow = true);
                        _map.moveAndRotate(me, 16, -(_heading.value ?? 0));
                      },
                    ),
                    _MapButton(
                      icon: KiraIcons.map,
                      label: s.qiblaMapRoute,
                      active: false,
                      onTap: () {
                        setState(() => _follow = false);
                        _map.rotate(0);
                        _map.fitCamera(_wholeRoute(route));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppInsets.m),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                  decoration: BoxDecoration(
                    color: _night.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(
                      color: _aligned ? _green : AppColors.gold.withValues(alpha: 0.5),
                      width: _aligned ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF12454A),
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: ValueListenableBuilder(
                          valueListenable: _heading,
                          builder: (context, heading, child) => Transform.rotate(
                            angle: (qibla.bearing - (heading ?? 0)) * math.pi / 180,
                            child: child,
                          ),
                          child: Icon(Icons.navigation_rounded, color: color, size: 42),
                        ),
                      ),
                      const SizedBox(width: AppInsets.l),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                s.qiblaDegValue(qibla.bearing.toStringAsFixed(0)),
                                style: AppStyles.body(
                                  context,
                                  22,
                                  w: FontWeight.w700,
                                  color: AppColors.ivory,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.qiblaDistanceKm(qibla.distanceKm.toStringAsFixed(0)),
                              style: AppStyles.body(
                                context,
                                14,
                                w: FontWeight.w600,
                                color: AppColors.goldSoft,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ValueListenableBuilder(
                              valueListenable: _heading,
                              builder: (context, heading, _) => heading == null
                                  ? const SizedBox.shrink()
                                  : Text(
                                      _aligned ? s.qiblaAlignedMsg : s.qiblaMapTurn,
                                      style: AppStyles.body(
                                        context,
                                        13,
                                        w: _aligned ? FontWeight.w700 : FontWeight.w400,
                                        color: _aligned ? _green : AppColors.ivory,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '© OpenStreetMap contributors',
                              style: AppStyles.body(
                                context,
                                10.5,
                                color: AppColors.ivory.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Keeps the accent of the theme on the seam under the title bar.
          Align(
            alignment: Alignment.topCenter,
            child: Container(height: 1, color: kira.accentGold.withValues(alpha: 0.4)),
          ),
        ],
      ),
    );
  }

  /// Dark styling for OSM tiles: inverted and tinted, so borders, roads and
  /// names stay readable instead of sinking into black.
}

/// Round marker centred on its point, with a caption under it.
class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        child,
        Positioned(
          bottom: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF071820),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              label,
              style: AppStyles.body(context, 13, w: FontWeight.w600, color: AppColors.ivory),
            ),
          ),
        ),
      ],
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFF14564B) : const Color(0xF0071820),
      shape: StadiumBorder(side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 12, 17, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              KiraIcon(icon, size: 22, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppStyles.body(context, 15, w: FontWeight.w600, color: AppColors.ivory),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The user's position: an arrow towards the Qibla and, when the phone has a
/// compass, a beam showing where it points.
class _DirectionPainter extends CustomPainter {
  const _DirectionPainter({required this.bearing, required this.heading, required this.color});

  /// Radians from north.
  final double bearing;
  final double? heading;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);

    final look = heading;
    if (look != null) {
      const reach = 72.0, half = 0.42;
      canvas
        ..save()
        ..rotate(look)
        ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..arcTo(
              Rect.fromCircle(center: Offset.zero, radius: reach),
              -math.pi / 2 - half,
              half * 2,
              false,
            )
            ..close(),
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xCC4FA8FF), Color(0x004FA8FF)],
              stops: [0.15, 1],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: reach)),
        )
        ..restore();
    }

    canvas.rotate(bearing);
    final arrow = Path()
      ..moveTo(0, -66)
      ..lineTo(17, -36)
      ..lineTo(0, -43)
      ..lineTo(-17, -36)
      ..close();
    canvas
      ..drawPath(
        arrow,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF071820),
      )
      ..drawPath(arrow, Paint()..color = color)
      ..drawCircle(Offset.zero, 12, Paint()..color = Colors.white)
      ..drawCircle(Offset.zero, 8.5, Paint()..color = const Color(0xFF2F7DE0));
  }

  @override
  bool shouldRepaint(_DirectionPainter old) =>
      old.heading != heading || old.bearing != bearing || old.color != color;
}

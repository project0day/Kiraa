import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/assets.dart';
import '../../core/services/sky.dart';
import '../../core/services/star_map.dart';

/// Pictures the sky needs, loaded once for the whole app.
class SkyAssets {
  SkyAssets._(this.stars, this.moon, this.clouds);

  static SkyAssets? loaded;
  static Future<SkyAssets>? _loading;

  final StarMap stars;
  final ui.Image moon;

  /// Null where the phone cannot run the shader: the sky is then cloudless.
  final ui.FragmentProgram? clouds;

  static Future<SkyAssets> load() => _loading ??= () async {
    final stars = StarMap.parse(await rootBundle.loadString(AppAssets.stars));
    final bytes = await rootBundle.load(AppAssets.moon);
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    final moon = (await codec.getNextFrame()).image;
    ui.FragmentProgram? clouds;
    try {
      clouds = await ui.FragmentProgram.fromAsset(AppAssets.cloudShader);
    } catch (_) {}
    return loaded = SkyAssets._(stars, moon, clouds);
  }();
}

/// The moving part of the sky: real stars, the Milky Way, shooting stars,
/// the moon with its real face, the sun and drifting clouds.
class SkyView extends StatefulWidget {
  const SkyView({
    super.key,
    required this.frame,
    required this.moon,
    required this.weather,
    required this.moment,
    required this.latitude,
    required this.longitude,
    required this.horizon,
    required this.scale,
    required this.animate,
    required this.additive,
    this.foreground,
    this.onFrame,
  });

  final SkyFrame frame;
  final MoonPhase moon;
  final SkyWeather weather;
  final DateTime moment;
  final double latitude;
  final double longitude;

  /// Where the sky ends, in pixels.
  final double horizon;

  /// Pixels per unit of the 390 wide scene.
  final double scale;
  final bool animate;

  /// Light adds up on a dark or blue sky; on a pale background it would
  /// only wash the sun out.
  final bool additive;

  /// Between the sky and the rain.
  final Widget? foreground;

  /// Called whenever the sky moves on.
  final VoidCallback? onFrame;

  @override
  State<SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<SkyView> {
  final _clock = ValueNotifier<double>(0);
  final _cache = SkyCache();
  late final AppLifecycleListener _life;
  Timer? _timer;
  bool _shown = true;

  bool get _falling => widget.weather == SkyWeather.rain || widget.weather == SkyWeather.snow;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onShow: () => _set(true), onHide: () => _set(false));
    if (SkyAssets.loaded == null) {
      SkyAssets.load().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  void _set(bool shown) {
    _shown = shown;
    _apply();
  }

  void _apply() {
    _timer?.cancel();
    _timer = null;
    if (!widget.animate || !_shown || !TickerMode.valuesOf(context).enabled) return;
    _tick();
  }

  /// Calm rate for clouds and twinkling, full rate only while something
  /// moves fast. Saves the battery.
  void _tick() {
    final t = _clock.value;
    final meteor = widget.frame.night > 0.6 && Meteor.at(t + 0.1) != null;
    final step = _falling || meteor ? 16 : 66;
    _timer = Timer(Duration(milliseconds: step), () {
      _clock.value = t + step / 1000;
      widget.onFrame?.call();
      _tick();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _apply();
  }

  @override
  void didUpdateWidget(SkyView old) {
    super.didUpdateWidget(old);
    if (old.animate != widget.animate) _apply();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life.dispose();
    _clock.dispose();
    _cache.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assets = SkyAssets.loaded;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (assets != null)
          RepaintBoundary(
            child: CustomPaint(
              painter: SkyPainter(
                view: widget,
                assets: assets,
                cache: _cache,
                pixelRatio: MediaQuery.devicePixelRatioOf(context),
                clock: _clock,
              ),
            ),
          ),
        ?widget.foreground,
        if (_falling)
          RepaintBoundary(
            child: CustomPaint(
              painter: _FallPainter(
                snow: widget.weather == SkyWeather.snow,
                scale: widget.scale,
                height: widget.horizon,
                clock: _clock,
              ),
            ),
          ),
      ],
    );
  }
}

/// A shooting star, or now and then a slower, brighter fireball.
class Meteor {
  const Meteor._(this.start, this.direction, this.length, this.progress, this.fireball);

  final Offset start;
  final double direction;
  final double length;
  final double progress;
  final bool fireball;

  static const double _every = 11;

  /// The one on the sky at [t] seconds, if any.
  static Meteor? at(double t) {
    final slot = (t / _every).floor();
    final r = math.Random(slot * 7919 + 13);
    final fireball = slot % 5 == 4;
    final begins = 3 + r.nextDouble() * 5;
    final lasts = fireball ? 2.4 : 0.55 + r.nextDouble() * 0.4;
    final p = (t - slot * _every - begins) / lasts;
    if (p < 0 || p > 1) return null;
    final right = r.nextBool();
    final slope = 0.3 + r.nextDouble() * 0.45;
    return Meteor._(
      Offset(
        right ? 20 + r.nextDouble() * 170 : 200 + r.nextDouble() * 170,
        105 + r.nextDouble() * 100,
      ),
      right ? slope : math.pi - slope,
      fireball ? 230 : 110 + r.nextDouble() * 70,
      p,
      fireball,
    );
  }
}

/// Things that are costly to draw and change slowly.
class SkyCache {
  ui.Image? stars;
  Object? starsKey;
  List<SkyStar> bright = const [];

  ui.Image? clouds;
  Object? cloudsKey;
  double cloudsAt = -1;

  void dispose() {
    stars?.dispose();
    clouds?.dispose();
  }
}

class SkyPainter extends CustomPainter {
  SkyPainter({
    required this.view,
    required this.assets,
    required this.cache,
    required this.pixelRatio,
    required this.clock,
  }) : super(repaint: clock);

  final SkyView view;
  final SkyAssets assets;
  final SkyCache cache;
  final double pixelRatio;
  final ValueNotifier<double> clock;

  SkyFrame get frame => view.frame;
  double get scale => view.scale;
  double get shift => view.horizon - 440 * scale;

  /// Clouds are soft: a fraction of the resolution is plenty. Tests raise it,
  /// they run the shader on the processor.
  @visibleForTesting
  static double cloudCoarseness = 1.6;

  static Offset sunAt(double p) => Offset(15 + 360 * p, 420 - 4 * 285 * p * (1 - p));
  static Offset moonAt(double p) => Offset(15 + 360 * p, 420 - 4 * 272 * p * (1 - p));

  /// Every start of the app meets other clouds.
  static final double _cloudsSince = DateTime.now().second * 60.0 + DateTime.now().minute * 7;

  /// How much of the sky the clouds take [t] seconds from the start. They
  /// gather and break up over a minute or two, more so when it does not rain.
  static double coverOf(SkyWeather w, double t) {
    final (mean, swing) = switch (w) {
      SkyWeather.clear => (0.08, 0.07),
      SkyWeather.partly => (0.32, 0.16),
      SkyWeather.fog => (0.62, 0.10),
      SkyWeather.cloudy => (0.56, 0.18),
      SkyWeather.snow => (0.78, 0.10),
      SkyWeather.rain => (0.92, 0.07),
    };
    final wave = 0.65 * math.sin(t * 2 * math.pi / 97) + 0.35 * math.sin(t * 2 * math.pi / 41 + 1);
    return mean + swing * wave;
  }

  Color _o(int argb, double a) => Color(argb).withValues(alpha: a.clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = clock.value;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    final dim = switch (view.weather) {
      SkyWeather.clear => 1.0,
      SkyWeather.partly => 0.85,
      SkyWeather.cloudy || SkyWeather.fog => 0.5,
      _ => 0.25,
    };
    final starlight = math.pow(frame.night, 1.6) * dim;
    if (starlight > 0.02) _stars(canvas, size, t, starlight.toDouble());

    canvas
      ..save()
      ..translate(0, shift)
      ..scale(scale);
    _glow(canvas);
    if (starlight > 0.3) _meteor(canvas, t, starlight.toDouble());
    final m = frame.moon;
    if (m != null) _moon(canvas, m, math.min(1.0, 0.3 + frame.night));
    final s = frame.sun;
    if (s != null) _sun(canvas, s);
    canvas.restore();

    _clouds(canvas, size, t);
    canvas.restore();
  }

  // ── Night ────────────────────────────────────────────────────────────

  void _stars(Canvas canvas, Size size, double t, double light) {
    // The picture turns with the Earth: a new one every two minutes.
    final key = (
      size,
      view.moment.millisecondsSinceEpoch ~/ 120000,
      view.latitude,
      view.longitude,
      scale,
      shift,
    );
    if (cache.starsKey != key) {
      cache.starsKey = key;
      final all = assets.stars.visible(view.moment, view.latitude, view.longitude);
      cache.bright = [
        for (final s in all)
          if (s.magnitude < 2.6) s,
      ];
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder)..scale(pixelRatio);
      _starField(c, size, all);
      final picture = recorder.endRecording();
      cache.stars?.dispose();
      cache.stars = picture.toImageSync(
        (size.width * pixelRatio).ceil(),
        (size.height * pixelRatio).ceil(),
      );
      picture.dispose();
    }
    canvas
      ..save()
      ..scale(1 / pixelRatio)
      ..drawImage(cache.stars!, Offset.zero, Paint()..color = Color.fromRGBO(255, 255, 255, light))
      ..restore();

    // Only the bright ones visibly twinkle, more so low over the horizon.
    canvas
      ..save()
      ..translate(0, shift)
      ..scale(scale);
    for (final (i, s) in cache.bright.indexed) {
      final low = (s.position.dy / 440).clamp(0.0, 1.0);
      final wave = math.sin(t * (2.1 + i % 5 * 0.6) + i * 1.7) * math.sin(t * 1.3 + i * 0.9);
      final a = light * (0.8 + (0.12 + 0.3 * low) * wave) * _air(s.position.dy);
      final r = 0.9 + (2.6 - s.magnitude) * 0.27;
      canvas
        ..drawCircle(
          s.position,
          r * 5.5,
          Paint()
            ..shader = ui.Gradient.radial(s.position, r * 5.5, [
              s.color.withValues(alpha: (a * 0.30).clamp(0, 1)),
              s.color.withValues(alpha: 0),
            ]),
        )
        ..drawCircle(s.position, r, Paint()..color = s.color.withValues(alpha: a.clamp(0, 1)));
    }
    canvas.restore();
  }

  /// Stars fade in the thicker air near the horizon.
  static double _air(double y) => ((452 - y) / 120).clamp(0.0, 1.0);

  void _starField(Canvas canvas, Size size, List<SkyStar> all) {
    canvas
      ..translate(0, shift)
      ..scale(scale);
    final r = math.Random(5);
    for (final (at, light) in StarMap.milkyWay(view.moment, view.latitude, view.longitude)) {
      for (var i = 0; i < 3; i++) {
        final c = at + Offset(r.nextDouble() * 36 - 18, r.nextDouble() * 36 - 18);
        final size = 34 + r.nextDouble() * 30;
        canvas.drawCircle(
          c,
          size,
          Paint()
            ..shader = ui.Gradient.radial(c, size, [
              _o(0xFFC9D3F2, 0.075 * light * _air(at.dy)),
              _o(0xFFC9D3F2, 0),
            ]),
        );
      }
      // Dust of stars too faint to be told apart.
      for (var i = 0; i < 16; i++) {
        final c = at + Offset(r.nextDouble() * 80 - 40, r.nextDouble() * 80 - 40);
        canvas.drawCircle(
          c,
          0.32,
          Paint()..color = _o(0xFFE6ECFF, r.nextDouble() * 0.5 * light * _air(c.dy)),
        );
      }
    }
    final top = -shift / scale;
    for (var i = 0; i < 420; i++) {
      final c = Offset(r.nextDouble() * 390, top + r.nextDouble() * (440 - top));
      canvas.drawCircle(
        c,
        0.34,
        Paint()..color = _o(0xFFFFFFFF, (0.1 + r.nextDouble() * 0.3) * _air(c.dy)),
      );
    }
    for (final s in all) {
      if (s.magnitude < 2.6) continue;
      final b = ((5.6 - s.magnitude) / 3).clamp(0.0, 1.0);
      canvas.drawCircle(
        s.position,
        0.42 + b * 0.55,
        Paint()..color = s.color.withValues(alpha: (0.35 + 0.6 * b) * _air(s.position.dy)),
      );
    }
  }

  void _meteor(Canvas canvas, double t, double light) {
    final m = Meteor.at(t);
    if (m == null) return;
    final way = Offset(math.cos(m.direction), math.sin(m.direction));
    final head = m.start + way * (m.length * m.progress);
    final shine = math.sin(math.pi * math.pow(m.progress, 0.7)) * light;
    final tail = head - way * math.min(m.length * m.progress, m.fireball ? 120 : 78);
    final side = Offset(-way.dy, way.dx) * (m.fireball ? 1.9 : 1.0);
    canvas.drawPath(
      Path()
        ..moveTo(tail.dx, tail.dy)
        ..lineTo(head.dx + side.dx, head.dy + side.dy)
        ..lineTo(head.dx - side.dx, head.dy - side.dy)
        ..close(),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(
          tail,
          head,
          [
            _o(0xFF9FC4FF, 0),
            _o(m.fireball ? 0xFFBFF3E4 : 0xFFDCE8FF, 0.45 * shine),
            _o(0xFFFFFFFF, shine),
          ],
          [0, 0.7, 1],
        ),
    );
    final glow = m.fireball ? 13.0 : 6.0;
    canvas
      ..drawCircle(
        head,
        glow,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(head, glow, [
            _o(m.fireball ? 0xFFCFFFEF : 0xFFE8F0FF, 0.7 * shine),
            _o(0xFFBFD8FF, 0),
          ]),
      )
      ..drawCircle(head, m.fireball ? 2.2 : 1.1, Paint()..color = _o(0xFFFFFFFF, shine));
  }

  void _moon(Canvas canvas, double way, double opacity) {
    const r = 24.0;
    final c = moonAt(way);
    final phase = view.moon;
    final hidden = switch (view.weather) {
      SkyWeather.rain || SkyWeather.snow => 0.35,
      SkyWeather.fog => 0.5,
      _ => 1.0,
    };
    final a = opacity * hidden;
    // Low over the horizon the moon is yellowish and larger to the eye.
    final low = 1 - (4 * way * (1 - way)).clamp(0.0, 1.0);
    final tint = Color.lerp(const Color(0xFFFFFFFF), const Color(0xFFFFCF8F), low * low)!;

    canvas
      ..save()
      ..translate(c.dx, c.dy);
    for (final (size, light) in const [(150.0, 0.16), (54.0, 0.34)]) {
      canvas.drawCircle(
        Offset.zero,
        size,
        Paint()
          ..blendMode = view.additive ? BlendMode.screen : BlendMode.srcOver
          ..shader = ui.Gradient.radial(Offset.zero, size, [
            Color.lerp(
              const Color(0xFFC6D6FF),
              tint,
              low,
            )!.withValues(alpha: light * phase.illuminated * a),
            _o(0xFFC6D6FF, 0),
          ]),
      );
    }

    // The face leans to one side when rising and to the other when setting.
    final south = view.latitude < 0;
    canvas
      ..rotate((way - 0.5) * 1.1 * (south ? -1 : 1) + (south ? math.pi : 0))
      ..scale(1 + low * 0.12);
    final box = Rect.fromCircle(center: Offset.zero, radius: r);
    final from = Rect.fromLTWH(0, 0, assets.moon.width.toDouble(), assets.moon.height.toDouble());
    void face(double alpha, Color color, [BlendMode mode = BlendMode.srcOver]) =>
        canvas.drawImageRect(
          assets.moon,
          from,
          box,
          Paint()
            ..blendMode = mode
            ..filterQuality = FilterQuality.medium
            ..colorFilter = ColorFilter.mode(
              color.withValues(alpha: alpha.clamp(0, 1)),
              BlendMode.modulate,
            ),
        );
    // Stars do not shine through the dark part; earthlight just shows it.
    canvas.drawCircle(
      Offset.zero,
      r - 0.4,
      Paint()
        ..color = Color.lerp(
          frame.top,
          frame.middle,
          (c.dy / 300).clamp(0, 1),
        )!.withValues(alpha: a * frame.night),
    );
    face(0.10 * a, const Color(0xFFB9C8EA));
    canvas
      ..clipPath(Path()..addOval(box.deflate(0.3)))
      ..saveLayer(box, Paint());
    canvas.drawPath(
      litPath(phase, r),
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.3),
    );
    face(a, tint, BlendMode.srcIn);
    canvas
      ..restore()
      ..restore();
  }

  /// Lit part of the disc (north up, seen from the northern hemisphere).
  /// A little larger than the disc outside, so that only the terminator is
  /// soft.
  static Path litPath(MoonPhase moon, double r, {double grow = 1.12}) {
    final rx = r * math.cos(2 * math.pi * moon.phase);
    final path = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final a = -math.pi / 2 + math.pi * i / steps; // outer rim, top → bottom
      final x = r * grow * math.cos(a) * (moon.waxing ? 1 : -1);
      final y = r * grow * math.sin(a);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    for (var i = steps; i >= 0; i--) {
      final a = -math.pi / 2 + math.pi * i / steps; // terminator back up
      path.lineTo(rx * math.cos(a) * (moon.waxing ? 1 : -1), r * math.sin(a));
    }
    return path..close();
  }

  // ── Day ──────────────────────────────────────────────────────────────

  /// Light of the sun near or under the horizon.
  void _glow(Canvas canvas) {
    final g =
        frame.golden *
        switch (view.weather) {
          SkyWeather.clear || SkyWeather.partly => 1.0,
          SkyWeather.cloudy => 0.85,
          SkyWeather.rain => 0.3,
          _ => 0.45,
        };
    if (g < 0.02) return;
    final way = frame.sun ?? ((frame.moon ?? 0) < 0.5 ? 1.0 : 0.0);
    final c = sunAt(way);
    canvas
      ..save()
      ..translate(c.dx, math.min(c.dy + 20, 430))
      ..scale(1.5, 0.8)
      ..drawCircle(
        Offset.zero,
        260,
        Paint()
          ..blendMode = view.additive ? BlendMode.screen : BlendMode.srcOver
          ..shader = ui.Gradient.radial(
            Offset.zero,
            260,
            [_o(0xFFFF8A45, 0.55 * g), _o(0xFFFF7A4A, 0.2 * g), _o(0xFFFF6A5A, 0)],
            [0, 0.45, 1],
          ),
      )
      ..restore();
  }

  void _sun(Canvas canvas, double way) {
    final c = sunAt(way);
    final high = (4 * way * (1 - way)).clamp(0.0, 1.0);
    final open = switch (view.weather) {
      SkyWeather.clear || SkyWeather.partly => 1.0,
      SkyWeather.cloudy => 0.55,
      SkyWeather.fog => 0.4,
      SkyWeather.snow => 0.25,
      SkyWeather.rain => 0.12,
    };
    final warm = Color.lerp(const Color(0xFFFF9A45), const Color(0xFFFFE9B8), high)!;
    final disc = Color.lerp(const Color(0xFFFFF0CC), const Color(0xFFFFFEF6), high)!;
    final blend = view.additive ? BlendMode.screen : BlendMode.srcOver;
    void halo(double r, List<double> alphas, List<double> stops) => canvas.drawCircle(
      c,
      r,
      Paint()
        ..blendMode = blend
        ..shader = ui.Gradient.radial(c, r, [
          for (final a in alphas) warm.withValues(alpha: a * open),
        ], stops),
    );
    halo(210, const [0.34, 0.13, 0.04, 0], const [0, 0.3, 0.6, 1]);
    halo(64, const [0.95, 0.5, 0.14, 0], const [0, 0.3, 0.6, 1]);
    final r = 17 - 3 * high;
    canvas
      ..drawCircle(
        c,
        r + 5,
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            r + 5,
            [disc.withValues(alpha: open), disc.withValues(alpha: 0)],
            [0.68, 1],
          ),
      )
      ..drawCircle(c, r, Paint()..color = disc.withValues(alpha: open));
  }

  void _clouds(Canvas canvas, Size size, double t) {
    final program = assets.clouds;
    if (program == null) return;
    final height = math.min(size.height, view.horizon + 30);
    final w = (size.width / cloudCoarseness).ceil(), h = (height / cloudCoarseness).ceil();
    final f = frame;
    final body = f.sun != null ? sunAt(f.sun!) : moonAt(f.moon ?? 0.5);
    final gloomy = view.weather == SkyWeather.rain || view.weather == SkyWeather.snow;
    Color c(int day, int golden, int night) =>
        Color.lerp(Color.lerp(Color(day), Color(golden), f.golden * 0.85)!, Color(night), f.night)!;
    final grey = view.weather == SkyWeather.cloudy || view.weather == SkyWeather.fog;
    final lit = gloomy
        ? c(0xFFC3CCD4, 0xFFDDA27E, 0xFF36425C)
        : grey
        ? c(0xFFEDF1F5, 0xFFFFB478, 0xFF4E5C7E)
        : c(0xFFFFFFFF, 0xFFFFBC80, 0xFF6C7CA3);
    final shade = gloomy
        ? c(0xFF6B7886, 0xFF6E5A66, 0xFF0B1220)
        : c(0xFF9FB3CB, 0xFF9A5C62, 0xFF141F3A);

    final key = (w, h, view.horizon, view.weather, body, lit, shade);
    if (cache.cloudsKey != key || (t - cache.cloudsAt).abs() > 0.09) {
      cache
        ..cloudsKey = key
        ..cloudsAt = t;
      final shader = program.fragmentShader();
      final values = [
        w.toDouble(), h.toDouble(), //
        t + _cloudsSince,
        coverOf(view.weather, t + _cloudsSince),
        body.dx / 390, (body.dy * scale + shift) / height,
        lit.r, lit.g, lit.b,
        shade.r, shade.g, shade.b,
        view.horizon / height,
      ];
      for (final (i, v) in values.indexed) {
        shader.setFloat(i, v);
      }
      final recorder = ui.PictureRecorder();
      Canvas(
        recorder,
      ).drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..shader = shader);
      final picture = recorder.endRecording();
      cache.clouds?.dispose();
      cache.clouds = picture.toImageSync(w, h);
      picture.dispose();
      shader.dispose();
    }
    canvas.drawImageRect(
      cache.clouds!,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Rect.fromLTWH(0, 0, size.width, height),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) => old.view != view || old.pixelRatio != pixelRatio;
}

/// Rain or snow, in front of everything.
class _FallPainter extends CustomPainter {
  _FallPainter({required this.snow, required this.scale, required this.height, required this.clock})
    : super(repaint: clock);

  final bool snow;
  final double scale;
  final double height;
  final ValueNotifier<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(3);
    final h = height + 40;
    final paint = Paint()
      ..strokeWidth = 1.0 * scale
      ..strokeCap = StrokeCap.round;
    if (snow) {
      _snow(canvas, size, r, h);
      return;
    }
    for (var i = 0; i < 120; i++) {
      final depth = 0.4 + r.nextDouble() * 0.6;
      final x0 = r.nextDouble() * (size.width + 60);
      final y = (r.nextDouble() * h + clock.value * 620 * depth * scale) % h - 20;
      paint.color = Color.fromRGBO(226, 238, 248, 0.34 * depth);
      final x = x0 - y * 0.1;
      canvas.drawLine(Offset(x, y), Offset(x - 2.2 * scale, y + 22 * depth * scale), paint);
    }
  }

  /// Many small far flakes, some nearer, a few large soft ones close by.
  void _snow(Canvas canvas, Size size, math.Random r, double h) {
    final t = clock.value;
    for (var i = 0; i < 190; i++) {
      final near = math.pow(r.nextDouble(), 2.6).toDouble();
      final speed = (22 + 62 * near) * scale;
      final x0 = r.nextDouble() * (size.width + 80);
      final phase = r.nextDouble() * 2 * math.pi;
      final y = (r.nextDouble() * h + t * speed) % h - 20;
      final sway =
          math.sin(t * (0.5 + 0.5 * near) + phase) * (6 + 16 * near) + math.sin(t * 0.23) * 14;
      final x = (x0 + sway * scale - y * 0.12) % (size.width + 80) - 40;
      final radius = (0.75 + 2.9 * near) * scale;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = Color.fromRGBO(244, 248, 255, 0.55 + 0.35 * (1 - (near - 0.5).abs() * 2))
          ..maskFilter = near > 0.45 ? MaskFilter.blur(BlurStyle.normal, radius * 0.45) : null,
      );
    }
  }

  @override
  bool shouldRepaint(_FallPainter old) =>
      old.snow != snow || old.scale != scale || old.height != height;
}

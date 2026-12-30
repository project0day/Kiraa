import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/theme_presets.dart';
import '../../core/models/app_models.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/sky.dart';
import 'sky_view.dart';

/// Background of the home screen: the living sky with the mosque, or the
/// user's gradient, color or photo, with the sun, moon and stars over it
/// unless they are switched off.
///
/// The scene was drawn 390 wide with the horizon at 440; [horizon] is where
/// the prayer sheet begins on this screen.
class HomeBackdrop extends StatelessWidget {
  const HomeBackdrop({
    super.key,
    required this.settings,
    required this.frame,
    required this.moon,
    required this.horizon,
    this.weather = SkyWeather.clear,
    required this.moment,
    required this.latitude,
    required this.longitude,
    this.animate = true,
    this.onFrame,
  });

  static const double sceneWidth = 390;
  static const double sceneHorizon = 440;

  final SettingsState settings;
  final SkyFrame frame;
  final MoonPhase moon;
  final double horizon;
  final SkyWeather weather;

  /// When and where: decides which stars are up.
  final DateTime moment;
  final double latitude;
  final double longitude;

  /// Twinkling, shooting stars, drifting clouds and rain.
  final bool animate;

  /// Called whenever the sky moves on.
  final VoidCallback? onFrame;

  /// Height of the prayer sheet visible without scrolling: next prayer,
  /// tiles, date.
  static const double _sheetPart = 338;

  /// The own photo goes on a little behind the round corners of the sheet.
  static const double photoOverlap = 36;

  /// Where the sheet begins on the home screen. It shows the whole schedule above the floating
  /// bar; on short screens the picture keeps its room and the sheet scrolls.
  static double horizonOf(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final horizon = math.min(
      math.max(screen.height - bottom - _sheetPart, 372 * screen.width / sceneWidth),
      screen.height * 0.62,
    );
    _onHome = (screen, horizon);
    return horizon;
  }

  static (Size, double)? _onHome;

  /// The same for a screen without the floating bar, which only the home
  /// screen can measure.
  static double homeHorizon(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final seen = _onHome;
    return seen != null && seen.$1 == screen ? seen.$2 : screen.height * 0.5;
  }

  static bool isLive(SettingsState s) => s.bgStyle == BgStyle.sky || s.liveSky;

  /// Whether text and icons over the upper part should be light.
  static bool isDark(SettingsState s, KiraPalette kira, SkyFrame frame) => switch (s.bgStyle) {
    BgStyle.sky || BgStyle.photo => true,
    BgStyle.solid => _dim(solidColor(s, kira), s, frame).computeLuminance() < 0.4,
    BgStyle.gradient =>
      _dim(
            Color.lerp(gradientColors(s, kira).$1, gradientColors(s, kira).$2, 0.2)!,
            s,
            frame,
          ).computeLuminance() <
          0.4,
  };

  static Color _dim(Color c, SettingsState s, SkyFrame f) =>
      isLive(s) ? Color.lerp(c, _nightTint, f.night * _nightVeil)! : c;

  static const Color _nightTint = Color(0xFF050B1E);
  static const double _nightVeil = 0.66;

  static (Color, Color) gradientColors(SettingsState s, KiraPalette kira) => (
    s.bgGradTop == null ? kira.bgTop : Color(s.bgGradTop!),
    s.bgGradBottom == null ? kira.bgBottom : Color(s.bgGradBottom!),
  );

  static Color solidColor(SettingsState s, KiraPalette kira) => s.bgSolid != null
      ? Color(s.bgSolid!)
      : Color.lerp(kira.bgTop, kira.bgBottom, ThemePreset.solidSteps[s.solidStep])!;

  static bool hasOwnPhoto(SettingsState s) =>
      s.customBgPath != null && File(s.customBgPath!).existsSync();

  /// The user's photo as they placed it.
  static Widget ownPhoto(SettingsState s, Color fallback) {
    final f = s.photoFrame;
    final at = Alignment(f.x, f.y);
    return ClipRect(
      child: Transform.scale(
        scale: f.zoom,
        alignment: at,
        child: Image.file(
          File(s.customBgPath!),
          fit: BoxFit.cover,
          alignment: at,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => ColoredBox(color: fallback),
        ),
      ),
    );
  }

  static ImageProvider? _standardPhoto(SettingsState s) {
    final asset = s.standardBg.asset;
    return asset == null ? null : AssetImage(asset);
  }

  @override
  Widget build(BuildContext context) {
    final kira = context.kira;
    final live = isLive(settings);
    final sky = settings.bgStyle == BgStyle.sky;

    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / sceneWidth;
        final shift = horizon - sceneHorizon * scale;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: _base(kira)),
            if (live && !sky) Positioned.fill(child: _veil()),
            if (live)
              Positioned.fill(
                child: _behindBuildings(
                  SkyView(
                    frame: frame,
                    moon: moon,
                    weather: weather,
                    moment: moment,
                    latitude: latitude,
                    longitude: longitude,
                    horizon: horizon,
                    scale: scale,
                  onFrame: onFrame,
                    animate: animate && !MediaQuery.disableAnimationsOf(context),
                    additive: sky || isDark(settings, kira, frame),
                    foreground: sky && settings.mosque
                        ? Stack(
                            children: [
                              Positioned(
                                left: 0,
                                top: shift + settings.mosqueArt.top * scale,
                                width: box.maxWidth,
                                child: RepaintBoundary(child: _mosque()),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Over a photo the stars and clouds thin out downwards, where buildings
  /// usually stand.
  Widget _behindBuildings(Widget sky) => settings.bgStyle != BgStyle.photo
      ? sky
      : ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
            stops: [0.34, 0.62],
          ).createShader(Rect.fromLTWH(0, 0, r.width, horizon)),
          child: sky,
        );

  /// A photo keeps more of its own light at night.
  double get _dark => settings.bgStyle == BgStyle.photo ? 0.7 : 1;

  Widget _base(KiraPalette kira) {
    switch (settings.bgStyle) {
      case BgStyle.sky:
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [frame.top, frame.middle, frame.bottom],
              stops: const [0, 0.3, 0.55],
            ),
          ),
        );
      case BgStyle.solid:
        return ColoredBox(color: solidColor(settings, kira));
      case BgStyle.gradient:
        final (a, b) = gradientColors(settings, kira);
        return DecoratedBox(
          decoration: BoxDecoration(gradient: settings.gradientShape.build(a, b)),
        );
      case BgStyle.photo:
        final own = hasOwnPhoto(settings);
        final image = _standardPhoto(settings);
        final plain = solidColor(settings, kira);
        if (!own && image == null) return ColoredBox(color: plain);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (own) ...[
              ColoredBox(color: plain),
              // Only the part over the sheet is ever seen: the photo fills
              // that, not the whole screen.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: horizon + photoOverlap,
                child: ownPhoto(settings, plain),
              ),
            ] else
              Image(
                image: ResizeImage.resizeIfNeeded(1440, null, image!),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => ColoredBox(color: plain),
              ),
            // Keeps the status bar readable on a white picture.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x73000000), Color(0x00000000)],
                  stops: [0, 0.2],
                ),
              ),
            ),
          ],
        );
    }
  }

  /// Evening light and darkness over the user's own background.
  Widget _veil() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.55],
        colors: [
          Color.lerp(
            frame.middle,
            _nightTint,
            frame.night,
          )!.withValues(alpha: math.max(frame.golden * 0.28, frame.night * _nightVeil * _dark)),
          Color.lerp(
            frame.bottom,
            _nightTint,
            frame.night,
          )!.withValues(alpha: math.max(frame.golden * 0.55, frame.night * 0.5 * _dark)),
        ],
      ),
    ),
  );

  /// By day the building takes the light of the hour, in the evening its own
  /// lights come on.
  Widget _mosque() {
    final golden = frame.golden * (1 - frame.night);
    // Buildings go dark sooner than the sky behind them.
    final night = 1 - math.pow(1 - frame.night, 2.2).toDouble();
    final dull = switch (weather) {
      SkyWeather.clear => 0.0,
      SkyWeather.partly => 0.25,
      SkyWeather.cloudy || SkyWeather.fog => 0.7,
      SkyWeather.rain || SkyWeather.snow => 1.0,
    };
    Widget picture(String asset, List<double> light, [double opacity = 1]) => ColorFiltered(
      colorFilter: ColorFilter.matrix(light),
      child: Image.asset(
        asset,
        fit: BoxFit.fitWidth,
        filterQuality: FilterQuality.medium,
        opacity: opacity < 1 ? AlwaysStoppedAnimation(opacity) : null,
        gaplessPlayback: true,
      ),
    );
    const day = Color.from(alpha: 1, red: 1, green: 1, blue: 1);
    const evening = Color.from(alpha: 1, red: 1, green: 0.78, blue: 0.62);
    const moonlit = Color.from(alpha: 1, red: 0.3, green: 0.36, blue: 0.52);
    final tint = Color.lerp(Color.lerp(day, evening, golden)!, moonlit, night)!;
    final art = settings.mosqueArt;
    return Stack(
      children: [
        if (night < 0.99)
          picture(art.day, _photoLight(1 - 0.35 * dull, 1.04 - 0.24 * dull, tint)),
        if (night > 0.01) picture(art.night, _photoLight(1, 1 - 0.12 * dull, day), night),
      ],
    );
  }

  /// Saturation, then brightness and tint.
  static List<double> _photoLight(double s, double b, Color tint) {
    const r = 0.2126, g = 0.7152, l = 0.0722;
    double on(double w, double t) => (w * (1 - s) + s) * b * t;
    double off(double w, double t) => w * (1 - s) * b * t;
    final Color(r: tr, g: tg, b: tb) = tint;
    return [
      on(r, tr), off(g, tr), off(l, tr), 0, 0, //
      off(r, tg), on(g, tg), off(l, tg), 0, 0,
      off(r, tb), off(g, tb), on(l, tb), 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

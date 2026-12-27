import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/weather_provider.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/sky.dart';
import '../../shared/widgets/home_backdrop.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/sky_view.dart';

/// Places the user's photo on the home screen: the real sky and moon are
/// shown over it while it is dragged and pinched. Pops the [PhotoFrame],
/// or null when cancelled.
class PhotoFrameScreen extends ConsumerStatefulWidget {
  const PhotoFrameScreen({super.key, required this.path, this.initial = const PhotoFrame()});

  final String path;
  final PhotoFrame initial;

  @override
  ConsumerState<PhotoFrameScreen> createState() => _PhotoFrameScreenState();
}

class _PhotoFrameScreenState extends ConsumerState<PhotoFrameScreen> {
  late PhotoFrame _photo = widget.initial;
  late final ImageStream _stream;
  late final ImageStreamListener _listener;
  Size? _image;
  bool _failed = false;
  Offset _last = Offset.zero;
  double _zoomAtStart = 1;

  @override
  void initState() {
    super.initState();
    _listener = ImageStreamListener(
      (info, _) {
        final size = Size(info.image.width.toDouble(), info.image.height.toDouble());
        info.dispose();
        if (mounted) setState(() => _image = size);
      },
      onError: (_, _) {
        if (mounted) setState(() => _failed = true);
      },
    );
    _stream = FileImage(File(widget.path)).resolve(ImageConfiguration.empty)
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream.removeListener(_listener);
    super.dispose();
  }

  void _move(ScaleUpdateDetails d, Size window) {
    final image = _image;
    if (image == null) return;
    setState(() {
      _photo = _photo.moved(
        image: image,
        window: window,
        from: _last,
        to: d.localFocalPoint,
        zoom: _zoomAtStart * d.scale,
      );
      _last = d.localFocalPoint;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final kira = context.kira;
    final prayer = ref.watch(prayerProvider);
    final weather = ref.watch(weatherProvider)?.sky ?? SkyWeather.clear;
    final place = prayer.location;
    final live = place != null && prayer.today.isNotEmpty;
    final now = prayer.locationNow ?? DateTime.now();
    final settings = ref
        .watch(settingsProvider)
        .copyWith(
          bgStyle: BgStyle.photo,
          customBgPath: widget.path,
          photoFrame: _photo,
          liveSky: live ? null : false,
        );
    final screen = MediaQuery.sizeOf(context);
    final horizon = HomeBackdrop.homeHorizon(context);
    final window = Size(screen.width, horizon + HomeBackdrop.photoOverlap);
    final scale = screen.width / HomeBackdrop.sceneWidth;
    final top =
        SkyPainter.moonAt(0.5) * scale +
        Offset(0, horizon - HomeBackdrop.sceneHorizon * scale);
    final ring = 30 * scale;

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: kira.bgTop,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (d) {
            _last = d.localFocalPoint;
            _zoomAtStart = _photo.zoom;
          },
          onScaleUpdate: (d) => _move(d, window),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (live)
                HomeBackdrop(
                  settings: settings,
                  frame: SkyFrame.at(
                    now.hour * 60 + now.minute + now.second / 60,
                    SkyFrame.minutes(prayer.today),
                    weather: weather,
                  ),
                  moon: MoonPhase.at(now),
                  horizon: horizon,
                  weather: weather,
                  moment: now,
                  latitude: place.lat,
                  longitude: place.lng,
                )
              else
                Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox.fromSize(
                    size: window,
                    child: HomeBackdrop.ownPhoto(settings, kira.bgTop),
                  ),
                ),
              // Where the moon stands at its highest.
              if (HomeBackdrop.isLive(settings))
                Positioned(
                  left: top.dx - ring,
                  top: top.dy - ring,
                  width: ring * 2,
                  height: ring * 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x99FFFFFF), width: 1.5),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: horizon,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: kira.bgTop,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    border: Border(
                      top: BorderSide(color: kira.accentGold.withValues(alpha: 0.55)),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    s.photoFrameTitle,
                                    style: AppStyles.body(context, 20, w: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _failed ? s.photoFrameError : s.photoFrameHint,
                                    style: AppStyles.muted(context, 15, h: 1.45),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                                    minimumSize: const Size.fromHeight(52),
                                  ),
                                  child: Text(s.cancel),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GoldButton(
                                  label: s.confirm,
                                  height: 52,
                                  enabled: _image != null && !_failed,
                                  onTap: () => Navigator.of(context).pop(_photo),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

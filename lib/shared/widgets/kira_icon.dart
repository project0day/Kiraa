import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icon set: Phosphor Icons, duotone weight (MIT, phosphoricons.com).
/// Bold/fill weights are used for small controls that need more contrast.
class KiraIcons {
  KiraIcons._();

  static const String alarm = 'assets/icons/alarm-duotone.svg';
  static const String article = 'assets/icons/article-duotone.svg';
  static const String battery = 'assets/icons/battery-charging-duotone.svg';
  static const String bell = 'assets/icons/bell-ringing-duotone.svg';
  static const String bellOff = 'assets/icons/bell-slash-duotone.svg';
  static const String bookmark = 'assets/icons/bookmark-simple-duotone.svg';
  static const String calculator = 'assets/icons/calculator-duotone.svg';
  static const String calendar = 'assets/icons/calendar-star-duotone.svg';
  static const String checkCircle = 'assets/icons/check-circle-duotone.svg';
  static const String circleHalf = 'assets/icons/circle-half-duotone.svg';
  static const String city = 'assets/icons/buildings-duotone.svg';
  static const String clock = 'assets/icons/clock-duotone.svg';
  static const String cloudOff = 'assets/icons/cloud-slash-duotone.svg';
  static const String coffee = 'assets/icons/coffee-duotone.svg';
  static const String copy = 'assets/icons/copy-duotone.svg';
  static const String wallet = 'assets/icons/wallet-duotone.svg';
  static const String compass = 'assets/icons/compass-duotone.svg';
  static const String countdown = 'assets/icons/clock-countdown-duotone.svg';
  static const String crosshair = 'assets/icons/crosshair-duotone.svg';
  static const String dropper = 'assets/icons/eyedropper-duotone.svg';
  static const String fajr = 'assets/icons/cloud-moon-duotone.svg';
  static const String sunrise = 'assets/icons/sun-horizon-duotone.svg';
  static const String dhuhr = 'assets/icons/sun-duotone.svg';
  static const String asr = 'assets/icons/cloud-sun-duotone.svg';
  static const String maghrib = 'assets/icons/moon-duotone.svg';
  static const String isha = 'assets/icons/moon-stars-duotone.svg';
  static const String cloud = 'assets/icons/cloud-duotone.svg';
  static const String rain = 'assets/icons/cloud-rain-duotone.svg';
  static const String snow = 'assets/icons/cloud-snow-duotone.svg';
  static const String fog = 'assets/icons/cloud-fog-duotone.svg';
  static const String storm = 'assets/icons/cloud-lightning-duotone.svg';
  static const String gear = 'assets/icons/gear-six-duotone.svg';
  static const String gradient = 'assets/icons/gradient-duotone.svg';
  static const String image = 'assets/icons/image-duotone.svg';
  static const String images = 'assets/icons/images-duotone.svg';
  static const String info = 'assets/icons/info-duotone.svg';
  static const String list = 'assets/icons/list-dashes-duotone.svg';
  static const String map = 'assets/icons/map-trifold-duotone.svg';
  static const String moon = 'assets/icons/moon-duotone.svg';
  static const String mosque = 'assets/icons/mosque-duotone.svg';
  static const String paintBucket = 'assets/icons/paint-bucket-duotone.svg';
  static const String palette = 'assets/icons/palette-duotone.svg';
  static const String pin = 'assets/icons/map-pin-duotone.svg';
  static const String pinOff = 'assets/icons/map-pin-line-duotone.svg';
  static const String quran = 'assets/icons/book-open-text-duotone.svg';
  static const String reciter = 'assets/icons/user-sound-duotone.svg';
  static const String refresh = 'assets/icons/arrows-clockwise-duotone.svg';
  static const String reset = 'assets/icons/arrow-counter-clockwise-duotone.svg';
  static const String seal = 'assets/icons/seal-check-duotone.svg';
  static const String sliders = 'assets/icons/sliders-horizontal-duotone.svg';
  static const String speaker = 'assets/icons/speaker-high-duotone.svg';
  static const String star = 'assets/icons/star-four-duotone.svg';
  static const String sun = 'assets/icons/sun-duotone.svg';
  static const String textSize = 'assets/icons/text-aa-duotone.svg';
  static const String translate = 'assets/icons/translate-duotone.svg';
  static const String vibrate = 'assets/icons/vibrate-duotone.svg';
  static const String waveform = 'assets/icons/waveform-duotone.svg';
  static const String widgets = 'assets/icons/squares-four-duotone.svg';
  static const String wifiOff = 'assets/icons/wifi-slash-duotone.svg';
  static const String timer = 'assets/icons/timer-duotone.svg';
  static const String back = 'assets/icons/caret-left-bold.svg';
  static const String next = 'assets/icons/caret-right-bold.svg';
  static const String download = 'assets/icons/download-simple-duotone.svg';
  static const String repeat = 'assets/icons/repeat-duotone.svg';
  static const String trash = 'assets/icons/trash-duotone.svg';
  static const String route = 'assets/icons/navigation-arrow-duotone.svg';
  static const String stop = 'assets/icons/stop-circle-duotone.svg';
  static const String memorize = 'assets/icons/brain-duotone.svg';
  static const String beads = 'assets/icons/beads-duotone.svg';
  static const String check = 'assets/icons/check-bold.svg';
  static const String close = 'assets/icons/x-bold.svg';
  static const String minus = 'assets/icons/minus-bold.svg';
  static const String plus = 'assets/icons/plus-bold.svg';
  static const String search = 'assets/icons/magnifying-glass-bold.svg';
  static const String play = 'assets/icons/play-fill.svg';
  static const String pause = 'assets/icons/pause-fill.svg';
  static const String skipBack = 'assets/icons/skip-back-fill.svg';
  static const String skipForward = 'assets/icons/skip-forward-fill.svg';

  /// Full-color artwork — draw it with [SvgPicture], not [KiraIcon].
  static const String kaaba = 'assets/icons/kaaba.svg';
}

/// Drop-in replacement for [Icon] drawing an SVG from [KiraIcons]:
/// same defaults (IconTheme size/color) and same layout behaviour.
class KiraIcon extends StatelessWidget {
  const KiraIcon(this.asset, {super.key, this.size, this.color, this.semanticLabel});

  final String asset;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      width: s,
      height: s,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: s,
          height: s,
          colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
          // Arrows point the other way in a right-to-left language.
          matchTextDirection: asset == KiraIcons.next || asset == KiraIcons.back,
          semanticsLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
        ),
      ),
    );
  }
}

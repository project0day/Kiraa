/// Asset paths + the closed set of standard background options.
class AppAssets {
  AppAssets._();

  // Images
  static const String moon = 'assets/images/moon.webp';
  static const String stars = 'assets/data/stars.json';
  static const String cloudShader = 'shaders/clouds.frag';
  static const String onboarding1 = 'assets/images/onboarding_1.jpg';
  static const String onboarding2 = 'assets/images/onboarding_2.jpg';
  static const String onboarding3 = 'assets/images/onboarding_3.jpg';
  static const String homeBg = 'assets/images/home_bg.jpg';
  static const String quoteBg = 'assets/images/quote_bg.jpg';
  static const String playerCover = 'assets/images/player_cover.jpg';
  static const String playerBg = 'assets/images/player_bg.jpg';
  static const String bgKaaba = 'assets/images/bg_kaaba.jpg';
  static const String bgNight = 'assets/images/bg_night.jpg';
  static const String bgDesert = 'assets/images/bg_desert.jpg';
  static const String bgArch = 'assets/images/bg_arch.jpg';
  static const String qiblaKaaba = 'assets/images/qibla_kaaba.jpg';

  // Data
  static const String quranData = 'assets/data/quran_uthmani.json';

  /// The Kaaba (Qibla) coordinates — 21°25′21″N 39°49′31″E (Masjid al-Haram).
  static const double kaabaLat = 21.4224779;
  static const double kaabaLng = 39.8251832;
}

/// The building in front of the living sky, cut out of its photo: by day and
/// with its lights on. [top] is where the picture begins in the 390 wide
/// scene of the home screen.
enum MosqueArt {
  palm(46),
  lake(94),
  court(92);

  const MosqueArt(this.top);

  final double top;

  String get day => 'assets/images/mosque_${name}_day.webp';
  String get night => 'assets/images/mosque_${name}_night.webp';
}

/// A standard background choice. The ONLY backgrounds the app offers,
/// plus one optional user photo (see CustomBackground usage).
enum StandardBg { none, emeraldNight, kaaba, nightMosque, desert, arches }

extension StandardBgX on StandardBg {
  /// Returns the asset path, or null for [StandardBg.none].
  String? get asset {
    switch (this) {
      case StandardBg.emeraldNight:
        return AppAssets.homeBg;
      case StandardBg.kaaba:
        return AppAssets.bgKaaba;
      case StandardBg.nightMosque:
        return AppAssets.bgNight;
      case StandardBg.desert:
        return AppAssets.bgDesert;
      case StandardBg.arches:
        return AppAssets.bgArch;
      case StandardBg.none:
        return null;
    }
  }

  /// Preview thumbnails for the Appearance picker.
  String get thumb {
    switch (this) {
      case StandardBg.emeraldNight:
        return AppAssets.homeBg;
      case StandardBg.kaaba:
        return AppAssets.bgKaaba;
      case StandardBg.nightMosque:
        return AppAssets.bgNight;
      case StandardBg.desert:
        return AppAssets.bgDesert;
      case StandardBg.arches:
        return AppAssets.bgArch;
      case StandardBg.none:
        return '';
    }
  }

  String labelKey(StandardBg b) {
    switch (b) {
      case StandardBg.none:
        return 'bgNone';
      case StandardBg.emeraldNight:
        return 'bgDefault';
      case StandardBg.kaaba:
        return 'bgKaaba';
      case StandardBg.nightMosque:
        return 'bgNight';
      case StandardBg.desert:
        return 'bgDesert';
      case StandardBg.arches:
        return 'bgArch';
    }
  }
}

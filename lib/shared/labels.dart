import '../core/l10n/app_localizations.dart';
import '../core/constants/theme_presets.dart';
import '../core/models/app_models.dart';
import '../core/services/sky.dart';
import '../core/services/weather_service.dart';
import 'widgets/kira_icon.dart';

/// Localized names, calligraphic Arabic names and icons of the slots.
String prayerName(S s, PrayerId id) => switch (id) {
  PrayerId.fajr => s.prayerFajr,
  PrayerId.sunrise => s.prayerSunrise,
  PrayerId.dhuhr => s.prayerDhuhr,
  PrayerId.asr => s.prayerAsr,
  PrayerId.maghrib => s.prayerMaghrib,
  PrayerId.isha => s.prayerIsha,
};

/// The noon prayer of a Friday is the Jumu'ah.
String prayerNameOn(S s, PrayerId id, DateTime day) =>
    id == PrayerId.dhuhr && day.weekday == DateTime.friday ? s.prayerJumua : prayerName(s, id);

String prayerNameArabic(PrayerId id) => switch (id) {
  PrayerId.fajr => 'الفجر',
  PrayerId.sunrise => 'الشروق',
  PrayerId.dhuhr => 'الظهر',
  PrayerId.asr => 'العصر',
  PrayerId.maghrib => 'المغرب',
  PrayerId.isha => 'العشاء',
};

String prayerIcon(PrayerId id) => switch (id) {
  PrayerId.fajr => KiraIcons.fajr,
  PrayerId.sunrise => KiraIcons.sunrise,
  PrayerId.dhuhr => KiraIcons.dhuhr,
  PrayerId.asr => KiraIcons.asr,
  PrayerId.maghrib => KiraIcons.maghrib,
  PrayerId.isha => KiraIcons.isha,
};

String methodName(S s, CalcMethod m) => switch (m) {
  CalcMethod.mwl => s.methodMWL,
  CalcMethod.isna => s.methodISNA,
  CalcMethod.egypt => s.methodEgypt,
  CalcMethod.makkah => s.methodMakkah,
  CalcMethod.karachi => s.methodKarachi,
  CalcMethod.tehran => s.methodTehran,
  CalcMethod.dubai => s.methodDubai,
  CalcMethod.kuwait => s.methodKuwait,
  CalcMethod.qatar => s.methodQatar,
  CalcMethod.singapore => s.methodSingapore,
  CalcMethod.turkey => s.methodTurkey,
  CalcMethod.france => s.methodFrance,
  CalcMethod.russia => s.methodRussia,
  CalcMethod.morocco => s.methodMorocco,
};

String formatHm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String presetName(S s, ThemePreset p) => switch (p) {
  ThemePreset.emerald => s.presetEmerald,
  ThemePreset.midnight => s.presetMidnight,
  ThemePreset.lagoon => s.presetLagoon,
  ThemePreset.garnet => s.presetGarnet,
  ThemePreset.graphite => s.presetGraphite,
  ThemePreset.sand => s.presetSand,
  ThemePreset.dawn => s.presetDawn,
  ThemePreset.mint => s.presetMint,
};

String shapeName(S s, GradientShape g) => switch (g) {
  GradientShape.top => s.shapeTop,
  GradientShape.bottom => s.shapeBottom,
  GradientShape.corner => s.shapeCorner,
  GradientShape.glow => s.shapeGlow,
  GradientShape.soft => s.shapeSoft,
};

String weatherName(S s, WeatherKind k) => switch (k) {
  WeatherKind.clear => s.weatherClear,
  WeatherKind.partly => s.weatherPartly,
  WeatherKind.cloudy => s.weatherCloudy,
  WeatherKind.fog => s.weatherFog,
  WeatherKind.rain => s.weatherRain,
  WeatherKind.snow => s.weatherSnow,
  WeatherKind.storm => s.weatherStorm,
};

String weatherIcon(WeatherKind k, {required bool night}) => switch (k) {
  WeatherKind.clear => night ? KiraIcons.isha : KiraIcons.sun,
  WeatherKind.partly => night ? KiraIcons.fajr : KiraIcons.asr,
  WeatherKind.cloudy => KiraIcons.cloud,
  WeatherKind.fog => KiraIcons.fog,
  WeatherKind.rain => KiraIcons.rain,
  WeatherKind.snow => KiraIcons.snow,
  WeatherKind.storm => KiraIcons.storm,
};

/// Name of the phase; the four exact ones hold for about a day each side.
String moonName(S s, MoonPhase m) => switch (m.phase) {
  < 0.034 || > 0.966 => s.moonNew,
  < 0.216 => s.moonWaxingCrescent,
  < 0.284 => s.moonFirstQuarter,
  < 0.466 => s.moonWaxingGibbous,
  <= 0.534 => s.moonFull,
  < 0.716 => s.moonWaningGibbous,
  < 0.784 => s.moonLastQuarter,
  _ => s.moonWaningCrescent,
};

/// "осталось 1 ч 51 мин", rounded up so it never reads zero too early.
String timeLeft(S s, Duration left) {
  final minutes = left.isNegative ? 0 : (left.inSeconds / 60).ceil();
  return minutes >= 60 ? s.leftHm(minutes ~/ 60, minutes % 60) : s.leftM(minutes);
}

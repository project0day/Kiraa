// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'Your prayers. Your path. Your peace.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get retry => 'Retry';

  @override
  String get back => 'Back';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get done => 'Done';

  @override
  String get skip => 'Skip';

  @override
  String get onboardingTitle1 => 'Welcome to KIRAA';

  @override
  String get onboardingBody1 =>
      'Accurate prayer times for your location, calculated in real time — wherever you are in the world.';

  @override
  String get onboardingTitle2 => 'Find your Qibla';

  @override
  String get onboardingBody2 =>
      'A precise compass and an interactive map always show you the direction of the Kaaba.';

  @override
  String get onboardingTitle3 => 'The Quran, with you';

  @override
  String get onboardingBody3 =>
      'Read the Quran in elegant Uthmani script and listen to beautiful recitations.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingNext => 'Next';

  @override
  String get locTitle => 'Choose your location';

  @override
  String get locSubtitle =>
      'KIRAA uses your location to calculate accurate prayer times.';

  @override
  String get locAutoBtn => 'Use my current location';

  @override
  String get locAutoDesc => 'Precise detection via GPS';

  @override
  String get locOr => 'or';

  @override
  String get locManualBtn => 'Choose a city';

  @override
  String get locSearchHint => 'Search a city…';

  @override
  String get locUseCityBtn => 'Use this city';

  @override
  String get locLocating => 'Locating…';

  @override
  String get locPermissionDeniedTitle => 'Location unavailable';

  @override
  String get locPermissionDeniedBody =>
      'KIRAA could not access your location. You can choose your city manually — prayer times will be calculated for its coordinates.';

  @override
  String get locOpenSettings => 'Open settings';

  @override
  String get locServiceOffBody =>
      'Location services are disabled. Enable them or choose your city manually.';

  @override
  String get locPickCityTitle => 'Select a city';

  @override
  String get locDetected => 'Location detected';

  @override
  String get tabHome => 'Prayers';

  @override
  String get tabQibla => 'Qibla';

  @override
  String get tabQuran => 'Quran';

  @override
  String get nextPrayerLabel => 'Next prayer';

  @override
  String countdownHM(int h, int m) {
    return '${h}h ${m}min';
  }

  @override
  String get todayPrayers => 'Today\'s prayers';

  @override
  String get viewSchedule => 'View schedule';

  @override
  String get verseOfDay => 'Verse of the day';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerPassed => 'Passed';

  @override
  String get prayerCurrent => 'Now';

  @override
  String get scheduleTitle => 'Prayer schedule';

  @override
  String get scheduleLocation => 'Location';

  @override
  String get scheduleMethod => 'Calculation method';

  @override
  String get scheduleAsr => 'Asr calculation';

  @override
  String get madhabStandard => 'Standard (Shafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get scheduleTimezone => 'Time zone';

  @override
  String get sunriseNote =>
      'Sunrise is not a prayer — it marks the end of the Fajr prayer window.';

  @override
  String get methodMWL => 'Muslim World League';

  @override
  String get methodISNA => 'Islamic Society of North America (ISNA)';

  @override
  String get methodEgypt => 'Egyptian General Authority of Survey';

  @override
  String get methodMakkah => 'Umm al-Qura, Makkah';

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodTehran => 'Institute of Geophysics, Tehran';

  @override
  String get methodJafari => 'Shia Ithna Ashari, Jafari';

  @override
  String get methodDubai => 'Dubai (UAE)';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Diyanet, Turkey';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String get qiblaInstructions =>
      'Hold your phone flat and turn until the Kaaba sits under the top marker';

  @override
  String get qiblaAlignedMsg => 'Aligned with the Qibla';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° from North';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km km from the Kaaba';
  }

  @override
  String get qiblaOpenMap => 'Show on map';

  @override
  String get qiblaMapTitle => 'Qibla direction';

  @override
  String get qiblaYourLocation => 'Your location';

  @override
  String get qiblaKaabaLoc => 'Kaaba, Makkah';

  @override
  String get qiblaCompassUnavailable => 'Compass unavailable';

  @override
  String get qiblaCompassUnavailableBody =>
      'Your device does not provide a compass sensor. Use the map to find the Qibla direction.';

  @override
  String qiblaAccuracy(String acc) {
    return 'Accuracy: $acc°';
  }

  @override
  String get quranTitle => 'Quran';

  @override
  String get quranSearchHint => 'Search a surah…';

  @override
  String surahVerses(int n) {
    return '$n verses';
  }

  @override
  String get surahMeccan => 'Meccan';

  @override
  String get surahMedinan => 'Medinan';

  @override
  String get openReader => 'Read';

  @override
  String get openPlayer => 'Listen';

  @override
  String get basmalah =>
      'In the name of Allah, the Most Gracious, the Most Merciful';

  @override
  String verseLabel(int n) {
    return 'Verse $n';
  }

  @override
  String get fontSizeLabel => 'Text size';

  @override
  String get readerHint => 'Tap a verse to bookmark your reading';

  @override
  String get playerTitle => 'Quran recitation';

  @override
  String get reciterLabel => 'Reciter';

  @override
  String get playingLabel => 'Playing';

  @override
  String get pausedLabel => 'Paused';

  @override
  String get bufferingLabel => 'Buffering…';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get completedLabel => 'Completed';

  @override
  String get errorLabel => 'Playback error';

  @override
  String get errorNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorServer => 'Audio server unreachable. Try again in a moment.';

  @override
  String get errorFormat => 'Audio format not supported by this device.';

  @override
  String get errorNotFound =>
      'This recitation file is unavailable. Try another surah.';

  @override
  String get playerNote =>
      'Audio is streamed online — quality adapts to your connection.';

  @override
  String get prevSurah => 'Previous surah';

  @override
  String get nextSurah => 'Next surah';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get aboutLabel => 'About';

  @override
  String get calcMethodLabel => 'Calculation method';

  @override
  String get asrMadhabLabel => 'Asr calculation';

  @override
  String get locationLabel => 'Location';

  @override
  String get changeLocationBtn => 'Change location';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeModeLabel => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get customBgTitle => 'Custom background';

  @override
  String get customBgSubtitle => 'Use your own photo as the app background';

  @override
  String get customBgChooseBtn => 'Choose a photo';

  @override
  String get customBgReplaceBtn => 'Replace photo';

  @override
  String get customBgActiveBadge => 'Active';

  @override
  String get standardBgTitle => 'Standard backgrounds';

  @override
  String get bgNone => 'Plain color';

  @override
  String get bgDefault => 'Emerald night';

  @override
  String get bgKaaba => 'The Kaaba';

  @override
  String get bgNight => 'Illuminated mosque';

  @override
  String get bgDesert => 'Desert dunes';

  @override
  String get bgArch => 'Moorish arches';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notifMasterLabel => 'Prayer reminders';

  @override
  String get notifMasterDesc =>
      'Show a notification and vibrate at each prayer time';

  @override
  String get preRemindersLabel => 'Advance reminders';

  @override
  String get pre15Label => '15 minutes before';

  @override
  String get pre15Desc => 'Prepare for the upcoming prayer';

  @override
  String get pre30Label => '30 minutes before';

  @override
  String get pre30Desc => 'Advance notice';

  @override
  String get soundTestLabel => 'Test notification sound';

  @override
  String get vibrationTestLabel => 'Test vibration';

  @override
  String get testNotifTitle => 'Prayer reminder';

  @override
  String get testNotifBody =>
      'This is how KIRAA will notify you at prayer time.';

  @override
  String get testVibrationBody =>
      'This notification carries the vibration pattern used at prayer time.';

  @override
  String get exactAlarmHint =>
      'For reminders to fire at the exact minute, allow KIRAA to set alarms and reminders in the system settings.';

  @override
  String get exactAlarmOpen => 'Open alarm settings';

  @override
  String get notifPermissionTitle => 'Notifications blocked';

  @override
  String get notifPermissionBody =>
      'KIRAA needs your permission to show prayer reminders.';

  @override
  String get grantBtn => 'Allow';

  @override
  String get notifScheduledOk => 'Reminders are scheduled';

  @override
  String get aboutTitle => 'About KIRAA';

  @override
  String get aboutBody =>
      'KIRAA is a premium application for Muslim prayer: accurate prayer times, a precise Qibla compass, and the full Quran with recitations — with respect for your privacy. No account, no tracking, no ads. Weather only sends the approximate coordinates of your city and can be turned off in Appearance.';

  @override
  String get versionLabel => 'Version';

  @override
  String get supportTitle => 'Support the project';

  @override
  String get supportBody =>
      'KIRAA is free, with no ads. If you like it, you can treat the author to a coffee on Ko-fi.';

  @override
  String get cryptoTitle => 'Cryptocurrency';

  @override
  String get cryptoHint => 'Tap an address to copy it.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get gramComment => 'Comment for Gram';

  @override
  String get gramCommentHint =>
      'Add this comment to a Gram transfer, or it may not arrive.';

  @override
  String get licensesLabel => 'Open source licenses';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String get sourcesBody =>
      'Prayer times: adhan algorithm · Quran text: Uthmani riwaya · Recitations: quranicaudio.com';

  @override
  String get quoteTitle => 'Verse';

  @override
  String get quoteRefresh => 'Another verse';

  @override
  String get exitConfirm => 'Press back again to exit';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorCalcBody =>
      'Prayer times could not be calculated for this location. Try another location or method.';

  @override
  String get permissionsJustification =>
      'KIRAA uses your location only to calculate prayer times and the Qibla direction — never to track you.';

  @override
  String notifTimeFor(String prayer) {
    return 'It is time for $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer in $minutes minutes.';
  }

  @override
  String get accentColorLabel => 'Accent color';

  @override
  String get accentDefault => 'Gold';

  @override
  String get accentCustom => 'Custom';

  @override
  String get themeColorLabel => 'App theme color';

  @override
  String get themeColorDefault => 'Default';

  @override
  String get themeColorHint =>
      'Recolors the whole app — surfaces, cards and accents — in the chosen color, for both dark and light themes.';

  @override
  String get bgStyleLabel => 'App background';

  @override
  String get bgStylePhotos => 'Photos';

  @override
  String get bgStyleSolid => 'Color';

  @override
  String get bgStyleGradient => 'Gradient';

  @override
  String get gradTopLabel => 'Top';

  @override
  String get gradBottomLabel => 'Bottom';

  @override
  String get pickColorTitle => 'Choose a color';

  @override
  String get notifStyleLabel => 'Notification style';

  @override
  String get notifStyleSound => 'Push with sound';

  @override
  String get notifStyleSoundDesc => 'Chime and vibration at prayer time';

  @override
  String get notifStyleVibrate => 'Push + vibration';

  @override
  String get notifStyleVibrateDesc => 'Silent push, vibration only';

  @override
  String get notifStyleSilent => 'Push only';

  @override
  String get notifStyleSilentDesc =>
      'Quiet notification, no sound or vibration';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionPrayer => 'Prayer & calculation';

  @override
  String get settingsWidgetsLabel => 'Home-screen widgets';

  @override
  String get settingsWidgetsDesc => '25 widgets · transparency of your choice';

  @override
  String get widgetsScreenTitle => 'Widgets';

  @override
  String get widgetsIntro =>
      'Pick a color and add a widget to the home screen. Colors and transparency later: hold the placed widget → “Settings”.';

  @override
  String get widgetFamilyNext => 'Next prayer — live countdown';

  @override
  String get widgetFamilyTimes => 'Today\'s times — all 6 prayers';

  @override
  String get widgetFamilyDate => 'Date — Gregorian & Hijri';

  @override
  String get widgetFamilyQibla => 'Qibla — direction of Makkah';

  @override
  String get widgetFamilyQuote => 'Verse of the day';

  @override
  String get widgetsHowTo =>
      'By hand: hold an empty spot of the home screen → Widgets → KIRAA.';

  @override
  String get widgetsRefreshBtn => 'Refresh widgets';

  @override
  String get widgetsRefreshDone => 'Widgets refreshed';

  @override
  String get notifSectionPermissions => 'System permissions';

  @override
  String get notifPermGranted => 'Granted';

  @override
  String get notifPermDenied => 'Denied';

  @override
  String get notifPermNotifications => 'Notifications';

  @override
  String get notifPermExact => 'Exact alarms';

  @override
  String get notifPermBattery => 'Battery';

  @override
  String get notifBatteryOk => 'Unrestricted ✓';

  @override
  String get notifBatteryRestricted => 'Optimized by the system';

  @override
  String get notifBatteryHint =>
      'Some phones (Xiaomi, Huawei, Samsung…) delay or kill reminders. Tap \"Battery\" and allow KIRAA to ignore battery optimization — your reminders will then fire at the exact minute.';

  @override
  String get notifSectionPrayers => 'Per-prayer reminders';

  @override
  String get notifSectionTests => 'Tests';

  @override
  String get locNoCities =>
      'No city found. Try another name (fr, en, ru or es).';

  @override
  String locCitiesCount(int n) {
    return '$n places, works offline';
  }

  @override
  String get notifStateOff => 'Disabled';

  @override
  String get methodAuto => 'Automatic (by region)';

  @override
  String get methodFrance => 'Musulmans de France (12°)';

  @override
  String get methodRussia => 'Spiritual Administration of Muslims of Russia';

  @override
  String get methodMorocco => 'Ministry of Habous, Morocco';

  @override
  String get adjustLabel => 'Time adjustment';

  @override
  String get adjustDesc =>
      'Match each time to your local mosque, minute by minute.';

  @override
  String get adjustNone => 'No adjustment';

  @override
  String get adjustActive => 'Times adjusted';

  @override
  String get scheduledTestLabel => 'Test a reminder in 10 seconds';

  @override
  String get scheduledTestDesc =>
      'Lock your phone: the reminder should arrive on its own';

  @override
  String get scheduledTestDone =>
      'Reminder scheduled. It arrives in 10 seconds.';

  @override
  String get creditsLabel => 'Design credits';

  @override
  String get timeLeft => 'Time left';

  @override
  String notifPlannedCount(int n) {
    return '$n reminders scheduled';
  }

  @override
  String get qiblaMapMe => 'Me';

  @override
  String get qiblaMapRoute => 'Whole route';

  @override
  String get qiblaKaabaShort => 'Kaaba';

  @override
  String leftHm(int h, int m) {
    return '$h h $m min left';
  }

  @override
  String leftM(int m) {
    return '$m min left';
  }

  @override
  String get weatherClear => 'clear';

  @override
  String get weatherPartly => 'partly cloudy';

  @override
  String get weatherCloudy => 'cloudy';

  @override
  String get weatherFog => 'fog';

  @override
  String get weatherRain => 'rain';

  @override
  String get weatherSnow => 'snow';

  @override
  String get weatherStorm => 'storm';

  @override
  String get moonNew => 'new moon';

  @override
  String get moonWaxingCrescent => 'waxing crescent';

  @override
  String get moonFirstQuarter => 'first quarter';

  @override
  String get moonWaxingGibbous => 'waxing gibbous';

  @override
  String get moonFull => 'full moon';

  @override
  String get moonWaningGibbous => 'waning gibbous';

  @override
  String get moonLastQuarter => 'last quarter';

  @override
  String get moonWaningCrescent => 'waning crescent';

  @override
  String moonToday(String name, int percent) {
    return 'Moon today: $name, $percent% lit';
  }

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get presetsLabel => 'Themes';

  @override
  String get presetEmerald => 'Emerald';

  @override
  String get presetMidnight => 'Midnight';

  @override
  String get presetLagoon => 'Lagoon';

  @override
  String get presetGarnet => 'Garnet';

  @override
  String get presetGraphite => 'Graphite';

  @override
  String get presetSand => 'Sand';

  @override
  String get presetDawn => 'Dawn';

  @override
  String get presetMint => 'Mint';

  @override
  String get homeBgLabel => 'Home background';

  @override
  String get bgStyleSky => 'Sky';

  @override
  String get skyHint =>
      'The sun crosses the sky from sunrise to Maghrib; at night, stars and the real moon phase.';

  @override
  String get liveSkyLabel => 'Sun, moon and stars';

  @override
  String get liveSkyHint => 'Over your background. Turn off to keep it plain.';

  @override
  String get weatherLabel => 'Weather next to the city';

  @override
  String get weatherHint =>
      'Source: Open-Meteo. Only coordinates rounded to about 10 km are sent.';

  @override
  String get shapeTop => 'Top';

  @override
  String get shapeBottom => 'Bottom';

  @override
  String get shapeCorner => 'Corner';

  @override
  String get shapeGlow => 'Glow';

  @override
  String get shapeSoft => 'Soft';

  @override
  String get ownColors => 'Own colors';

  @override
  String get themeColors => 'Theme colors';

  @override
  String get ownPhoto => 'Your photo';

  @override
  String get accentOfTheme => 'Theme';

  @override
  String get autoThemeLabel => 'Light by day, dark by night';

  @override
  String get autoThemeHint =>
      'Follows the phone: pick one light and one dark theme';

  @override
  String get appearanceReset => 'Reset';

  @override
  String get appearanceResetDone => 'Default look restored';

  @override
  String get ayahDisplayLabel => 'How to show verses';

  @override
  String get ayahArabic => 'Arabic';

  @override
  String get ayahTranslit => 'Transcription';

  @override
  String get ayahTranslation => 'Translation';

  @override
  String get ayahDisplayHint => 'Turn on any of them, together or one by one';

  @override
  String get translationLangLabel => 'Translation language';

  @override
  String get mosqueLabel => 'Mosque';

  @override
  String get mosqueHint => 'Turn off to keep only the sky';

  @override
  String get qiblaMapTurn => 'Turn until the arrow becomes green';

  @override
  String get photoFrameTitle => 'Adjust photo';

  @override
  String get photoFrameHint =>
      'Drag the photo, pinch to zoom. The circle marks the highest point of the moon: keep open sky there.';

  @override
  String get photoFrameError =>
      'This photo cannot be opened. Choose another one.';

  @override
  String get mosquePalm => 'Palm';

  @override
  String get mosqueLake => 'By the water';

  @override
  String get mosqueCourt => 'Two minarets';

  @override
  String get locRecent => 'Recent';

  @override
  String get locPopular => 'Large cities';

  @override
  String get widgetsAddBtn => 'Add to home screen';

  @override
  String get widgetsPinAsked =>
      'Confirm in the window of your phone. If there is none, allow “Home screen shortcuts” for KIRAA in the phone settings, or add the widget by hand.';

  @override
  String get widgetsLiveTitle => 'Countdown to the second';

  @override
  String get widgetsClassicTitle => 'Classic';

  @override
  String get widgetGlass => 'Glass';

  @override
  String get widgetLiveCount => 'Countdown · 2×2';

  @override
  String get widgetLiveRing => 'Ring · 2×2';

  @override
  String get widgetLiveStrip => 'Line · 4×1';

  @override
  String get widgetLiveMini => 'Mini · 2×1';

  @override
  String get widgetLiveSky => 'Sky with the mosque · 4×2';

  @override
  String get widgetLiveDay => 'Countdown and the day · 4×2';

  @override
  String get widgetLiveArc => 'Path of the sun · 4×2';

  @override
  String get widgetLiveFive => 'Five prayers · 4×2';

  @override
  String get moreTitle => 'More';

  @override
  String get prayerJumua => 'Jumu\'ah';

  @override
  String get calendarTitle => 'Prayer calendar';

  @override
  String get calendarSubtitle => 'Every day for a year ahead';

  @override
  String get calendarTimes => 'Prayer times';

  @override
  String get calendarDates => 'Important dates';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'Hijri dates follow the Umm al-Qura calendar and may differ by a day from the announcement at your mosque. You can correct this on the Ramadan page.';

  @override
  String get eventNewYear => 'Islamic New Year';

  @override
  String get eventAshura => 'Day of Ashura';

  @override
  String get eventRamadan => 'Start of Ramadan';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventArafah => 'Day of Arafah';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get ramadanTitle => 'Ramadan';

  @override
  String get ramadanDays => 'Days until Ramadan';

  @override
  String ramadanDayN(Object n) {
    return 'Day $n';
  }

  @override
  String get ramadanToIftar => 'Until iftar';

  @override
  String get ramadanToSuhoor => 'Until suhoor ends';

  @override
  String get suhoorLabel => 'Suhoor until';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get ramadanCalendar => 'Fasting calendar';

  @override
  String get hijriShift => 'Moon sighting correction';

  @override
  String get hijriShiftDesc =>
      'If the month began a day earlier or later at your mosque';

  @override
  String get iftarDua => 'Dua for breaking the fast';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get tasbihTap => 'Tap anywhere on the circle';

  @override
  String tasbihRound(Object n) {
    return 'Round $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'Today: $n';
  }

  @override
  String get tasbihReset => 'Reset';

  @override
  String get azkarTitle => 'Azkar';

  @override
  String get azkarMorning => 'Morning';

  @override
  String get azkarEvening => 'Evening';

  @override
  String get azkarPrayer => 'After prayer';

  @override
  String get azkarSleep => 'Before sleep';

  @override
  String get azkarDone => 'All azkar completed';

  @override
  String get azkarAgain => 'Start again';

  @override
  String get namesTitle => '99 Names of Allah';

  @override
  String get nameOfDay => 'Name of the day';

  @override
  String get mosquesTitle => 'Mosques nearby';

  @override
  String get mosqueUnnamed => 'Mosque';

  @override
  String get mosquesNone => 'No mosques found nearby';

  @override
  String get mosquesError => 'Could not load the list. Check your connection.';

  @override
  String get mosqueRoute => 'Directions';

  @override
  String get mosquesPrivacy =>
      'OpenStreetMap data. Only an approximate place is sent, about 1 km.';

  @override
  String kmShort(Object n) {
    return '$n km';
  }

  @override
  String mShort(Object n) {
    return '$n m';
  }

  @override
  String get downloadsTitle => 'Quran offline';

  @override
  String get downloadAll => 'Download the whole Quran';

  @override
  String get downloadStop => 'Stop';

  @override
  String get downloadDelete => 'Delete downloads';

  @override
  String downloadsUsed(Object mb, Object n) {
    return '$n of 114 downloaded · $mb MB';
  }

  @override
  String get downloadsHint =>
      'The whole Quran takes 1–2 GB, Wi-Fi is best. Keep the app open until it finishes.';

  @override
  String get downloadFailed =>
      'The download was interrupted. Check your connection and free space.';

  @override
  String get downloadOne => 'Download';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepOff => 'Off';

  @override
  String minutesN(Object n) {
    return '$n min';
  }

  @override
  String get playStop => 'One surah';

  @override
  String get playNext => 'Continuous';

  @override
  String get playRepeat => 'Repeat';

  @override
  String get memorizeTitle => 'Memorize';

  @override
  String get memorizeFrom => 'From verse';

  @override
  String get memorizeTo => 'To verse';

  @override
  String get memorizeTimes => 'Repeats of each verse';

  @override
  String get memorizePause => 'Pause to repeat aloud';

  @override
  String get memorizeLoop => 'Loop the passage';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'Verse $v · repeat $i of $n';
  }

  @override
  String get adhanTitle => 'Adhan';

  @override
  String get adhanChime => 'Short chime';

  @override
  String get adhanMedina => 'Medina, the Prophet\'s Mosque';

  @override
  String get adhanDoha => 'Doha, Qatar';

  @override
  String get adhanAzeez => 'Aaqib Azeez, short adhan';

  @override
  String get adhanFor => 'Adhan plays for';

  @override
  String get adhanFajrNote =>
      'Fajr has its own adhan with “Prayer is better than sleep”. Prayers without adhan get the short chime.';

  @override
  String get adhanLoud => 'Even in silent mode';

  @override
  String get adhanLoudDesc => 'The adhan plays at alarm volume';

  @override
  String get adhanNeedSound => 'The adhan needs the style with sound';

  @override
  String get extraReminders => 'Other reminders';

  @override
  String get kahfLabel => 'Surah Al-Kahf on Fridays';

  @override
  String get kahfBody => 'It is Friday. Time to read Surah Al-Kahf.';

  @override
  String get azkarRemind => 'Morning and evening azkar';

  @override
  String get azkarMorningBody => 'Time for the morning azkar';

  @override
  String get azkarEveningBody => 'Time for the evening azkar';

  @override
  String get suhoorRemind => 'Suhoor in Ramadan';

  @override
  String get suhoorRemindDesc => '45 minutes before Fajr';

  @override
  String suhoorBody(Object time) {
    return 'Suhoor ends at $time';
  }

  @override
  String get widgetLiveRamadan => 'Ramadan · 4×2';

  @override
  String get widgetLiveNames => 'Name of the day · 2×2';
}

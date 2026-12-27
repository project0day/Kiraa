import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'KIRAA'**
  String get appTitle;

  /// No description provided for @slogan.
  ///
  /// In en, this message translates to:
  /// **'Your prayers. Your path. Your peace.'**
  String get slogan;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to KIRAA'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Accurate prayer times for your location, calculated in real time — wherever you are in the world.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Find your Qibla'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'A precise compass and an interactive map always show you the direction of the Kaaba.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'The Quran, with you'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Read the Quran in elegant Uthmani script and listen to beautiful recitations.'**
  String get onboardingBody3;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @locTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your location'**
  String get locTitle;

  /// No description provided for @locSubtitle.
  ///
  /// In en, this message translates to:
  /// **'KIRAA uses your location to calculate accurate prayer times.'**
  String get locSubtitle;

  /// No description provided for @locAutoBtn.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get locAutoBtn;

  /// No description provided for @locAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Precise detection via GPS'**
  String get locAutoDesc;

  /// No description provided for @locOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get locOr;

  /// No description provided for @locManualBtn.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get locManualBtn;

  /// No description provided for @locSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a city…'**
  String get locSearchHint;

  /// No description provided for @locUseCityBtn.
  ///
  /// In en, this message translates to:
  /// **'Use this city'**
  String get locUseCityBtn;

  /// No description provided for @locLocating.
  ///
  /// In en, this message translates to:
  /// **'Locating…'**
  String get locLocating;

  /// No description provided for @locPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get locPermissionDeniedTitle;

  /// No description provided for @locPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'KIRAA could not access your location. You can choose your city manually — prayer times will be calculated for its coordinates.'**
  String get locPermissionDeniedBody;

  /// No description provided for @locOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locOpenSettings;

  /// No description provided for @locServiceOffBody.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Enable them or choose your city manually.'**
  String get locServiceOffBody;

  /// No description provided for @locPickCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a city'**
  String get locPickCityTitle;

  /// No description provided for @locDetected.
  ///
  /// In en, this message translates to:
  /// **'Location detected'**
  String get locDetected;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get tabHome;

  /// No description provided for @tabQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get tabQibla;

  /// No description provided for @tabQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get tabQuran;

  /// No description provided for @nextPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayerLabel;

  /// No description provided for @countdownHM.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}min'**
  String countdownHM(int h, int m);

  /// No description provided for @todayPrayers.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayers'**
  String get todayPrayers;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get viewSchedule;

  /// No description provided for @verseOfDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get verseOfDay;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @prayerPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get prayerPassed;

  /// No description provided for @prayerCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get prayerCurrent;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get scheduleLocation;

  /// No description provided for @scheduleMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get scheduleMethod;

  /// No description provided for @scheduleAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get scheduleAsr;

  /// No description provided for @madhabStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i, Maliki, Hanbali)'**
  String get madhabStandard;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @scheduleTimezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get scheduleTimezone;

  /// No description provided for @sunriseNote.
  ///
  /// In en, this message translates to:
  /// **'Sunrise is not a prayer — it marks the end of the Fajr prayer window.'**
  String get sunriseNote;

  /// No description provided for @methodMWL.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMWL;

  /// No description provided for @methodISNA.
  ///
  /// In en, this message translates to:
  /// **'Islamic Society of North America (ISNA)'**
  String get methodISNA;

  /// No description provided for @methodEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority of Survey'**
  String get methodEgypt;

  /// No description provided for @methodMakkah.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura, Makkah'**
  String get methodMakkah;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get methodKarachi;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Institute of Geophysics, Tehran'**
  String get methodTehran;

  /// No description provided for @methodJafari.
  ///
  /// In en, this message translates to:
  /// **'Shia Ithna Ashari, Jafari'**
  String get methodJafari;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai (UAE)'**
  String get methodDubai;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get methodSingapore;

  /// No description provided for @methodTurkey.
  ///
  /// In en, this message translates to:
  /// **'Diyanet, Turkey'**
  String get methodTurkey;

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaInstructions.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone flat and turn until the Kaaba sits under the top marker'**
  String get qiblaInstructions;

  /// No description provided for @qiblaAlignedMsg.
  ///
  /// In en, this message translates to:
  /// **'Aligned with the Qibla'**
  String get qiblaAlignedMsg;

  /// No description provided for @qiblaDegValue.
  ///
  /// In en, this message translates to:
  /// **'{deg}° from North'**
  String qiblaDegValue(String deg);

  /// No description provided for @qiblaDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km from the Kaaba'**
  String qiblaDistanceKm(String km);

  /// No description provided for @qiblaOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get qiblaOpenMap;

  /// No description provided for @qiblaMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction'**
  String get qiblaMapTitle;

  /// No description provided for @qiblaYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get qiblaYourLocation;

  /// No description provided for @qiblaKaabaLoc.
  ///
  /// In en, this message translates to:
  /// **'Kaaba, Makkah'**
  String get qiblaKaabaLoc;

  /// No description provided for @qiblaCompassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Compass unavailable'**
  String get qiblaCompassUnavailable;

  /// No description provided for @qiblaCompassUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Your device does not provide a compass sensor. Use the map to find the Qibla direction.'**
  String get qiblaCompassUnavailableBody;

  /// No description provided for @qiblaAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: {acc}°'**
  String qiblaAccuracy(String acc);

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quranTitle;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a surah…'**
  String get quranSearchHint;

  /// No description provided for @surahVerses.
  ///
  /// In en, this message translates to:
  /// **'{n} verses'**
  String surahVerses(int n);

  /// No description provided for @surahMeccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get surahMeccan;

  /// No description provided for @surahMedinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get surahMedinan;

  /// No description provided for @openReader.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get openReader;

  /// No description provided for @openPlayer.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get openPlayer;

  /// No description provided for @basmalah.
  ///
  /// In en, this message translates to:
  /// **'In the name of Allah, the Most Gracious, the Most Merciful'**
  String get basmalah;

  /// No description provided for @verseLabel.
  ///
  /// In en, this message translates to:
  /// **'Verse {n}'**
  String verseLabel(int n);

  /// No description provided for @fontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get fontSizeLabel;

  /// No description provided for @readerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a verse to bookmark your reading'**
  String get readerHint;

  /// No description provided for @playerTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran recitation'**
  String get playerTitle;

  /// No description provided for @reciterLabel.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciterLabel;

  /// No description provided for @playingLabel.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get playingLabel;

  /// No description provided for @pausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedLabel;

  /// No description provided for @bufferingLabel.
  ///
  /// In en, this message translates to:
  /// **'Buffering…'**
  String get bufferingLabel;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @errorLabel.
  ///
  /// In en, this message translates to:
  /// **'Playback error'**
  String get errorLabel;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Audio server unreachable. Try again in a moment.'**
  String get errorServer;

  /// No description provided for @errorFormat.
  ///
  /// In en, this message translates to:
  /// **'Audio format not supported by this device.'**
  String get errorFormat;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This recitation file is unavailable. Try another surah.'**
  String get errorNotFound;

  /// No description provided for @playerNote.
  ///
  /// In en, this message translates to:
  /// **'Audio is streamed online — quality adapts to your connection.'**
  String get playerNote;

  /// No description provided for @prevSurah.
  ///
  /// In en, this message translates to:
  /// **'Previous surah'**
  String get prevSurah;

  /// No description provided for @nextSurah.
  ///
  /// In en, this message translates to:
  /// **'Next surah'**
  String get nextSurah;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @appearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLabel;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @calcMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calcMethodLabel;

  /// No description provided for @asrMadhabLabel.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get asrMadhabLabel;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @changeLocationBtn.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get changeLocationBtn;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeModeLabel;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @customBgTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom background'**
  String get customBgTitle;

  /// No description provided for @customBgSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your own photo as the app background'**
  String get customBgSubtitle;

  /// No description provided for @customBgChooseBtn.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get customBgChooseBtn;

  /// No description provided for @customBgReplaceBtn.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get customBgReplaceBtn;

  /// No description provided for @customBgActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get customBgActiveBadge;

  /// No description provided for @standardBgTitle.
  ///
  /// In en, this message translates to:
  /// **'Standard backgrounds'**
  String get standardBgTitle;

  /// No description provided for @bgNone.
  ///
  /// In en, this message translates to:
  /// **'Plain color'**
  String get bgNone;

  /// No description provided for @bgDefault.
  ///
  /// In en, this message translates to:
  /// **'Emerald night'**
  String get bgDefault;

  /// No description provided for @bgKaaba.
  ///
  /// In en, this message translates to:
  /// **'The Kaaba'**
  String get bgKaaba;

  /// No description provided for @bgNight.
  ///
  /// In en, this message translates to:
  /// **'Illuminated mosque'**
  String get bgNight;

  /// No description provided for @bgDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert dunes'**
  String get bgDesert;

  /// No description provided for @bgArch.
  ///
  /// In en, this message translates to:
  /// **'Moorish arches'**
  String get bgArch;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notifMasterLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders'**
  String get notifMasterLabel;

  /// No description provided for @notifMasterDesc.
  ///
  /// In en, this message translates to:
  /// **'Show a notification and vibrate at each prayer time'**
  String get notifMasterDesc;

  /// No description provided for @preRemindersLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance reminders'**
  String get preRemindersLabel;

  /// No description provided for @pre15Label.
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get pre15Label;

  /// No description provided for @pre15Desc.
  ///
  /// In en, this message translates to:
  /// **'Prepare for the upcoming prayer'**
  String get pre15Desc;

  /// No description provided for @pre30Label.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get pre30Label;

  /// No description provided for @pre30Desc.
  ///
  /// In en, this message translates to:
  /// **'Advance notice'**
  String get pre30Desc;

  /// No description provided for @soundTestLabel.
  ///
  /// In en, this message translates to:
  /// **'Test notification sound'**
  String get soundTestLabel;

  /// No description provided for @vibrationTestLabel.
  ///
  /// In en, this message translates to:
  /// **'Test vibration'**
  String get vibrationTestLabel;

  /// No description provided for @testNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminder'**
  String get testNotifTitle;

  /// No description provided for @testNotifBody.
  ///
  /// In en, this message translates to:
  /// **'This is how KIRAA will notify you at prayer time.'**
  String get testNotifBody;

  /// No description provided for @testVibrationBody.
  ///
  /// In en, this message translates to:
  /// **'This notification carries the vibration pattern used at prayer time.'**
  String get testVibrationBody;

  /// No description provided for @exactAlarmHint.
  ///
  /// In en, this message translates to:
  /// **'For reminders to fire at the exact minute, allow KIRAA to set alarms and reminders in the system settings.'**
  String get exactAlarmHint;

  /// No description provided for @exactAlarmOpen.
  ///
  /// In en, this message translates to:
  /// **'Open alarm settings'**
  String get exactAlarmOpen;

  /// No description provided for @notifPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications blocked'**
  String get notifPermissionTitle;

  /// No description provided for @notifPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'KIRAA needs your permission to show prayer reminders.'**
  String get notifPermissionBody;

  /// No description provided for @grantBtn.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get grantBtn;

  /// No description provided for @notifScheduledOk.
  ///
  /// In en, this message translates to:
  /// **'Reminders are scheduled'**
  String get notifScheduledOk;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About KIRAA'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'KIRAA is a premium application for Muslim prayer: accurate prayer times, a precise Qibla compass, and the full Quran with recitations — with respect for your privacy. No account, no tracking, no ads. Weather only sends the approximate coordinates of your city and can be turned off in Appearance.'**
  String get aboutBody;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get supportTitle;

  /// No description provided for @supportBody.
  ///
  /// In en, this message translates to:
  /// **'KIRAA is free, with no ads. If you like it, you can treat the author to a coffee on Ko-fi.'**
  String get supportBody;

  /// No description provided for @cryptoTitle.
  ///
  /// In en, this message translates to:
  /// **'Cryptocurrency'**
  String get cryptoTitle;

  /// No description provided for @cryptoHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an address to copy it.'**
  String get cryptoHint;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @gramComment.
  ///
  /// In en, this message translates to:
  /// **'Comment for Gram'**
  String get gramComment;

  /// No description provided for @gramCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add this comment to a Gram transfer, or it may not arrive.'**
  String get gramCommentHint;

  /// No description provided for @licensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licensesLabel;

  /// No description provided for @sourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesLabel;

  /// No description provided for @sourcesBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer times: adhan algorithm · Quran text: Uthmani riwaya · Recitations: quranicaudio.com'**
  String get sourcesBody;

  /// No description provided for @quoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get quoteTitle;

  /// No description provided for @quoteRefresh.
  ///
  /// In en, this message translates to:
  /// **'Another verse'**
  String get quoteRefresh;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get exitConfirm;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorCalcBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer times could not be calculated for this location. Try another location or method.'**
  String get errorCalcBody;

  /// No description provided for @permissionsJustification.
  ///
  /// In en, this message translates to:
  /// **'KIRAA uses your location only to calculate prayer times and the Qibla direction — never to track you.'**
  String get permissionsJustification;

  /// No description provided for @notifTimeFor.
  ///
  /// In en, this message translates to:
  /// **'It is time for {prayer}.'**
  String notifTimeFor(String prayer);

  /// No description provided for @notifSoon.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in {minutes} minutes.'**
  String notifSoon(String prayer, int minutes);

  /// No description provided for @accentColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColorLabel;

  /// No description provided for @accentDefault.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get accentDefault;

  /// No description provided for @accentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get accentCustom;

  /// No description provided for @themeColorLabel.
  ///
  /// In en, this message translates to:
  /// **'App theme color'**
  String get themeColorLabel;

  /// No description provided for @themeColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get themeColorDefault;

  /// No description provided for @themeColorHint.
  ///
  /// In en, this message translates to:
  /// **'Recolors the whole app — surfaces, cards and accents — in the chosen color, for both dark and light themes.'**
  String get themeColorHint;

  /// No description provided for @bgStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'App background'**
  String get bgStyleLabel;

  /// No description provided for @bgStylePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get bgStylePhotos;

  /// No description provided for @bgStyleSolid.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get bgStyleSolid;

  /// No description provided for @bgStyleGradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get bgStyleGradient;

  /// No description provided for @gradTopLabel.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get gradTopLabel;

  /// No description provided for @gradBottomLabel.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get gradBottomLabel;

  /// No description provided for @pickColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a color'**
  String get pickColorTitle;

  /// No description provided for @notifStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification style'**
  String get notifStyleLabel;

  /// No description provided for @notifStyleSound.
  ///
  /// In en, this message translates to:
  /// **'Push with sound'**
  String get notifStyleSound;

  /// No description provided for @notifStyleSoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Chime and vibration at prayer time'**
  String get notifStyleSoundDesc;

  /// No description provided for @notifStyleVibrate.
  ///
  /// In en, this message translates to:
  /// **'Push + vibration'**
  String get notifStyleVibrate;

  /// No description provided for @notifStyleVibrateDesc.
  ///
  /// In en, this message translates to:
  /// **'Silent push, vibration only'**
  String get notifStyleVibrateDesc;

  /// No description provided for @notifStyleSilent.
  ///
  /// In en, this message translates to:
  /// **'Push only'**
  String get notifStyleSilent;

  /// No description provided for @notifStyleSilentDesc.
  ///
  /// In en, this message translates to:
  /// **'Quiet notification, no sound or vibration'**
  String get notifStyleSilentDesc;

  /// No description provided for @settingsSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// No description provided for @settingsSectionPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer & calculation'**
  String get settingsSectionPrayer;

  /// No description provided for @settingsWidgetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widgets'**
  String get settingsWidgetsLabel;

  /// No description provided for @settingsWidgetsDesc.
  ///
  /// In en, this message translates to:
  /// **'25 widgets · transparency of your choice'**
  String get settingsWidgetsDesc;

  /// No description provided for @widgetsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get widgetsScreenTitle;

  /// No description provided for @widgetsIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a color and add a widget to the home screen. Colors and transparency later: hold the placed widget → “Settings”.'**
  String get widgetsIntro;

  /// No description provided for @widgetFamilyNext.
  ///
  /// In en, this message translates to:
  /// **'Next prayer — live countdown'**
  String get widgetFamilyNext;

  /// No description provided for @widgetFamilyTimes.
  ///
  /// In en, this message translates to:
  /// **'Today\'s times — all 6 prayers'**
  String get widgetFamilyTimes;

  /// No description provided for @widgetFamilyDate.
  ///
  /// In en, this message translates to:
  /// **'Date — Gregorian & Hijri'**
  String get widgetFamilyDate;

  /// No description provided for @widgetFamilyQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla — direction of Makkah'**
  String get widgetFamilyQibla;

  /// No description provided for @widgetFamilyQuote.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get widgetFamilyQuote;

  /// No description provided for @widgetsHowTo.
  ///
  /// In en, this message translates to:
  /// **'By hand: hold an empty spot of the home screen → Widgets → KIRAA.'**
  String get widgetsHowTo;

  /// No description provided for @widgetsRefreshBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh widgets'**
  String get widgetsRefreshBtn;

  /// No description provided for @widgetsRefreshDone.
  ///
  /// In en, this message translates to:
  /// **'Widgets refreshed'**
  String get widgetsRefreshDone;

  /// No description provided for @notifSectionPermissions.
  ///
  /// In en, this message translates to:
  /// **'System permissions'**
  String get notifSectionPermissions;

  /// No description provided for @notifPermGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get notifPermGranted;

  /// No description provided for @notifPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get notifPermDenied;

  /// No description provided for @notifPermNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifPermNotifications;

  /// No description provided for @notifPermExact.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get notifPermExact;

  /// No description provided for @notifPermBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get notifPermBattery;

  /// No description provided for @notifBatteryOk.
  ///
  /// In en, this message translates to:
  /// **'Unrestricted ✓'**
  String get notifBatteryOk;

  /// No description provided for @notifBatteryRestricted.
  ///
  /// In en, this message translates to:
  /// **'Optimized by the system'**
  String get notifBatteryRestricted;

  /// No description provided for @notifBatteryHint.
  ///
  /// In en, this message translates to:
  /// **'Some phones (Xiaomi, Huawei, Samsung…) delay or kill reminders. Tap \"Battery\" and allow KIRAA to ignore battery optimization — your reminders will then fire at the exact minute.'**
  String get notifBatteryHint;

  /// No description provided for @notifSectionPrayers.
  ///
  /// In en, this message translates to:
  /// **'Per-prayer reminders'**
  String get notifSectionPrayers;

  /// No description provided for @notifSectionTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get notifSectionTests;

  /// No description provided for @locNoCities.
  ///
  /// In en, this message translates to:
  /// **'No city found. Try another name (fr, en, ru or es).'**
  String get locNoCities;

  /// No description provided for @locCitiesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} places, works offline'**
  String locCitiesCount(int n);

  /// No description provided for @notifStateOff.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get notifStateOff;

  /// No description provided for @methodAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (by region)'**
  String get methodAuto;

  /// No description provided for @methodFrance.
  ///
  /// In en, this message translates to:
  /// **'Musulmans de France (12°)'**
  String get methodFrance;

  /// No description provided for @methodRussia.
  ///
  /// In en, this message translates to:
  /// **'Spiritual Administration of Muslims of Russia'**
  String get methodRussia;

  /// No description provided for @methodMorocco.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Habous, Morocco'**
  String get methodMorocco;

  /// No description provided for @adjustLabel.
  ///
  /// In en, this message translates to:
  /// **'Time adjustment'**
  String get adjustLabel;

  /// No description provided for @adjustDesc.
  ///
  /// In en, this message translates to:
  /// **'Match each time to your local mosque, minute by minute.'**
  String get adjustDesc;

  /// No description provided for @adjustNone.
  ///
  /// In en, this message translates to:
  /// **'No adjustment'**
  String get adjustNone;

  /// No description provided for @adjustActive.
  ///
  /// In en, this message translates to:
  /// **'Times adjusted'**
  String get adjustActive;

  /// No description provided for @scheduledTestLabel.
  ///
  /// In en, this message translates to:
  /// **'Test a reminder in 10 seconds'**
  String get scheduledTestLabel;

  /// No description provided for @scheduledTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Lock your phone: the reminder should arrive on its own'**
  String get scheduledTestDesc;

  /// No description provided for @scheduledTestDone.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled. It arrives in 10 seconds.'**
  String get scheduledTestDone;

  /// No description provided for @creditsLabel.
  ///
  /// In en, this message translates to:
  /// **'Design credits'**
  String get creditsLabel;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @notifPlannedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} reminders scheduled'**
  String notifPlannedCount(int n);

  /// No description provided for @qiblaMapMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get qiblaMapMe;

  /// No description provided for @qiblaMapRoute.
  ///
  /// In en, this message translates to:
  /// **'Whole route'**
  String get qiblaMapRoute;

  /// No description provided for @qiblaKaabaShort.
  ///
  /// In en, this message translates to:
  /// **'Kaaba'**
  String get qiblaKaabaShort;

  /// No description provided for @leftHm.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min left'**
  String leftHm(int h, int m);

  /// No description provided for @leftM.
  ///
  /// In en, this message translates to:
  /// **'{m} min left'**
  String leftM(int m);

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'clear'**
  String get weatherClear;

  /// No description provided for @weatherPartly.
  ///
  /// In en, this message translates to:
  /// **'partly cloudy'**
  String get weatherPartly;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'cloudy'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'fog'**
  String get weatherFog;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'rain'**
  String get weatherRain;

  /// No description provided for @weatherSnow.
  ///
  /// In en, this message translates to:
  /// **'snow'**
  String get weatherSnow;

  /// No description provided for @weatherStorm.
  ///
  /// In en, this message translates to:
  /// **'storm'**
  String get weatherStorm;

  /// No description provided for @moonNew.
  ///
  /// In en, this message translates to:
  /// **'new moon'**
  String get moonNew;

  /// No description provided for @moonWaxingCrescent.
  ///
  /// In en, this message translates to:
  /// **'waxing crescent'**
  String get moonWaxingCrescent;

  /// No description provided for @moonFirstQuarter.
  ///
  /// In en, this message translates to:
  /// **'first quarter'**
  String get moonFirstQuarter;

  /// No description provided for @moonWaxingGibbous.
  ///
  /// In en, this message translates to:
  /// **'waxing gibbous'**
  String get moonWaxingGibbous;

  /// No description provided for @moonFull.
  ///
  /// In en, this message translates to:
  /// **'full moon'**
  String get moonFull;

  /// No description provided for @moonWaningGibbous.
  ///
  /// In en, this message translates to:
  /// **'waning gibbous'**
  String get moonWaningGibbous;

  /// No description provided for @moonLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'last quarter'**
  String get moonLastQuarter;

  /// No description provided for @moonWaningCrescent.
  ///
  /// In en, this message translates to:
  /// **'waning crescent'**
  String get moonWaningCrescent;

  /// No description provided for @moonToday.
  ///
  /// In en, this message translates to:
  /// **'Moon today: {name}, {percent}% lit'**
  String moonToday(String name, int percent);

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @presetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get presetsLabel;

  /// No description provided for @presetEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get presetEmerald;

  /// No description provided for @presetMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get presetMidnight;

  /// No description provided for @presetLagoon.
  ///
  /// In en, this message translates to:
  /// **'Lagoon'**
  String get presetLagoon;

  /// No description provided for @presetGarnet.
  ///
  /// In en, this message translates to:
  /// **'Garnet'**
  String get presetGarnet;

  /// No description provided for @presetGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get presetGraphite;

  /// No description provided for @presetSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get presetSand;

  /// No description provided for @presetDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get presetDawn;

  /// No description provided for @presetMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get presetMint;

  /// No description provided for @homeBgLabel.
  ///
  /// In en, this message translates to:
  /// **'Home background'**
  String get homeBgLabel;

  /// No description provided for @bgStyleSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get bgStyleSky;

  /// No description provided for @skyHint.
  ///
  /// In en, this message translates to:
  /// **'The sun crosses the sky from sunrise to Maghrib; at night, stars and the real moon phase.'**
  String get skyHint;

  /// No description provided for @liveSkyLabel.
  ///
  /// In en, this message translates to:
  /// **'Sun, moon and stars'**
  String get liveSkyLabel;

  /// No description provided for @liveSkyHint.
  ///
  /// In en, this message translates to:
  /// **'Over your background. Turn off to keep it plain.'**
  String get liveSkyHint;

  /// No description provided for @weatherLabel.
  ///
  /// In en, this message translates to:
  /// **'Weather next to the city'**
  String get weatherLabel;

  /// No description provided for @weatherHint.
  ///
  /// In en, this message translates to:
  /// **'Source: Open-Meteo. Only coordinates rounded to about 10 km are sent.'**
  String get weatherHint;

  /// No description provided for @shapeTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get shapeTop;

  /// No description provided for @shapeBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get shapeBottom;

  /// No description provided for @shapeCorner.
  ///
  /// In en, this message translates to:
  /// **'Corner'**
  String get shapeCorner;

  /// No description provided for @shapeGlow.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get shapeGlow;

  /// No description provided for @shapeSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get shapeSoft;

  /// No description provided for @ownColors.
  ///
  /// In en, this message translates to:
  /// **'Own colors'**
  String get ownColors;

  /// No description provided for @themeColors.
  ///
  /// In en, this message translates to:
  /// **'Theme colors'**
  String get themeColors;

  /// No description provided for @ownPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get ownPhoto;

  /// No description provided for @accentOfTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get accentOfTheme;

  /// No description provided for @autoThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Light by day, dark by night'**
  String get autoThemeLabel;

  /// No description provided for @autoThemeHint.
  ///
  /// In en, this message translates to:
  /// **'Follows the phone: pick one light and one dark theme'**
  String get autoThemeHint;

  /// No description provided for @appearanceReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get appearanceReset;

  /// No description provided for @appearanceResetDone.
  ///
  /// In en, this message translates to:
  /// **'Default look restored'**
  String get appearanceResetDone;

  /// No description provided for @ayahDisplayLabel.
  ///
  /// In en, this message translates to:
  /// **'How to show verses'**
  String get ayahDisplayLabel;

  /// No description provided for @ayahArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get ayahArabic;

  /// No description provided for @ayahTranslit.
  ///
  /// In en, this message translates to:
  /// **'Transcription'**
  String get ayahTranslit;

  /// No description provided for @ayahTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get ayahTranslation;

  /// No description provided for @ayahDisplayHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on any of them, together or one by one'**
  String get ayahDisplayHint;

  /// No description provided for @translationLangLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation language'**
  String get translationLangLabel;

  /// No description provided for @mosqueLabel.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get mosqueLabel;

  /// No description provided for @mosqueHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to keep only the sky'**
  String get mosqueHint;

  /// No description provided for @qiblaMapTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn until the arrow becomes green'**
  String get qiblaMapTurn;

  /// No description provided for @photoFrameTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust photo'**
  String get photoFrameTitle;

  /// No description provided for @photoFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the photo, pinch to zoom. The circle marks the highest point of the moon: keep open sky there.'**
  String get photoFrameHint;

  /// No description provided for @photoFrameError.
  ///
  /// In en, this message translates to:
  /// **'This photo cannot be opened. Choose another one.'**
  String get photoFrameError;

  /// No description provided for @mosquePalm.
  ///
  /// In en, this message translates to:
  /// **'Palm'**
  String get mosquePalm;

  /// No description provided for @mosqueLake.
  ///
  /// In en, this message translates to:
  /// **'By the water'**
  String get mosqueLake;

  /// No description provided for @mosqueCourt.
  ///
  /// In en, this message translates to:
  /// **'Two minarets'**
  String get mosqueCourt;

  /// No description provided for @locRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get locRecent;

  /// No description provided for @locPopular.
  ///
  /// In en, this message translates to:
  /// **'Large cities'**
  String get locPopular;

  /// No description provided for @widgetsAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get widgetsAddBtn;

  /// No description provided for @widgetsPinAsked.
  ///
  /// In en, this message translates to:
  /// **'Confirm in the window of your phone. If there is none, allow “Home screen shortcuts” for KIRAA in the phone settings, or add the widget by hand.'**
  String get widgetsPinAsked;

  /// No description provided for @widgetsLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Countdown to the second'**
  String get widgetsLiveTitle;

  /// No description provided for @widgetsClassicTitle.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get widgetsClassicTitle;

  /// No description provided for @widgetGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get widgetGlass;

  /// No description provided for @widgetLiveCount.
  ///
  /// In en, this message translates to:
  /// **'Countdown · 2×2'**
  String get widgetLiveCount;

  /// No description provided for @widgetLiveRing.
  ///
  /// In en, this message translates to:
  /// **'Ring · 2×2'**
  String get widgetLiveRing;

  /// No description provided for @widgetLiveStrip.
  ///
  /// In en, this message translates to:
  /// **'Line · 4×1'**
  String get widgetLiveStrip;

  /// No description provided for @widgetLiveMini.
  ///
  /// In en, this message translates to:
  /// **'Mini · 2×1'**
  String get widgetLiveMini;

  /// No description provided for @widgetLiveSky.
  ///
  /// In en, this message translates to:
  /// **'Sky with the mosque · 4×2'**
  String get widgetLiveSky;

  /// No description provided for @widgetLiveDay.
  ///
  /// In en, this message translates to:
  /// **'Countdown and the day · 4×2'**
  String get widgetLiveDay;

  /// No description provided for @widgetLiveArc.
  ///
  /// In en, this message translates to:
  /// **'Path of the sun · 4×2'**
  String get widgetLiveArc;

  /// No description provided for @widgetLiveFive.
  ///
  /// In en, this message translates to:
  /// **'Five prayers · 4×2'**
  String get widgetLiveFive;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @prayerJumua.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get prayerJumua;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer calendar'**
  String get calendarTitle;

  /// No description provided for @calendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every day for a year ahead'**
  String get calendarSubtitle;

  /// No description provided for @calendarTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get calendarTimes;

  /// No description provided for @calendarDates.
  ///
  /// In en, this message translates to:
  /// **'Important dates'**
  String get calendarDates;

  /// No description provided for @calendarIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{in {days} days}}'**
  String calendarIn(int days);

  /// No description provided for @calendarNote.
  ///
  /// In en, this message translates to:
  /// **'Hijri dates follow the Umm al-Qura calendar and may differ by a day from the announcement at your mosque. You can correct this on the Ramadan page.'**
  String get calendarNote;

  /// No description provided for @eventNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get eventNewYear;

  /// No description provided for @eventAshura.
  ///
  /// In en, this message translates to:
  /// **'Day of Ashura'**
  String get eventAshura;

  /// No description provided for @eventRamadan.
  ///
  /// In en, this message translates to:
  /// **'Start of Ramadan'**
  String get eventRamadan;

  /// No description provided for @eventEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get eventEidFitr;

  /// No description provided for @eventArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get eventArafah;

  /// No description provided for @eventEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get eventEidAdha;

  /// No description provided for @ramadanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadanTitle;

  /// No description provided for @ramadanDays.
  ///
  /// In en, this message translates to:
  /// **'Days until Ramadan'**
  String get ramadanDays;

  /// No description provided for @ramadanDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String ramadanDayN(Object n);

  /// No description provided for @ramadanToIftar.
  ///
  /// In en, this message translates to:
  /// **'Until iftar'**
  String get ramadanToIftar;

  /// No description provided for @ramadanToSuhoor.
  ///
  /// In en, this message translates to:
  /// **'Until suhoor ends'**
  String get ramadanToSuhoor;

  /// No description provided for @suhoorLabel.
  ///
  /// In en, this message translates to:
  /// **'Suhoor until'**
  String get suhoorLabel;

  /// No description provided for @iftarLabel.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftarLabel;

  /// No description provided for @ramadanCalendar.
  ///
  /// In en, this message translates to:
  /// **'Fasting calendar'**
  String get ramadanCalendar;

  /// No description provided for @hijriShift.
  ///
  /// In en, this message translates to:
  /// **'Moon sighting correction'**
  String get hijriShift;

  /// No description provided for @hijriShiftDesc.
  ///
  /// In en, this message translates to:
  /// **'If the month began a day earlier or later at your mosque'**
  String get hijriShiftDesc;

  /// No description provided for @iftarDua.
  ///
  /// In en, this message translates to:
  /// **'Dua for breaking the fast'**
  String get iftarDua;

  /// No description provided for @tasbihTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbihTitle;

  /// No description provided for @tasbihTap.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the circle'**
  String get tasbihTap;

  /// No description provided for @tasbihRound.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String tasbihRound(Object n);

  /// No description provided for @tasbihToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {n}'**
  String tasbihToday(Object n);

  /// No description provided for @tasbihReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tasbihReset;

  /// No description provided for @azkarTitle.
  ///
  /// In en, this message translates to:
  /// **'Azkar'**
  String get azkarTitle;

  /// No description provided for @azkarMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get azkarMorning;

  /// No description provided for @azkarEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get azkarEvening;

  /// No description provided for @azkarPrayer.
  ///
  /// In en, this message translates to:
  /// **'After prayer'**
  String get azkarPrayer;

  /// No description provided for @azkarSleep.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get azkarSleep;

  /// No description provided for @azkarDone.
  ///
  /// In en, this message translates to:
  /// **'All azkar completed'**
  String get azkarDone;

  /// No description provided for @azkarAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get azkarAgain;

  /// No description provided for @namesTitle.
  ///
  /// In en, this message translates to:
  /// **'99 Names of Allah'**
  String get namesTitle;

  /// No description provided for @nameOfDay.
  ///
  /// In en, this message translates to:
  /// **'Name of the day'**
  String get nameOfDay;

  /// No description provided for @mosquesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mosques nearby'**
  String get mosquesTitle;

  /// No description provided for @mosqueUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get mosqueUnnamed;

  /// No description provided for @mosquesNone.
  ///
  /// In en, this message translates to:
  /// **'No mosques found nearby'**
  String get mosquesNone;

  /// No description provided for @mosquesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list. Check your connection.'**
  String get mosquesError;

  /// No description provided for @mosqueRoute.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get mosqueRoute;

  /// No description provided for @mosquesPrivacy.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap data. Only an approximate place is sent, about 1 km.'**
  String get mosquesPrivacy;

  /// No description provided for @kmShort.
  ///
  /// In en, this message translates to:
  /// **'{n} km'**
  String kmShort(Object n);

  /// No description provided for @mShort.
  ///
  /// In en, this message translates to:
  /// **'{n} m'**
  String mShort(Object n);

  /// No description provided for @downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran offline'**
  String get downloadsTitle;

  /// No description provided for @downloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Quran'**
  String get downloadAll;

  /// No description provided for @downloadStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get downloadStop;

  /// No description provided for @downloadDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete downloads'**
  String get downloadDelete;

  /// No description provided for @downloadsUsed.
  ///
  /// In en, this message translates to:
  /// **'{n} of 114 downloaded · {mb} MB'**
  String downloadsUsed(Object mb, Object n);

  /// No description provided for @downloadsHint.
  ///
  /// In en, this message translates to:
  /// **'The whole Quran takes 1–2 GB, Wi-Fi is best. Keep the app open until it finishes.'**
  String get downloadsHint;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download was interrupted. Check your connection and free space.'**
  String get downloadFailed;

  /// No description provided for @downloadOne.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadOne;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @minutesN.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesN(Object n);

  /// No description provided for @playStop.
  ///
  /// In en, this message translates to:
  /// **'One surah'**
  String get playStop;

  /// No description provided for @playNext.
  ///
  /// In en, this message translates to:
  /// **'Continuous'**
  String get playNext;

  /// No description provided for @playRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get playRepeat;

  /// No description provided for @memorizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get memorizeTitle;

  /// No description provided for @memorizeFrom.
  ///
  /// In en, this message translates to:
  /// **'From verse'**
  String get memorizeFrom;

  /// No description provided for @memorizeTo.
  ///
  /// In en, this message translates to:
  /// **'To verse'**
  String get memorizeTo;

  /// No description provided for @memorizeTimes.
  ///
  /// In en, this message translates to:
  /// **'Repeats of each verse'**
  String get memorizeTimes;

  /// No description provided for @memorizePause.
  ///
  /// In en, this message translates to:
  /// **'Pause to repeat aloud'**
  String get memorizePause;

  /// No description provided for @memorizeLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop the passage'**
  String get memorizeLoop;

  /// No description provided for @memorizeProgress.
  ///
  /// In en, this message translates to:
  /// **'Verse {v} · repeat {i} of {n}'**
  String memorizeProgress(Object i, Object n, Object v);

  /// No description provided for @adhanTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get adhanTitle;

  /// No description provided for @adhanChime.
  ///
  /// In en, this message translates to:
  /// **'Short chime'**
  String get adhanChime;

  /// No description provided for @adhanMedina.
  ///
  /// In en, this message translates to:
  /// **'Medina, the Prophet\'s Mosque'**
  String get adhanMedina;

  /// No description provided for @adhanDoha.
  ///
  /// In en, this message translates to:
  /// **'Doha, Qatar'**
  String get adhanDoha;

  /// No description provided for @adhanAzeez.
  ///
  /// In en, this message translates to:
  /// **'Aaqib Azeez, short adhan'**
  String get adhanAzeez;

  /// No description provided for @adhanFor.
  ///
  /// In en, this message translates to:
  /// **'Adhan plays for'**
  String get adhanFor;

  /// No description provided for @adhanFajrNote.
  ///
  /// In en, this message translates to:
  /// **'Fajr has its own adhan with “Prayer is better than sleep”. Prayers without adhan get the short chime.'**
  String get adhanFajrNote;

  /// No description provided for @adhanLoud.
  ///
  /// In en, this message translates to:
  /// **'Even in silent mode'**
  String get adhanLoud;

  /// No description provided for @adhanLoudDesc.
  ///
  /// In en, this message translates to:
  /// **'The adhan plays at alarm volume'**
  String get adhanLoudDesc;

  /// No description provided for @adhanNeedSound.
  ///
  /// In en, this message translates to:
  /// **'The adhan needs the style with sound'**
  String get adhanNeedSound;

  /// No description provided for @extraReminders.
  ///
  /// In en, this message translates to:
  /// **'Other reminders'**
  String get extraReminders;

  /// No description provided for @kahfLabel.
  ///
  /// In en, this message translates to:
  /// **'Surah Al-Kahf on Fridays'**
  String get kahfLabel;

  /// No description provided for @kahfBody.
  ///
  /// In en, this message translates to:
  /// **'It is Friday. Time to read Surah Al-Kahf.'**
  String get kahfBody;

  /// No description provided for @azkarRemind.
  ///
  /// In en, this message translates to:
  /// **'Morning and evening azkar'**
  String get azkarRemind;

  /// No description provided for @azkarMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Time for the morning azkar'**
  String get azkarMorningBody;

  /// No description provided for @azkarEveningBody.
  ///
  /// In en, this message translates to:
  /// **'Time for the evening azkar'**
  String get azkarEveningBody;

  /// No description provided for @suhoorRemind.
  ///
  /// In en, this message translates to:
  /// **'Suhoor in Ramadan'**
  String get suhoorRemind;

  /// No description provided for @suhoorRemindDesc.
  ///
  /// In en, this message translates to:
  /// **'45 minutes before Fajr'**
  String get suhoorRemindDesc;

  /// No description provided for @suhoorBody.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends at {time}'**
  String suhoorBody(Object time);

  /// No description provided for @widgetLiveRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan · 4×2'**
  String get widgetLiveRamadan;

  /// No description provided for @widgetLiveNames.
  ///
  /// In en, this message translates to:
  /// **'Name of the day · 2×2'**
  String get widgetLiveNames;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'es',
    'fr',
    'it',
    'ru',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return SAr();
    case 'en':
      return SEn();
    case 'es':
      return SEs();
    case 'fr':
      return SFr();
    case 'it':
      return SIt();
    case 'ru':
      return SRu();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

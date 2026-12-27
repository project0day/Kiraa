// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class SAr extends S {
  SAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'صلاتك. طريقك. سكينتك.';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get confirm => 'تأكيد';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get back => 'رجوع';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get done => 'تم';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get onboardingTitle1 => 'مرحبًا بك في KIRAA';

  @override
  String get onboardingBody1 =>
      'مواقيت صلاة دقيقة لموقعك، تُحسب لحظة بلحظة أينما كنت في العالم.';

  @override
  String get onboardingTitle2 => 'اعرف اتجاه القبلة';

  @override
  String get onboardingBody2 =>
      'بوصلة دقيقة وخريطة تفاعلية تبيّنان لك دائمًا اتجاه الكعبة.';

  @override
  String get onboardingTitle3 => 'القرآن معك';

  @override
  String get onboardingBody3 =>
      'اقرأ القرآن بالرسم العثماني واستمع إلى تلاوات جميلة.';

  @override
  String get onboardingStart => 'ابدأ';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get locTitle => 'اختر موقعك';

  @override
  String get locSubtitle => 'يستخدم KIRAA موقعك لحساب مواقيت الصلاة بدقة.';

  @override
  String get locAutoBtn => 'استخدم موقعي الحالي';

  @override
  String get locAutoDesc => 'تحديد دقيق عبر GPS';

  @override
  String get locOr => 'أو';

  @override
  String get locManualBtn => 'اختر مدينة';

  @override
  String get locSearchHint => 'ابحث عن مدينة…';

  @override
  String get locUseCityBtn => 'استخدم هذه المدينة';

  @override
  String get locLocating => 'جارٍ تحديد الموقع…';

  @override
  String get locPermissionDeniedTitle => 'الموقع غير متاح';

  @override
  String get locPermissionDeniedBody =>
      'تعذّر على KIRAA الوصول إلى موقعك. يمكنك اختيار مدينتك يدويًا وستُحسب المواقيت لإحداثياتها.';

  @override
  String get locOpenSettings => 'فتح الإعدادات';

  @override
  String get locServiceOffBody =>
      'خدمات الموقع متوقفة. فعّلها أو اختر مدينتك يدويًا.';

  @override
  String get locPickCityTitle => 'اختر مدينة';

  @override
  String get locDetected => 'تم تحديد الموقع';

  @override
  String get tabHome => 'الصلاة';

  @override
  String get tabQibla => 'القبلة';

  @override
  String get tabQuran => 'القرآن';

  @override
  String get nextPrayerLabel => 'الصلاة القادمة';

  @override
  String countdownHM(int h, int m) {
    return '$h س $m د';
  }

  @override
  String get todayPrayers => 'صلوات اليوم';

  @override
  String get viewSchedule => 'عرض المواقيت';

  @override
  String get verseOfDay => 'آية اليوم';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerPassed => 'انقضت';

  @override
  String get prayerCurrent => 'الآن';

  @override
  String get scheduleTitle => 'مواقيت الصلاة';

  @override
  String get scheduleLocation => 'الموقع';

  @override
  String get scheduleMethod => 'طريقة الحساب';

  @override
  String get scheduleAsr => 'حساب العصر';

  @override
  String get madhabStandard => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get madhabHanafi => 'الحنفي';

  @override
  String get scheduleTimezone => 'المنطقة الزمنية';

  @override
  String get sunriseNote => 'الشروق ليس صلاة، بل نهاية وقت الفجر.';

  @override
  String get methodMWL => 'رابطة العالم الإسلامي';

  @override
  String get methodISNA => 'الجمعية الإسلامية لأمريكا الشمالية (ISNA)';

  @override
  String get methodEgypt => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodMakkah => 'أم القرى، مكة المكرمة';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get methodTehran => 'معهد الجيوفيزياء، طهران';

  @override
  String get methodJafari => 'الشيعة الاثنا عشرية، الجعفري';

  @override
  String get methodDubai => 'دبي (الإمارات)';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodSingapore => 'سنغافورة';

  @override
  String get methodTurkey => 'رئاسة الشؤون الدينية، تركيا';

  @override
  String get qiblaTitle => 'القبلة';

  @override
  String get qiblaInstructions =>
      'أمسك الهاتف أفقيًا ودُر حتى تصبح الكعبة تحت العلامة العليا';

  @override
  String get qiblaAlignedMsg => 'أنت باتجاه القبلة';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° من الشمال';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km كم إلى الكعبة';
  }

  @override
  String get qiblaOpenMap => 'عرض على الخريطة';

  @override
  String get qiblaMapTitle => 'اتجاه القبلة';

  @override
  String get qiblaYourLocation => 'موقعك';

  @override
  String get qiblaKaabaLoc => 'الكعبة، مكة المكرمة';

  @override
  String get qiblaCompassUnavailable => 'البوصلة غير متاحة';

  @override
  String get qiblaCompassUnavailableBody =>
      'لا يحتوي جهازك على حساس بوصلة. استخدم الخريطة لمعرفة اتجاه القبلة.';

  @override
  String qiblaAccuracy(String acc) {
    return 'الدقة: $acc°';
  }

  @override
  String get quranTitle => 'القرآن الكريم';

  @override
  String get quranSearchHint => 'ابحث عن سورة…';

  @override
  String surahVerses(int n) {
    return 'عدد الآيات: $n';
  }

  @override
  String get surahMeccan => 'مكية';

  @override
  String get surahMedinan => 'مدنية';

  @override
  String get openReader => 'قراءة';

  @override
  String get openPlayer => 'استماع';

  @override
  String get basmalah => 'بسم الله الرحمن الرحيم';

  @override
  String verseLabel(int n) {
    return 'الآية $n';
  }

  @override
  String get fontSizeLabel => 'حجم الخط';

  @override
  String get readerHint => 'اضغط على آية لحفظ موضع القراءة';

  @override
  String get playerTitle => 'تلاوة القرآن';

  @override
  String get reciterLabel => 'القارئ';

  @override
  String get playingLabel => 'قيد التشغيل';

  @override
  String get pausedLabel => 'متوقف مؤقتًا';

  @override
  String get bufferingLabel => 'جارٍ التحميل المؤقت…';

  @override
  String get loadingLabel => 'جارٍ التحميل…';

  @override
  String get completedLabel => 'اكتملت';

  @override
  String get errorLabel => 'خطأ في التشغيل';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وأعد المحاولة.';

  @override
  String get errorServer =>
      'تعذّر الوصول إلى خادم الصوت. أعد المحاولة بعد قليل.';

  @override
  String get errorFormat => 'صيغة الصوت غير مدعومة على هذا الجهاز.';

  @override
  String get errorNotFound => 'هذه التلاوة غير متاحة. جرّب سورة أخرى.';

  @override
  String get playerNote => 'يُبث الصوت عبر الإنترنت، وتتكيف الجودة مع اتصالك.';

  @override
  String get prevSurah => 'السورة السابقة';

  @override
  String get nextSurah => 'السورة التالية';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get notificationsLabel => 'الإشعارات';

  @override
  String get appearanceLabel => 'المظهر';

  @override
  String get aboutLabel => 'حول التطبيق';

  @override
  String get calcMethodLabel => 'طريقة الحساب';

  @override
  String get asrMadhabLabel => 'حساب العصر';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get changeLocationBtn => 'تغيير الموقع';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get themeModeLabel => 'السمة';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'النظام';

  @override
  String get customBgTitle => 'خلفية مخصصة';

  @override
  String get customBgSubtitle => 'استخدم صورتك خلفيةً للتطبيق';

  @override
  String get customBgChooseBtn => 'اختر صورة';

  @override
  String get customBgReplaceBtn => 'استبدال الصورة';

  @override
  String get customBgActiveBadge => 'مفعّلة';

  @override
  String get standardBgTitle => 'الخلفيات الجاهزة';

  @override
  String get bgNone => 'لون موحّد';

  @override
  String get bgDefault => 'ليل زمردي';

  @override
  String get bgKaaba => 'الكعبة';

  @override
  String get bgNight => 'مسجد مضاء';

  @override
  String get bgDesert => 'كثبان الصحراء';

  @override
  String get bgArch => 'أقواس أندلسية';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notifMasterLabel => 'تذكير الصلاة';

  @override
  String get notifMasterDesc => 'إشعار واهتزاز عند دخول وقت كل صلاة';

  @override
  String get preRemindersLabel => 'تذكير مسبق';

  @override
  String get pre15Label => 'قبل 15 دقيقة';

  @override
  String get pre15Desc => 'استعد للصلاة القادمة';

  @override
  String get pre30Label => 'قبل 30 دقيقة';

  @override
  String get pre30Desc => 'تنبيه مبكر';

  @override
  String get soundTestLabel => 'تجربة صوت الإشعار';

  @override
  String get vibrationTestLabel => 'تجربة الاهتزاز';

  @override
  String get testNotifTitle => 'تذكير الصلاة';

  @override
  String get testNotifBody => 'هكذا سينبهك KIRAA عند وقت الصلاة.';

  @override
  String get testVibrationBody =>
      'يستخدم هذا الإشعار نمط الاهتزاز الخاص بوقت الصلاة.';

  @override
  String get exactAlarmHint =>
      'ليصل التذكير في دقيقته، اسمح لـ KIRAA بضبط المنبهات والتذكيرات من إعدادات النظام.';

  @override
  String get exactAlarmOpen => 'فتح إعدادات المنبهات';

  @override
  String get notifPermissionTitle => 'الإشعارات محظورة';

  @override
  String get notifPermissionBody => 'يحتاج KIRAA إلى إذنك لعرض تذكيرات الصلاة.';

  @override
  String get grantBtn => 'سماح';

  @override
  String get notifScheduledOk => 'تمت جدولة التذكيرات';

  @override
  String get aboutTitle => 'حول KIRAA';

  @override
  String get aboutBody =>
      'KIRAA تطبيق لصلاة المسلم: مواقيت دقيقة، وبوصلة للقبلة، والقرآن كاملًا مع التلاوات، مع احترام خصوصيتك. بلا حساب ولا تتبع ولا إعلانات. لا يرسل الطقس سوى الإحداثيات التقريبية لمدينتك، ويمكن إيقافه من المظهر.';

  @override
  String get versionLabel => 'الإصدار';

  @override
  String get supportTitle => 'ادعم المشروع';

  @override
  String get supportBody =>
      'تطبيق KIRAA مجاني وبلا إعلانات. إن أعجبك، يمكنك دعوة المطوّر إلى فنجان قهوة عبر Ko-fi.';

  @override
  String get cryptoTitle => 'العملات الرقمية';

  @override
  String get cryptoHint => 'اضغط على العنوان لنسخه.';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get gramComment => 'تعليق تحويل Gram';

  @override
  String get gramCommentHint =>
      'أضف هذا التعليق عند تحويل Gram، وإلا فقد لا يصل.';

  @override
  String get licensesLabel => 'تراخيص المصادر المفتوحة';

  @override
  String get sourcesLabel => 'المصادر';

  @override
  String get sourcesBody =>
      'مواقيت الصلاة: خوارزمية adhan · نص القرآن: الرسم العثماني · التلاوات: quranicaudio.com';

  @override
  String get quoteTitle => 'آية';

  @override
  String get quoteRefresh => 'آية أخرى';

  @override
  String get exitConfirm => 'اضغط رجوع مرة أخرى للخروج';

  @override
  String get errorGenericTitle => 'حدث خطأ ما';

  @override
  String get errorCalcBody =>
      'تعذّر حساب المواقيت لهذا الموقع. جرّب موقعًا أو طريقة أخرى.';

  @override
  String get permissionsJustification =>
      'يستخدم KIRAA موقعك لحساب المواقيت واتجاه القبلة فقط، ولا يتتبعك أبدًا.';

  @override
  String notifTimeFor(String prayer) {
    return 'حان وقت $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer بعد $minutes دقيقة.';
  }

  @override
  String get accentColorLabel => 'لون التمييز';

  @override
  String get accentDefault => 'ذهبي';

  @override
  String get accentCustom => 'مخصص';

  @override
  String get themeColorLabel => 'لون سمة التطبيق';

  @override
  String get themeColorDefault => 'افتراضي';

  @override
  String get themeColorHint =>
      'يعيد تلوين التطبيق كله، الأسطح والبطاقات والتمييز، في السمتين الداكنة والفاتحة.';

  @override
  String get bgStyleLabel => 'خلفية التطبيق';

  @override
  String get bgStylePhotos => 'صور';

  @override
  String get bgStyleSolid => 'لون';

  @override
  String get bgStyleGradient => 'تدرّج';

  @override
  String get gradTopLabel => 'أعلى';

  @override
  String get gradBottomLabel => 'أسفل';

  @override
  String get pickColorTitle => 'اختر لونًا';

  @override
  String get notifStyleLabel => 'نمط الإشعار';

  @override
  String get notifStyleSound => 'إشعار مع صوت';

  @override
  String get notifStyleSoundDesc => 'صوت واهتزاز عند وقت الصلاة';

  @override
  String get notifStyleVibrate => 'إشعار + اهتزاز';

  @override
  String get notifStyleVibrateDesc => 'بلا صوت، اهتزاز فقط';

  @override
  String get notifStyleSilent => 'إشعار فقط';

  @override
  String get notifStyleSilentDesc => 'إشعار هادئ بلا صوت ولا اهتزاز';

  @override
  String get settingsSectionGeneral => 'عام';

  @override
  String get settingsSectionPrayer => 'الصلاة والحساب';

  @override
  String get settingsWidgetsLabel => 'أدوات الشاشة الرئيسية';

  @override
  String get settingsWidgetsDesc => '25 أداة · شفافية حسب اختيارك';

  @override
  String get widgetsScreenTitle => 'الأدوات';

  @override
  String get widgetsIntro =>
      'اختر لونًا وأضف أداة إلى الشاشة الرئيسية. لتغيير الألوان والشفافية لاحقًا: اضغط مطولًا على الأداة ← «الإعدادات».';

  @override
  String get widgetFamilyNext => 'الصلاة القادمة مع عد تنازلي';

  @override
  String get widgetFamilyTimes => 'مواقيت اليوم، الأوقات الستة';

  @override
  String get widgetFamilyDate => 'التاريخ الميلادي والهجري';

  @override
  String get widgetFamilyQibla => 'القبلة، اتجاه مكة';

  @override
  String get widgetFamilyQuote => 'آية اليوم';

  @override
  String get widgetsHowTo =>
      'يدويًا: اضغط مطولًا على مكان فارغ في الشاشة الرئيسية ← الأدوات ← KIRAA.';

  @override
  String get widgetsRefreshBtn => 'تحديث الأدوات';

  @override
  String get widgetsRefreshDone => 'تم تحديث الأدوات';

  @override
  String get notifSectionPermissions => 'أذونات النظام';

  @override
  String get notifPermGranted => 'مسموح';

  @override
  String get notifPermDenied => 'مرفوض';

  @override
  String get notifPermNotifications => 'الإشعارات';

  @override
  String get notifPermExact => 'المنبهات الدقيقة';

  @override
  String get notifPermBattery => 'البطارية';

  @override
  String get notifBatteryOk => 'بلا قيود ✓';

  @override
  String get notifBatteryRestricted => 'محسّنة من النظام';

  @override
  String get notifBatteryHint =>
      'بعض الهواتف (شاومي وهواوي وسامسونج…) تؤخر التذكيرات أو توقفها. اضغط «البطارية» واسمح لـ KIRAA بتجاهل تحسين البطارية لتصل في دقيقتها.';

  @override
  String get notifSectionPrayers => 'تذكير لكل صلاة';

  @override
  String get notifSectionTests => 'تجارب';

  @override
  String get locNoCities =>
      'لم يُعثر على مدينة. جرّب الاسم بالإنجليزية أو الفرنسية.';

  @override
  String locCitiesCount(int n) {
    return '$n مكان، يعمل دون إنترنت';
  }

  @override
  String get notifStateOff => 'معطّلة';

  @override
  String get methodAuto => 'تلقائي (حسب المنطقة)';

  @override
  String get methodFrance => 'اتحاد مسلمي فرنسا (12°)';

  @override
  String get methodRussia => 'الإدارة الدينية لمسلمي روسيا';

  @override
  String get methodMorocco => 'وزارة الأوقاف، المغرب';

  @override
  String get adjustLabel => 'ضبط المواقيت';

  @override
  String get adjustDesc => 'طابق كل وقت مع مسجدك بالدقيقة.';

  @override
  String get adjustNone => 'بلا ضبط';

  @override
  String get adjustActive => 'المواقيت مضبوطة';

  @override
  String get scheduledTestLabel => 'تجربة تذكير بعد 10 ثوانٍ';

  @override
  String get scheduledTestDesc => 'أقفل الهاتف: يجب أن يصل التذكير وحده';

  @override
  String get scheduledTestDone => 'تمت جدولة التذكير. يصل بعد 10 ثوانٍ.';

  @override
  String get creditsLabel => 'شكر وتقدير';

  @override
  String get timeLeft => 'الوقت المتبقي';

  @override
  String notifPlannedCount(int n) {
    return 'التذكيرات المجدولة: $n';
  }

  @override
  String get qiblaMapMe => 'أنا';

  @override
  String get qiblaMapRoute => 'المسار كاملًا';

  @override
  String get qiblaKaabaShort => 'الكعبة';

  @override
  String leftHm(int h, int m) {
    return 'بقي $h س $m د';
  }

  @override
  String leftM(int m) {
    return 'بقي $m د';
  }

  @override
  String get weatherClear => 'صحو';

  @override
  String get weatherPartly => 'غائم جزئيًا';

  @override
  String get weatherCloudy => 'غائم';

  @override
  String get weatherFog => 'ضباب';

  @override
  String get weatherRain => 'مطر';

  @override
  String get weatherSnow => 'ثلج';

  @override
  String get weatherStorm => 'عاصفة';

  @override
  String get moonNew => 'محاق';

  @override
  String get moonWaxingCrescent => 'هلال متزايد';

  @override
  String get moonFirstQuarter => 'تربيع أول';

  @override
  String get moonWaxingGibbous => 'أحدب متزايد';

  @override
  String get moonFull => 'بدر';

  @override
  String get moonWaningGibbous => 'أحدب متناقص';

  @override
  String get moonLastQuarter => 'تربيع أخير';

  @override
  String get moonWaningCrescent => 'هلال متناقص';

  @override
  String moonToday(String name, int percent) {
    return 'القمر اليوم: $name، الإضاءة $percent%';
  }

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String get presetsLabel => 'السمات';

  @override
  String get presetEmerald => 'زمرد';

  @override
  String get presetMidnight => 'منتصف الليل';

  @override
  String get presetLagoon => 'بحيرة';

  @override
  String get presetGarnet => 'عقيق';

  @override
  String get presetGraphite => 'جرافيت';

  @override
  String get presetSand => 'رمل';

  @override
  String get presetDawn => 'فجر';

  @override
  String get presetMint => 'نعناع';

  @override
  String get homeBgLabel => 'خلفية الرئيسية';

  @override
  String get bgStyleSky => 'سماء';

  @override
  String get skyHint =>
      'تعبر الشمس السماء من الشروق إلى المغرب، وفي الليل النجوم وطور القمر الحقيقي.';

  @override
  String get liveSkyLabel => 'الشمس والقمر والنجوم';

  @override
  String get liveSkyHint => 'فوق خلفيتك. أوقفها لتبقى بسيطة.';

  @override
  String get weatherLabel => 'الطقس بجانب المدينة';

  @override
  String get weatherHint =>
      'المصدر: Open-Meteo. تُرسل فقط إحداثيات مقربة إلى نحو 10 كم.';

  @override
  String get shapeTop => 'أعلى';

  @override
  String get shapeBottom => 'أسفل';

  @override
  String get shapeCorner => 'زاوية';

  @override
  String get shapeGlow => 'توهج';

  @override
  String get shapeSoft => 'ناعم';

  @override
  String get ownColors => 'ألوان خاصة';

  @override
  String get themeColors => 'ألوان السمة';

  @override
  String get ownPhoto => 'صورتك';

  @override
  String get accentOfTheme => 'السمة';

  @override
  String get autoThemeLabel => 'فاتح نهارًا، داكن ليلًا';

  @override
  String get autoThemeHint => 'يتبع الهاتف: اختر سمة فاتحة وأخرى داكنة';

  @override
  String get appearanceReset => 'إعادة ضبط';

  @override
  String get appearanceResetDone => 'تمت استعادة المظهر الافتراضي';

  @override
  String get ayahDisplayLabel => 'طريقة عرض الآيات';

  @override
  String get ayahArabic => 'العربية';

  @override
  String get ayahTranslit => 'النطق';

  @override
  String get ayahTranslation => 'الترجمة';

  @override
  String get ayahDisplayHint => 'فعّل ما تشاء منها، معًا أو منفردة';

  @override
  String get translationLangLabel => 'لغة الترجمة';

  @override
  String get mosqueLabel => 'المسجد';

  @override
  String get mosqueHint => 'أوقفه لتبقى السماء وحدها';

  @override
  String get qiblaMapTurn => 'دُر حتى يصبح السهم أخضر';

  @override
  String get photoFrameTitle => 'ضبط الصورة';

  @override
  String get photoFrameHint =>
      'اسحب الصورة وقرّب بإصبعين. تبيّن الدائرة أعلى نقطة للقمر، فاترك السماء مفتوحة هناك.';

  @override
  String get photoFrameError => 'تعذّر فتح هذه الصورة. اختر غيرها.';

  @override
  String get mosquePalm => 'نخلة';

  @override
  String get mosqueLake => 'على الماء';

  @override
  String get mosqueCourt => 'مئذنتان';

  @override
  String get locRecent => 'الأخيرة';

  @override
  String get locPopular => 'مدن كبرى';

  @override
  String get widgetsAddBtn => 'إضافة إلى الشاشة الرئيسية';

  @override
  String get widgetsPinAsked =>
      'أكّد في نافذة الهاتف. إن لم تظهر، اسمح لـ KIRAA بـ «اختصارات الشاشة الرئيسية» من إعدادات الهاتف، أو أضف الأداة يدويًا.';

  @override
  String get widgetsLiveTitle => 'عد تنازلي بالثانية';

  @override
  String get widgetsClassicTitle => 'كلاسيكية';

  @override
  String get widgetGlass => 'زجاج';

  @override
  String get widgetLiveCount => 'عد تنازلي · 2×2';

  @override
  String get widgetLiveRing => 'حلقة · 2×2';

  @override
  String get widgetLiveStrip => 'شريط · 4×1';

  @override
  String get widgetLiveMini => 'مصغّرة · 2×1';

  @override
  String get widgetLiveSky => 'السماء والمسجد · 4×2';

  @override
  String get widgetLiveDay => 'عد تنازلي ومواقيت اليوم · 4×2';

  @override
  String get widgetLiveArc => 'مسار الشمس · 4×2';

  @override
  String get widgetLiveFive => 'الصلوات الخمس · 4×2';

  @override
  String get moreTitle => 'المزيد';

  @override
  String get prayerJumua => 'الجمعة';

  @override
  String get calendarTitle => 'تقويم الصلوات';

  @override
  String get calendarSubtitle => 'كل يوم لسنة قادمة';

  @override
  String get calendarTimes => 'مواقيت الصلاة';

  @override
  String get calendarDates => 'أيام مهمة';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      many: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'التواريخ الهجرية حسب تقويم أم القرى، وقد تختلف يومًا عن إعلان مسجدك. يمكنك تصحيحها في صفحة رمضان.';

  @override
  String get eventNewYear => 'رأس السنة الهجرية';

  @override
  String get eventAshura => 'يوم عاشوراء';

  @override
  String get eventRamadan => 'بداية رمضان';

  @override
  String get eventEidFitr => 'عيد الفطر';

  @override
  String get eventArafah => 'يوم عرفة';

  @override
  String get eventEidAdha => 'عيد الأضحى';

  @override
  String get ramadanTitle => 'رمضان';

  @override
  String get ramadanDays => 'الأيام حتى رمضان';

  @override
  String ramadanDayN(Object n) {
    return 'اليوم $n';
  }

  @override
  String get ramadanToIftar => 'حتى الإفطار';

  @override
  String get ramadanToSuhoor => 'حتى نهاية السحور';

  @override
  String get suhoorLabel => 'السحور حتى';

  @override
  String get iftarLabel => 'الإفطار';

  @override
  String get ramadanCalendar => 'إمساكية الصيام';

  @override
  String get hijriShift => 'تعديل رؤية الهلال';

  @override
  String get hijriShiftDesc => 'إذا بدأ الشهر في مسجدك قبل يوم أو بعده';

  @override
  String get iftarDua => 'دعاء الإفطار';

  @override
  String get tasbihTitle => 'التسبيح';

  @override
  String get tasbihTap => 'اضغط في أي مكان من الدائرة';

  @override
  String tasbihRound(Object n) {
    return 'الدورة $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'اليوم: $n';
  }

  @override
  String get tasbihReset => 'تصفير';

  @override
  String get azkarTitle => 'الأذكار';

  @override
  String get azkarMorning => 'الصباح';

  @override
  String get azkarEvening => 'المساء';

  @override
  String get azkarPrayer => 'بعد الصلاة';

  @override
  String get azkarSleep => 'قبل النوم';

  @override
  String get azkarDone => 'اكتملت الأذكار';

  @override
  String get azkarAgain => 'البدء من جديد';

  @override
  String get namesTitle => 'أسماء الله الحسنى';

  @override
  String get nameOfDay => 'اسم اليوم';

  @override
  String get mosquesTitle => 'المساجد القريبة';

  @override
  String get mosqueUnnamed => 'مسجد';

  @override
  String get mosquesNone => 'لم يُعثر على مساجد قريبة';

  @override
  String get mosquesError => 'تعذّر تحميل القائمة. تحقق من الاتصال.';

  @override
  String get mosqueRoute => 'الاتجاهات';

  @override
  String get mosquesPrivacy =>
      'بيانات OpenStreetMap. يُرسل مكان تقريبي فقط، نحو 1 كم.';

  @override
  String kmShort(Object n) {
    return '$n كم';
  }

  @override
  String mShort(Object n) {
    return '$n م';
  }

  @override
  String get downloadsTitle => 'القرآن دون إنترنت';

  @override
  String get downloadAll => 'تنزيل القرآن كاملًا';

  @override
  String get downloadStop => 'إيقاف';

  @override
  String get downloadDelete => 'حذف التنزيلات';

  @override
  String downloadsUsed(Object mb, Object n) {
    return 'تم تنزيل $n من 114 · $mb م.ب';
  }

  @override
  String get downloadsHint =>
      'يشغل القرآن كاملًا 1–2 غ.ب، ويُفضّل Wi-Fi. أبقِ التطبيق مفتوحًا حتى النهاية.';

  @override
  String get downloadFailed =>
      'انقطع التنزيل. تحقق من الاتصال والمساحة المتاحة.';

  @override
  String get downloadOne => 'تنزيل';

  @override
  String get downloaded => 'تم التنزيل';

  @override
  String get sleepTimer => 'مؤقت النوم';

  @override
  String get sleepOff => 'متوقف';

  @override
  String minutesN(Object n) {
    return '$n د';
  }

  @override
  String get playStop => 'سورة واحدة';

  @override
  String get playNext => 'متتابع';

  @override
  String get playRepeat => 'تكرار';

  @override
  String get memorizeTitle => 'الحفظ';

  @override
  String get memorizeFrom => 'من الآية';

  @override
  String get memorizeTo => 'إلى الآية';

  @override
  String get memorizeTimes => 'تكرار كل آية';

  @override
  String get memorizePause => 'توقف للترديد';

  @override
  String get memorizeLoop => 'تكرار المقطع';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'الآية $v · التكرار $i من $n';
  }

  @override
  String get adhanTitle => 'الأذان';

  @override
  String get adhanChime => 'نغمة قصيرة';

  @override
  String get adhanMedina => 'المدينة المنورة، المسجد النبوي';

  @override
  String get adhanDoha => 'الدوحة، قطر';

  @override
  String get adhanAzeez => 'عاقب عزيز، أذان قصير';

  @override
  String get adhanFor => 'الأذان لصلاة';

  @override
  String get adhanFajrNote =>
      'للفجر أذان خاص به فيه «الصلاة خير من النوم». والصلوات التي بلا أذان لها النغمة القصيرة.';

  @override
  String get adhanLoud => 'حتى في الوضع الصامت';

  @override
  String get adhanLoudDesc => 'يعمل الأذان بمستوى صوت المنبه';

  @override
  String get adhanNeedSound => 'يتطلب الأذان النمط مع الصوت';

  @override
  String get extraReminders => 'تذكيرات أخرى';

  @override
  String get kahfLabel => 'سورة الكهف يوم الجمعة';

  @override
  String get kahfBody => 'اليوم الجمعة. حان وقت قراءة سورة الكهف.';

  @override
  String get azkarRemind => 'أذكار الصباح والمساء';

  @override
  String get azkarMorningBody => 'حان وقت أذكار الصباح';

  @override
  String get azkarEveningBody => 'حان وقت أذكار المساء';

  @override
  String get suhoorRemind => 'السحور في رمضان';

  @override
  String get suhoorRemindDesc => 'قبل الفجر بـ 45 دقيقة';

  @override
  String suhoorBody(Object time) {
    return 'ينتهي السحور الساعة $time';
  }

  @override
  String get widgetLiveRamadan => 'رمضان · 4×2';

  @override
  String get widgetLiveNames => 'اسم اليوم · 2×2';
}

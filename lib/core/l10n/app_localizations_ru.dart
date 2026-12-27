// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class SRu extends S {
  SRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'Ваши молитвы. Ваш путь. Ваш покой.';

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get retry => 'Повторить';

  @override
  String get back => 'Назад';

  @override
  String get today => 'Сегодня';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get done => 'Готово';

  @override
  String get skip => 'Пропустить';

  @override
  String get onboardingTitle1 => 'Добро пожаловать в KIRAA';

  @override
  String get onboardingBody1 =>
      'Точное время намаза для вашего местоположения, рассчитанное в реальном времени — где бы вы ни находились.';

  @override
  String get onboardingTitle2 => 'Найдите Киблу';

  @override
  String get onboardingBody2 =>
      'Точный компас и интерактивная карта всегда покажут направление на Каабу.';

  @override
  String get onboardingTitle3 => 'Коран всегда с вами';

  @override
  String get onboardingBody3 =>
      'Читайте Коран в изящном усманском шрифте и слушайте прекрасные рецитации.';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get locTitle => 'Выберите местоположение';

  @override
  String get locSubtitle =>
      'KIRAA использует ваше местоположение для расчёта точного времени намаза.';

  @override
  String get locAutoBtn => 'Использовать моё местоположение';

  @override
  String get locAutoDesc => 'Точное определение по GPS';

  @override
  String get locOr => 'или';

  @override
  String get locManualBtn => 'Выбрать город';

  @override
  String get locSearchHint => 'Поиск города…';

  @override
  String get locUseCityBtn => 'Использовать этот город';

  @override
  String get locLocating => 'Определение местоположения…';

  @override
  String get locPermissionDeniedTitle => 'Местоположение недоступно';

  @override
  String get locPermissionDeniedBody =>
      'KIRAA не смогла получить доступ к вашему местоположению. Выберите город вручную — время будет рассчитано по его координатам.';

  @override
  String get locOpenSettings => 'Открыть настройки';

  @override
  String get locServiceOffBody =>
      'Службы геолокации отключены. Включите их или выберите город вручную.';

  @override
  String get locPickCityTitle => 'Выбор города';

  @override
  String get locDetected => 'Местоположение определено';

  @override
  String get tabHome => 'Намаз';

  @override
  String get tabQibla => 'Кибла';

  @override
  String get tabQuran => 'Коран';

  @override
  String get nextPrayerLabel => 'Следующий намаз';

  @override
  String countdownHM(int h, int m) {
    return '$h ч $m мин';
  }

  @override
  String get todayPrayers => 'Намазы на сегодня';

  @override
  String get viewSchedule => 'Открыть расписание';

  @override
  String get verseOfDay => 'Аят дня';

  @override
  String get prayerFajr => 'Фаджр';

  @override
  String get prayerSunrise => 'Восход';

  @override
  String get prayerDhuhr => 'Зухр';

  @override
  String get prayerAsr => 'Аср';

  @override
  String get prayerMaghrib => 'Магриб';

  @override
  String get prayerIsha => 'Иша';

  @override
  String get prayerPassed => 'Прошла';

  @override
  String get prayerCurrent => 'Идёт';

  @override
  String get scheduleTitle => 'Расписание намаза';

  @override
  String get scheduleLocation => 'Местоположение';

  @override
  String get scheduleMethod => 'Метод расчёта';

  @override
  String get scheduleAsr => 'Расчёт Асра';

  @override
  String get madhabStandard => 'Стандартный (Шафи\'и, Малики, Ханбали)';

  @override
  String get madhabHanafi => 'Ханафитский';

  @override
  String get scheduleTimezone => 'Часовой пояс';

  @override
  String get sunriseNote =>
      'Восход — не молитва: он отмечает конец времени Фаджра.';

  @override
  String get methodMWL => 'Всемирная исламская лига';

  @override
  String get methodISNA => 'Исламское общество Северной Америки (ISNA)';

  @override
  String get methodEgypt => 'Главное управление топографии Египта';

  @override
  String get methodMakkah => 'Умм аль-Кура, Мекка';

  @override
  String get methodKarachi => 'Университет исламских наук, Карачи';

  @override
  String get methodTehran => 'Институт геофизики, Тегеран';

  @override
  String get methodJafari => 'Шиитский Джафари';

  @override
  String get methodDubai => 'Дубай (ОАЭ)';

  @override
  String get methodKuwait => 'Кувейт';

  @override
  String get methodQatar => 'Катар';

  @override
  String get methodSingapore => 'Сингапур';

  @override
  String get methodTurkey => 'Диянет, Турция';

  @override
  String get qiblaTitle => 'Кибла';

  @override
  String get qiblaInstructions =>
      'Держите телефон горизонтально и поворачивайтесь, пока Кааба не окажется под верхней меткой';

  @override
  String get qiblaAlignedMsg => 'Выровнено по Кибле';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° от Севера';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km км до Каабы';
  }

  @override
  String get qiblaOpenMap => 'Показать на карте';

  @override
  String get qiblaMapTitle => 'Направление Киблы';

  @override
  String get qiblaYourLocation => 'Ваше местоположение';

  @override
  String get qiblaKaabaLoc => 'Кааба, Мекка';

  @override
  String get qiblaCompassUnavailable => 'Компас недоступен';

  @override
  String get qiblaCompassUnavailableBody =>
      'Ваше устройство не предоставляет датчик компаса. Используйте карту, чтобы найти направление Киблы.';

  @override
  String qiblaAccuracy(String acc) {
    return 'Точность: $acc°';
  }

  @override
  String get quranTitle => 'Коран';

  @override
  String get quranSearchHint => 'Поиск суры…';

  @override
  String surahVerses(int n) {
    return 'Аятов: $n';
  }

  @override
  String get surahMeccan => 'Мекканская';

  @override
  String get surahMedinan => 'Мединская';

  @override
  String get openReader => 'Читать';

  @override
  String get openPlayer => 'Слушать';

  @override
  String get basmalah => 'Во имя Аллаха, Милостивого, Милосердного';

  @override
  String verseLabel(int n) {
    return 'Аят $n';
  }

  @override
  String get fontSizeLabel => 'Размер текста';

  @override
  String get readerHint => 'Нажмите на аят, чтобы сохранить закладку';

  @override
  String get playerTitle => 'Рецитация Корана';

  @override
  String get reciterLabel => 'Чтец';

  @override
  String get playingLabel => 'Воспроизведение';

  @override
  String get pausedLabel => 'Пауза';

  @override
  String get bufferingLabel => 'Буферизация…';

  @override
  String get loadingLabel => 'Загрузка…';

  @override
  String get completedLabel => 'Завершено';

  @override
  String get errorLabel => 'Ошибка воспроизведения';

  @override
  String get errorNetwork =>
      'Нет подключения к интернету. Проверьте сеть и повторите попытку.';

  @override
  String get errorServer =>
      'Аудиосервер недоступен. Повторите попытку чуть позже.';

  @override
  String get errorFormat => 'Формат аудио не поддерживается этим устройством.';

  @override
  String get errorNotFound =>
      'Этот файл рецитации недоступен. Попробуйте другую суру.';

  @override
  String get playerNote =>
      'Аудио транслируется онлайн — качество подстраивается под соединение.';

  @override
  String get prevSurah => 'Предыдущая сура';

  @override
  String get nextSurah => 'Следующая сура';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get languageLabel => 'Язык';

  @override
  String get notificationsLabel => 'Уведомления';

  @override
  String get appearanceLabel => 'Оформление';

  @override
  String get aboutLabel => 'О приложении';

  @override
  String get calcMethodLabel => 'Метод расчёта';

  @override
  String get asrMadhabLabel => 'Расчёт Асра';

  @override
  String get locationLabel => 'Местоположение';

  @override
  String get changeLocationBtn => 'Изменить местоположение';

  @override
  String get appearanceTitle => 'Оформление';

  @override
  String get themeModeLabel => 'Тема';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeSystem => 'Системная';

  @override
  String get customBgTitle => 'Свой фон';

  @override
  String get customBgSubtitle =>
      'Используйте собственное фото как фон приложения';

  @override
  String get customBgChooseBtn => 'Выбрать фото';

  @override
  String get customBgReplaceBtn => 'Заменить фото';

  @override
  String get customBgActiveBadge => 'Активен';

  @override
  String get standardBgTitle => 'Стандартные фоны';

  @override
  String get bgNone => 'Однотонный';

  @override
  String get bgDefault => 'Изумрудная ночь';

  @override
  String get bgKaaba => 'Кааба';

  @override
  String get bgNight => 'Освещённая мечеть';

  @override
  String get bgDesert => 'Дюны пустыни';

  @override
  String get bgArch => 'Мавританские арки';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notifMasterLabel => 'Напоминания о намазе';

  @override
  String get notifMasterDesc =>
      'Показывать уведомление и вибрировать во время каждой молитвы';

  @override
  String get preRemindersLabel => 'Предварительные напоминания';

  @override
  String get pre15Label => 'За 15 минут';

  @override
  String get pre15Desc => 'Подготовиться к предстоящей молитве';

  @override
  String get pre30Label => 'За 30 минут';

  @override
  String get pre30Desc => 'Заблаговременное оповещение';

  @override
  String get soundTestLabel => 'Проверить звук уведомлений';

  @override
  String get vibrationTestLabel => 'Проверить вибрацию';

  @override
  String get testNotifTitle => 'Напоминание о намазе';

  @override
  String get testNotifBody => 'Так KIRAA уведомит вас во время молитвы.';

  @override
  String get testVibrationBody =>
      'Это уведомление несёт шаблон вибрации, используемый во время молитвы.';

  @override
  String get exactAlarmHint =>
      'Чтобы напоминания срабатывали в точную минуту, разрешите KIRAA настраивать будильники и напоминания в системных настройках.';

  @override
  String get exactAlarmOpen => 'Открыть настройки будильников';

  @override
  String get notifPermissionTitle => 'Уведомления заблокированы';

  @override
  String get notifPermissionBody =>
      'KIRAA требуется разрешение для показа напоминаний о намазе.';

  @override
  String get grantBtn => 'Разрешить';

  @override
  String get notifScheduledOk => 'Напоминания запланированы';

  @override
  String get aboutTitle => 'О KIRAA';

  @override
  String get aboutBody =>
      'KIRAA — премиальное приложение для мусульманской молитвы: точное время намаза, надёжный компас Киблы и полный Коран с рецитациями — с уважением к вашей приватности. Без аккаунтов, без слежки, без рекламы. Для погоды отправляются только примерные координаты города, это можно выключить в «Оформлении».';

  @override
  String get versionLabel => 'Версия';

  @override
  String get supportTitle => 'Поддержать проект';

  @override
  String get supportBody =>
      'KIRAA бесплатна и без рекламы. Если приложение нравится, можно угостить автора кофе на Ko-fi.';

  @override
  String get cryptoTitle => 'Криптовалюта';

  @override
  String get cryptoHint => 'Нажмите на адрес, чтобы скопировать.';

  @override
  String get copy => 'Скопировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get gramComment => 'Комментарий для Gram';

  @override
  String get gramCommentHint =>
      'Укажите этот комментарий при переводе Gram, иначе он может не дойти.';

  @override
  String get licensesLabel => 'Лицензии open source';

  @override
  String get sourcesLabel => 'Источники';

  @override
  String get sourcesBody =>
      'Время: алгоритм adhan · Текст Корана: усманский текст · Рецитации: quranicaudio.com';

  @override
  String get quoteTitle => 'Аят';

  @override
  String get quoteRefresh => 'Другой аят';

  @override
  String get exitConfirm => 'Нажмите назад ещё раз для выхода';

  @override
  String get errorGenericTitle => 'Что-то пошло не так';

  @override
  String get errorCalcBody =>
      'Не удалось рассчитать время намаза для этого местоположения. Попробуйте другое место или метод.';

  @override
  String get permissionsJustification =>
      'KIRAA использует ваше местоположение только для расчёта времени намаза и направления Киблы — никогда для слежки.';

  @override
  String notifTimeFor(String prayer) {
    return 'Время молитвы $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer через $minutes минут.';
  }

  @override
  String get accentColorLabel => 'Цвет акцента';

  @override
  String get accentDefault => 'Золото';

  @override
  String get accentCustom => 'Своя';

  @override
  String get themeColorLabel => 'Цвет темы';

  @override
  String get themeColorDefault => 'Стандарт';

  @override
  String get themeColorHint =>
      'Перекрашивает всё приложение — поверхности, карточки и акценты — в выбранный цвет. Работает и в тёмной, и в светлой теме.';

  @override
  String get bgStyleLabel => 'Фон приложения';

  @override
  String get bgStylePhotos => 'Фото';

  @override
  String get bgStyleSolid => 'Цвет';

  @override
  String get bgStyleGradient => 'Градиент';

  @override
  String get gradTopLabel => 'Верх';

  @override
  String get gradBottomLabel => 'Низ';

  @override
  String get pickColorTitle => 'Выберите цвет';

  @override
  String get notifStyleLabel => 'Стиль уведомлений';

  @override
  String get notifStyleSound => 'Пуш со звуком';

  @override
  String get notifStyleSoundDesc => 'Мелодия и вибрация в момент намаза';

  @override
  String get notifStyleVibrate => 'Пуш + вибрация';

  @override
  String get notifStyleVibrateDesc => 'Тихий пуш, только вибрация';

  @override
  String get notifStyleSilent => 'Только пуш';

  @override
  String get notifStyleSilentDesc => 'Тихое уведомление без звука и вибрации';

  @override
  String get settingsSectionGeneral => 'Общие';

  @override
  String get settingsSectionPrayer => 'Намаз и расчёт';

  @override
  String get settingsWidgetsLabel => 'Виджеты экрана';

  @override
  String get settingsWidgetsDesc => '25 виджетов · прозрачность на выбор';

  @override
  String get widgetsScreenTitle => 'Виджеты';

  @override
  String get widgetsIntro =>
      'Выберите цвет и добавьте виджет на главный экран. Цвет и прозрачность потом: удержите готовый виджет → «Настроить».';

  @override
  String get widgetFamilyNext => 'Следующий намаз — живой обратный отсчёт';

  @override
  String get widgetFamilyTimes => 'Времена дня — все 6 молитв';

  @override
  String get widgetFamilyDate => 'Дата — григорианская и хиджра';

  @override
  String get widgetFamilyQibla => 'Кибла — направление на Мекку';

  @override
  String get widgetFamilyQuote => 'Аят дня';

  @override
  String get widgetsHowTo =>
      'Вручную: долгое нажатие на пустом месте главного экрана → Виджеты → KIRAA.';

  @override
  String get widgetsRefreshBtn => 'Обновить виджеты';

  @override
  String get widgetsRefreshDone => 'Виджеты обновлены';

  @override
  String get notifSectionPermissions => 'Системные разрешения';

  @override
  String get notifPermGranted => 'Разрешено';

  @override
  String get notifPermDenied => 'Не разрешено';

  @override
  String get notifPermNotifications => 'Уведомления';

  @override
  String get notifPermExact => 'Точные будильники';

  @override
  String get notifPermBattery => 'Батарея';

  @override
  String get notifBatteryOk => 'Оптимизация отключена ✓';

  @override
  String get notifBatteryRestricted => 'Оптимизируется системой';

  @override
  String get notifBatteryHint =>
      'Некоторые телефоны (Xiaomi, Huawei, Samsung…) откладывают или убивают напоминания. Нажмите «Батарея» и разрешите KIRAA игнорировать оптимизацию батареи — напоминания будут приходить минута в минуту.';

  @override
  String get notifSectionPrayers => 'Напоминания по каждой молитве';

  @override
  String get notifSectionTests => 'Проверка';

  @override
  String get locNoCities =>
      'Город не найден. Попробуйте другое название (фр., англ., рус. или исп.).';

  @override
  String locCitiesCount(int n) {
    return 'Мест в базе: $n, интернет не нужен';
  }

  @override
  String get notifStateOff => 'Отключены';

  @override
  String get methodAuto => 'Автоматически (по региону)';

  @override
  String get methodFrance => 'Мусульмане Франции (12°)';

  @override
  String get methodRussia => 'ДУМ России (16°/15°)';

  @override
  String get methodMorocco => 'Министерство Хабус, Марокко';

  @override
  String get adjustLabel => 'Поправка времени';

  @override
  String get adjustDesc =>
      'Подгоните каждое время под вашу мечеть с точностью до минуты.';

  @override
  String get adjustNone => 'Без поправок';

  @override
  String get adjustActive => 'Время скорректировано';

  @override
  String get scheduledTestLabel => 'Проверить напоминание через 10 секунд';

  @override
  String get scheduledTestDesc =>
      'Заблокируйте телефон: напоминание должно прийти само';

  @override
  String get scheduledTestDone =>
      'Напоминание поставлено, придёт через 10 секунд.';

  @override
  String get creditsLabel => 'Графика и шрифты';

  @override
  String get timeLeft => 'Осталось';

  @override
  String notifPlannedCount(int n) {
    return 'Запланировано напоминаний: $n';
  }

  @override
  String get qiblaMapMe => 'Я';

  @override
  String get qiblaMapRoute => 'Весь путь';

  @override
  String get qiblaKaabaShort => 'Кааба';

  @override
  String leftHm(int h, int m) {
    return 'осталось $h ч $m мин';
  }

  @override
  String leftM(int m) {
    return 'осталось $m мин';
  }

  @override
  String get weatherClear => 'ясно';

  @override
  String get weatherPartly => 'малооблачно';

  @override
  String get weatherCloudy => 'облачно';

  @override
  String get weatherFog => 'туман';

  @override
  String get weatherRain => 'дождь';

  @override
  String get weatherSnow => 'снег';

  @override
  String get weatherStorm => 'гроза';

  @override
  String get moonNew => 'новолуние';

  @override
  String get moonWaxingCrescent => 'молодой месяц';

  @override
  String get moonFirstQuarter => 'первая четверть';

  @override
  String get moonWaxingGibbous => 'растущая луна';

  @override
  String get moonFull => 'полнолуние';

  @override
  String get moonWaningGibbous => 'убывающая луна';

  @override
  String get moonLastQuarter => 'последняя четверть';

  @override
  String get moonWaningCrescent => 'старый месяц';

  @override
  String moonToday(String name, int percent) {
    return 'Луна сегодня: $name, освещена на $percent%';
  }

  @override
  String get remindersTitle => 'Напоминания';

  @override
  String get presetsLabel => 'Готовые темы';

  @override
  String get presetEmerald => 'Изумруд';

  @override
  String get presetMidnight => 'Полночь';

  @override
  String get presetLagoon => 'Бирюза';

  @override
  String get presetGarnet => 'Гранат';

  @override
  String get presetGraphite => 'Графит';

  @override
  String get presetSand => 'Песок';

  @override
  String get presetDawn => 'Рассвет';

  @override
  String get presetMint => 'Мята';

  @override
  String get homeBgLabel => 'Фон главной';

  @override
  String get bgStyleSky => 'Небо';

  @override
  String get skyHint =>
      'Солнце идёт по небу от восхода до Магриба, ночью звёзды и настоящая фаза луны.';

  @override
  String get liveSkyLabel => 'Солнце, луна и звёзды';

  @override
  String get liveSkyHint =>
      'Поверх вашего фона. Выключите, чтобы остался просто фон.';

  @override
  String get weatherLabel => 'Погода рядом с городом';

  @override
  String get weatherHint =>
      'Источник: Open-Meteo. Отправляются только координаты, округлённые примерно до 10 км.';

  @override
  String get shapeTop => 'Сверху';

  @override
  String get shapeBottom => 'Снизу';

  @override
  String get shapeCorner => 'Угол';

  @override
  String get shapeGlow => 'Сияние';

  @override
  String get shapeSoft => 'Мягкий';

  @override
  String get ownColors => 'Свои цвета';

  @override
  String get themeColors => 'Цвета темы';

  @override
  String get ownPhoto => 'Своё фото';

  @override
  String get accentOfTheme => 'Из темы';

  @override
  String get autoThemeLabel => 'Днём светлая, ночью тёмная';

  @override
  String get autoThemeHint =>
      'Меняется вместе с телефоном: выберите одну светлую и одну тёмную тему';

  @override
  String get appearanceReset => 'Вернуть как было';

  @override
  String get appearanceResetDone => 'Оформление по умолчанию';

  @override
  String get ayahDisplayLabel => 'Как показывать аяты';

  @override
  String get ayahArabic => 'Арабский';

  @override
  String get ayahTranslit => 'Транскрипция';

  @override
  String get ayahTranslation => 'Перевод';

  @override
  String get ayahDisplayHint => 'Включайте любые вместе или по одному';

  @override
  String get translationLangLabel => 'Язык перевода';

  @override
  String get mosqueLabel => 'Мечеть';

  @override
  String get mosqueHint => 'Выключите, чтобы осталось только небо';

  @override
  String get qiblaMapTurn => 'Поворачивайтесь, пока стрелка не станет зелёной';

  @override
  String get photoFrameTitle => 'Подвинуть фото';

  @override
  String get photoFrameHint =>
      'Двигайте фото пальцем, двумя пальцами увеличивайте. Кружок показывает, где луна стоит выше всего: оставьте там небо.';

  @override
  String get photoFrameError => 'Это фото не открывается. Выберите другое.';

  @override
  String get mosquePalm => 'Пальма';

  @override
  String get mosqueLake => 'У воды';

  @override
  String get mosqueCourt => 'Два минарета';

  @override
  String get locRecent => 'Недавние';

  @override
  String get locPopular => 'Крупные города';

  @override
  String get widgetsAddBtn => 'Добавить на экран';

  @override
  String get widgetsPinAsked =>
      'Подтвердите добавление в окне телефона. Если окна нет, разрешите KIRAA «Ярлыки рабочего стола» в настройках телефона или добавьте виджет вручную.';

  @override
  String get widgetsLiveTitle => 'Отсчёт до секунды';

  @override
  String get widgetsClassicTitle => 'Классические';

  @override
  String get widgetGlass => 'Стекло';

  @override
  String get widgetLiveCount => 'Отсчёт · 2×2';

  @override
  String get widgetLiveRing => 'Кольцо · 2×2';

  @override
  String get widgetLiveStrip => 'Строка · 4×1';

  @override
  String get widgetLiveMini => 'Мини · 2×1';

  @override
  String get widgetLiveSky => 'Небо с мечетью · 4×2';

  @override
  String get widgetLiveDay => 'Отсчёт и весь день · 4×2';

  @override
  String get widgetLiveArc => 'Дуга солнца · 4×2';

  @override
  String get widgetLiveFive => 'Пять намазов · 4×2';

  @override
  String get moreTitle => 'Ещё';

  @override
  String get prayerJumua => 'Джума';

  @override
  String get calendarTitle => 'Календарь намазов';

  @override
  String get calendarSubtitle => 'Каждый день на год вперёд';

  @override
  String get calendarTimes => 'Время намазов';

  @override
  String get calendarDates => 'Важные даты';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'через $days дня',
      many: 'через $days дней',
      few: 'через $days дня',
      one: 'через $days день',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'Даты хиджры — по календарю Умм аль-Кура. В вашей мечети они могут отличаться на день: поправка есть на странице «Рамадан».';

  @override
  String get eventNewYear => 'Новый год по хиджре';

  @override
  String get eventAshura => 'День Ашура';

  @override
  String get eventRamadan => 'Начало Рамадана';

  @override
  String get eventEidFitr => 'Ид аль-Фитр (Ураза-байрам)';

  @override
  String get eventArafah => 'День Арафа';

  @override
  String get eventEidAdha => 'Ид аль-Адха (Курбан-байрам)';

  @override
  String get ramadanTitle => 'Рамадан';

  @override
  String get ramadanDays => 'До Рамадана, дней';

  @override
  String ramadanDayN(Object n) {
    return 'День $n';
  }

  @override
  String get ramadanToIftar => 'До ифтара';

  @override
  String get ramadanToSuhoor => 'До конца сухура';

  @override
  String get suhoorLabel => 'Сухур до';

  @override
  String get iftarLabel => 'Ифтар';

  @override
  String get ramadanCalendar => 'Календарь поста';

  @override
  String get hijriShift => 'Поправка по луне';

  @override
  String get hijriShiftDesc =>
      'Если в вашей мечети месяц начался на день раньше или позже';

  @override
  String get iftarDua => 'Дуа при разговении';

  @override
  String get tasbihTitle => 'Тасбих';

  @override
  String get tasbihTap => 'Нажимайте в любом месте круга';

  @override
  String tasbihRound(Object n) {
    return 'Круг $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'Сегодня: $n';
  }

  @override
  String get tasbihReset => 'Сбросить';

  @override
  String get azkarTitle => 'Азкары';

  @override
  String get azkarMorning => 'Утро';

  @override
  String get azkarEvening => 'Вечер';

  @override
  String get azkarPrayer => 'После намаза';

  @override
  String get azkarSleep => 'Перед сном';

  @override
  String get azkarDone => 'Все азкары прочитаны';

  @override
  String get azkarAgain => 'Прочитать снова';

  @override
  String get namesTitle => '99 имён Аллаха';

  @override
  String get nameOfDay => 'Имя дня';

  @override
  String get mosquesTitle => 'Мечети рядом';

  @override
  String get mosqueUnnamed => 'Мечеть';

  @override
  String get mosquesNone => 'Мечетей поблизости не найдено';

  @override
  String get mosquesError => 'Не удалось загрузить список. Проверьте интернет.';

  @override
  String get mosqueRoute => 'Маршрут';

  @override
  String get mosquesPrivacy =>
      'Данные OpenStreetMap. Отправляется только примерное место, около 1 км.';

  @override
  String kmShort(Object n) {
    return '$n км';
  }

  @override
  String mShort(Object n) {
    return '$n м';
  }

  @override
  String get downloadsTitle => 'Коран без интернета';

  @override
  String get downloadAll => 'Скачать весь Коран';

  @override
  String get downloadStop => 'Остановить';

  @override
  String get downloadDelete => 'Удалить скачанное';

  @override
  String downloadsUsed(Object mb, Object n) {
    return 'Скачано $n из 114 · $mb МБ';
  }

  @override
  String get downloadsHint =>
      'Весь Коран занимает 1–2 ГБ, лучше качать по Wi-Fi. Не закрывайте приложение до конца загрузки.';

  @override
  String get downloadFailed =>
      'Загрузка прервалась. Проверьте интернет и место на телефоне.';

  @override
  String get downloadOne => 'Скачать';

  @override
  String get downloaded => 'Скачано';

  @override
  String get sleepTimer => 'Таймер сна';

  @override
  String get sleepOff => 'Выключен';

  @override
  String minutesN(Object n) {
    return '$n мин';
  }

  @override
  String get playStop => 'Одна сура';

  @override
  String get playNext => 'Подряд';

  @override
  String get playRepeat => 'Повтор';

  @override
  String get memorizeTitle => 'Заучивание';

  @override
  String get memorizeFrom => 'С аята';

  @override
  String get memorizeTo => 'По аят';

  @override
  String get memorizeTimes => 'Повторов каждого аята';

  @override
  String get memorizePause => 'Пауза, чтобы повторить вслух';

  @override
  String get memorizeLoop => 'Повторять отрывок по кругу';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'Аят $v · повтор $i из $n';
  }

  @override
  String get adhanTitle => 'Азан';

  @override
  String get adhanChime => 'Короткий сигнал';

  @override
  String get adhanMedina => 'Медина, мечеть Пророка';

  @override
  String get adhanDoha => 'Доха, Катар';

  @override
  String get adhanAzeez => 'Акиб Азиз, короткий азан';

  @override
  String get adhanFor => 'Азан звучит на';

  @override
  String get adhanFajrNote =>
      'На Фаджр звучит отдельный азан со словами «Намаз лучше сна». На остальные намазы будет короткий сигнал, если азан для них выключен.';

  @override
  String get adhanLoud => 'Даже в беззвучном режиме';

  @override
  String get adhanLoudDesc => 'Азан звучит на громкости будильника';

  @override
  String get adhanNeedSound => 'Азан работает, когда выбран стиль «со звуком»';

  @override
  String get extraReminders => 'Другие напоминания';

  @override
  String get kahfLabel => 'Сура «Аль-Кахф» по пятницам';

  @override
  String get kahfBody => 'Сегодня пятница. Время прочитать суру «Аль-Кахф».';

  @override
  String get azkarRemind => 'Утренние и вечерние азкары';

  @override
  String get azkarMorningBody => 'Время утренних азкаров';

  @override
  String get azkarEveningBody => 'Время вечерних азкаров';

  @override
  String get suhoorRemind => 'Сухур в Рамадан';

  @override
  String get suhoorRemindDesc => 'За 45 минут до Фаджра';

  @override
  String suhoorBody(Object time) {
    return 'Сухур заканчивается в $time';
  }

  @override
  String get widgetLiveRamadan => 'Рамадан · 4×2';

  @override
  String get widgetLiveNames => 'Имя дня · 2×2';
}

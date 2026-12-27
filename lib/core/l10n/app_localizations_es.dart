// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SEs extends S {
  SEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'Tus oraciones. Tu camino. Tu paz.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get retry => 'Reintentar';

  @override
  String get back => 'Atrás';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get done => 'Hecho';

  @override
  String get skip => 'Omitir';

  @override
  String get onboardingTitle1 => 'Bienvenido a KIRAA';

  @override
  String get onboardingBody1 =>
      'Horarios de oración precisos para tu ubicación, calculados en tiempo real, estés donde estés.';

  @override
  String get onboardingTitle2 => 'Encuentra tu Qibla';

  @override
  String get onboardingBody2 =>
      'Una brújula precisa y un mapa interactivo te muestran siempre la dirección de la Kaaba.';

  @override
  String get onboardingTitle3 => 'El Corán contigo';

  @override
  String get onboardingBody3 =>
      'Lee el Corán en elegante caligrafía utmánica y escucha bellas recitaciones.';

  @override
  String get onboardingStart => 'Comenzar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get locTitle => 'Elige tu ubicación';

  @override
  String get locSubtitle =>
      'KIRAA usa tu ubicación para calcular horarios de oración precisos.';

  @override
  String get locAutoBtn => 'Usar mi ubicación actual';

  @override
  String get locAutoDesc => 'Detección precisa por GPS';

  @override
  String get locOr => 'o';

  @override
  String get locManualBtn => 'Elegir una ciudad';

  @override
  String get locSearchHint => 'Buscar una ciudad…';

  @override
  String get locUseCityBtn => 'Usar esta ciudad';

  @override
  String get locLocating => 'Localizando…';

  @override
  String get locPermissionDeniedTitle => 'Ubicación no disponible';

  @override
  String get locPermissionDeniedBody =>
      'KIRAA no pudo acceder a tu ubicación. Puedes elegir tu ciudad manualmente: los horarios se calcularán para sus coordenadas.';

  @override
  String get locOpenSettings => 'Abrir ajustes';

  @override
  String get locServiceOffBody =>
      'Los servicios de ubicación están desactivados. Actívalos o elige tu ciudad manualmente.';

  @override
  String get locPickCityTitle => 'Seleccionar una ciudad';

  @override
  String get locDetected => 'Ubicación detectada';

  @override
  String get tabHome => 'Oraciones';

  @override
  String get tabQibla => 'Qibla';

  @override
  String get tabQuran => 'Corán';

  @override
  String get nextPrayerLabel => 'Próxima oración';

  @override
  String countdownHM(int h, int m) {
    return '${h}h ${m}min';
  }

  @override
  String get todayPrayers => 'Oraciones de hoy';

  @override
  String get viewSchedule => 'Ver horarios';

  @override
  String get verseOfDay => 'Versículo del día';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Amanecer';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerPassed => 'Pasada';

  @override
  String get prayerCurrent => 'En curso';

  @override
  String get scheduleTitle => 'Horario de oración';

  @override
  String get scheduleLocation => 'Ubicación';

  @override
  String get scheduleMethod => 'Método de cálculo';

  @override
  String get scheduleAsr => 'Cálculo del Asr';

  @override
  String get madhabStandard => 'Estándar (Shafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafí';

  @override
  String get scheduleTimezone => 'Zona horaria';

  @override
  String get sunriseNote =>
      'El amanecer no es una oración: marca el fin del tiempo del Fajr.';

  @override
  String get methodMWL => 'Liga Islámica Mundial';

  @override
  String get methodISNA => 'Sociedad Islámica de Norteamérica (ISNA)';

  @override
  String get methodEgypt => 'Autoridad General Egipcia de Topografía';

  @override
  String get methodMakkah => 'Umm al-Qura, La Meca';

  @override
  String get methodKarachi => 'Universidad de Ciencias Islámicas, Karachi';

  @override
  String get methodTehran => 'Instituto de Geofísica, Teherán';

  @override
  String get methodJafari => 'Chií duodecimano, Ya\'farí';

  @override
  String get methodDubai => 'Dubái (EAU)';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Catar';

  @override
  String get methodSingapore => 'Singapur';

  @override
  String get methodTurkey => 'Diyanet, Turquía';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String get qiblaInstructions =>
      'Sostenga el teléfono en horizontal y gire hasta situar la Kaaba bajo la marca superior';

  @override
  String get qiblaAlignedMsg => 'Alineado con la Qibla';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° desde el Norte';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km km de la Kaaba';
  }

  @override
  String get qiblaOpenMap => 'Ver en el mapa';

  @override
  String get qiblaMapTitle => 'Dirección de la Qibla';

  @override
  String get qiblaYourLocation => 'Tu ubicación';

  @override
  String get qiblaKaabaLoc => 'Kaaba, La Meca';

  @override
  String get qiblaCompassUnavailable => 'Brújula no disponible';

  @override
  String get qiblaCompassUnavailableBody =>
      'Tu dispositivo no proporciona sensor de brújula. Usa el mapa para encontrar la dirección de la Qibla.';

  @override
  String qiblaAccuracy(String acc) {
    return 'Precisión: $acc°';
  }

  @override
  String get quranTitle => 'Corán';

  @override
  String get quranSearchHint => 'Buscar una sura…';

  @override
  String surahVerses(int n) {
    return '$n versículos';
  }

  @override
  String get surahMeccan => 'Mecana';

  @override
  String get surahMedinan => 'Medinense';

  @override
  String get openReader => 'Leer';

  @override
  String get openPlayer => 'Escuchar';

  @override
  String get basmalah =>
      'En el nombre de Alá, el Más Compasivo, el Más Misericordioso';

  @override
  String verseLabel(int n) {
    return 'Versículo $n';
  }

  @override
  String get fontSizeLabel => 'Tamaño del texto';

  @override
  String get readerHint => 'Toca un versículo para marcar tu lectura';

  @override
  String get playerTitle => 'Recitación del Corán';

  @override
  String get reciterLabel => 'Recitador';

  @override
  String get playingLabel => 'Reproduciendo';

  @override
  String get pausedLabel => 'En pausa';

  @override
  String get bufferingLabel => 'Almacenando en búfer…';

  @override
  String get loadingLabel => 'Cargando…';

  @override
  String get completedLabel => 'Completado';

  @override
  String get errorLabel => 'Error de reproducción';

  @override
  String get errorNetwork =>
      'Sin conexión a internet. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errorServer =>
      'Servidor de audio inaccesible. Inténtalo de nuevo en un momento.';

  @override
  String get errorFormat =>
      'Formato de audio no compatible con este dispositivo.';

  @override
  String get errorNotFound =>
      'Este archivo de recitación no está disponible. Prueba otra sura.';

  @override
  String get playerNote =>
      'El audio se transmite en línea: la calidad se adapta a tu conexión.';

  @override
  String get prevSurah => 'Sura anterior';

  @override
  String get nextSurah => 'Sura siguiente';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get notificationsLabel => 'Notificaciones';

  @override
  String get appearanceLabel => 'Apariencia';

  @override
  String get aboutLabel => 'Acerca de';

  @override
  String get calcMethodLabel => 'Método de cálculo';

  @override
  String get asrMadhabLabel => 'Cálculo del Asr';

  @override
  String get locationLabel => 'Ubicación';

  @override
  String get changeLocationBtn => 'Cambiar ubicación';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get themeModeLabel => 'Tema';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get customBgTitle => 'Fondo personalizado';

  @override
  String get customBgSubtitle =>
      'Usa tu propia foto como fondo de la aplicación';

  @override
  String get customBgChooseBtn => 'Elegir una foto';

  @override
  String get customBgReplaceBtn => 'Reemplazar foto';

  @override
  String get customBgActiveBadge => 'Activo';

  @override
  String get standardBgTitle => 'Fondos estándar';

  @override
  String get bgNone => 'Color liso';

  @override
  String get bgDefault => 'Noche esmeralda';

  @override
  String get bgKaaba => 'La Kaaba';

  @override
  String get bgNight => 'Mezquita iluminada';

  @override
  String get bgDesert => 'Dunas del desierto';

  @override
  String get bgArch => 'Arcos moriscos';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notifMasterLabel => 'Recordatorios de oración';

  @override
  String get notifMasterDesc =>
      'Mostrar una notificación y vibrar a la hora de cada oración';

  @override
  String get preRemindersLabel => 'Recordatorios anticipados';

  @override
  String get pre15Label => '15 minutos antes';

  @override
  String get pre15Desc => 'Prepararse para la oración próxima';

  @override
  String get pre30Label => '30 minutos antes';

  @override
  String get pre30Desc => 'Aviso anticipado';

  @override
  String get soundTestLabel => 'Probar el sonido de las notificaciones';

  @override
  String get vibrationTestLabel => 'Probar la vibración';

  @override
  String get testNotifTitle => 'Recordatorio de oración';

  @override
  String get testNotifBody =>
      'Así te notificará KIRAA a la hora de la oración.';

  @override
  String get testVibrationBody =>
      'Esta notificación incluye el patrón de vibración usado a la hora de la oración.';

  @override
  String get exactAlarmHint =>
      'Para que los recordatorios suenen en el minuto exacto, permite que KIRAA configure alarmas y recordatorios en los ajustes del sistema.';

  @override
  String get exactAlarmOpen => 'Abrir ajustes de alarmas';

  @override
  String get notifPermissionTitle => 'Notificaciones bloqueadas';

  @override
  String get notifPermissionBody =>
      'KIRAA necesita tu permiso para mostrar recordatorios de oración.';

  @override
  String get grantBtn => 'Permitir';

  @override
  String get notifScheduledOk => 'Recordatorios programados';

  @override
  String get aboutTitle => 'Acerca de KIRAA';

  @override
  String get aboutBody =>
      'KIRAA es una aplicación premium para la oración musulmana: horarios precisos, una brújula Qibla fiable y el Corán completo con recitaciones, respetando tu privacidad. Sin cuenta, sin rastreo, sin anuncios. El tiempo solo envía las coordenadas aproximadas de tu ciudad y se puede desactivar en Apariencia.';

  @override
  String get versionLabel => 'Versión';

  @override
  String get supportTitle => 'Apoyar el proyecto';

  @override
  String get supportBody =>
      'KIRAA es gratuita y sin anuncios. Si te gusta, puedes invitar al autor a un café en Ko-fi.';

  @override
  String get cryptoTitle => 'Criptomonedas';

  @override
  String get cryptoHint => 'Toca una dirección para copiarla.';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get gramComment => 'Comentario para Gram';

  @override
  String get gramCommentHint =>
      'Añade este comentario a la transferencia de Gram; si no, podría no llegar.';

  @override
  String get licensesLabel => 'Licencias de código abierto';

  @override
  String get sourcesLabel => 'Fuentes';

  @override
  String get sourcesBody =>
      'Horarios: algoritmo adhan · Texto del Corán: riwaya utmánica · Recitaciones: quranicaudio.com';

  @override
  String get quoteTitle => 'Versículo';

  @override
  String get quoteRefresh => 'Otro versículo';

  @override
  String get exitConfirm => 'Pulsa atrás otra vez para salir';

  @override
  String get errorGenericTitle => 'Algo salió mal';

  @override
  String get errorCalcBody =>
      'No se pudieron calcular los horarios de oración para esta ubicación. Prueba otra ubicación u otro método.';

  @override
  String get permissionsJustification =>
      'KIRAA usa tu ubicación solo para calcular los horarios de oración y la dirección de la Qibla, nunca para rastrearte.';

  @override
  String notifTimeFor(String prayer) {
    return 'Es hora de la oración del $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer en $minutes minutos.';
  }

  @override
  String get accentColorLabel => 'Color de acento';

  @override
  String get accentDefault => 'Oro';

  @override
  String get accentCustom => 'Otro';

  @override
  String get themeColorLabel => 'Color del tema';

  @override
  String get themeColorDefault => 'Predeterminado';

  @override
  String get themeColorHint =>
      'Recolorea toda la aplicación — superficies, tarjetas y acentos — en el color elegido, para los temas oscuro y claro.';

  @override
  String get bgStyleLabel => 'Fondo de la aplicación';

  @override
  String get bgStylePhotos => 'Fotos';

  @override
  String get bgStyleSolid => 'Color';

  @override
  String get bgStyleGradient => 'Degradado';

  @override
  String get gradTopLabel => 'Arriba';

  @override
  String get gradBottomLabel => 'Abajo';

  @override
  String get pickColorTitle => 'Elegir un color';

  @override
  String get notifStyleLabel => 'Estilo de notificación';

  @override
  String get notifStyleSound => 'Push con sonido';

  @override
  String get notifStyleSoundDesc =>
      'Melodía y vibración en la hora de la oración';

  @override
  String get notifStyleVibrate => 'Push + vibración';

  @override
  String get notifStyleVibrateDesc => 'Push silencioso, solo vibración';

  @override
  String get notifStyleSilent => 'Solo push';

  @override
  String get notifStyleSilentDesc =>
      'Notificación discreta, sin sonido ni vibración';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionPrayer => 'Oración y cálculo';

  @override
  String get settingsWidgetsLabel => 'Widgets de pantalla';

  @override
  String get settingsWidgetsDesc => '25 widgets · transparencia a elegir';

  @override
  String get widgetsScreenTitle => 'Widgets';

  @override
  String get widgetsIntro =>
      'Elige un color y añade un widget a la pantalla de inicio. Colores y transparencia después: mantén pulsado el widget → «Ajustes».';

  @override
  String get widgetFamilyNext => 'Próxima oración — cuenta atrás en vivo';

  @override
  String get widgetFamilyTimes => 'Horarios del día — las 6 oraciones';

  @override
  String get widgetFamilyDate => 'Fecha — gregoriana e hégira';

  @override
  String get widgetFamilyQibla => 'Qibla — dirección a La Meca';

  @override
  String get widgetFamilyQuote => 'Versículo del día';

  @override
  String get widgetsHowTo =>
      'A mano: mantén pulsado un hueco de la pantalla de inicio → Widgets → KIRAA.';

  @override
  String get widgetsRefreshBtn => 'Actualizar widgets';

  @override
  String get widgetsRefreshDone => 'Widgets actualizados';

  @override
  String get notifSectionPermissions => 'Permisos del sistema';

  @override
  String get notifPermGranted => 'Concedido';

  @override
  String get notifPermDenied => 'Denegado';

  @override
  String get notifPermNotifications => 'Notificaciones';

  @override
  String get notifPermExact => 'Alarmas exactas';

  @override
  String get notifPermBattery => 'Batería';

  @override
  String get notifBatteryOk => 'Optimización ignorada ✓';

  @override
  String get notifBatteryRestricted => 'Optimizada por el sistema';

  @override
  String get notifBatteryHint =>
      'Algunos teléfonos (Xiaomi, Huawei, Samsung…) retrasan o eliminan los avisos. Toca «Batería» y permite que KIRAA ignore la optimización: tus avisos llegarán al minuto exacto.';

  @override
  String get notifSectionPrayers => 'Avisos por cada oración';

  @override
  String get notifSectionTests => 'Pruebas';

  @override
  String get locNoCities =>
      'Ninguna ciudad encontrada. Prueba con otro nombre (fr, en, ru o es).';

  @override
  String locCitiesCount(int n) {
    return '$n localidades, búsqueda sin conexión';
  }

  @override
  String get notifStateOff => 'Desactivados';

  @override
  String get methodAuto => 'Automático (según la región)';

  @override
  String get methodFrance => 'Musulmanes de Francia (12°)';

  @override
  String get methodRussia =>
      'Administración Espiritual de los Musulmanes de Rusia';

  @override
  String get methodMorocco => 'Ministerio de Habús, Marruecos';

  @override
  String get adjustLabel => 'Ajuste de horarios';

  @override
  String get adjustDesc =>
      'Ajuste cada horario a su mezquita, minuto a minuto.';

  @override
  String get adjustNone => 'Sin ajuste';

  @override
  String get adjustActive => 'Horarios ajustados';

  @override
  String get scheduledTestLabel => 'Probar un recordatorio en 10 segundos';

  @override
  String get scheduledTestDesc =>
      'Bloquee el teléfono: el recordatorio debe llegar solo';

  @override
  String get scheduledTestDone =>
      'Recordatorio programado. Llega en 10 segundos.';

  @override
  String get creditsLabel => 'Créditos gráficos';

  @override
  String get timeLeft => 'Tiempo restante';

  @override
  String notifPlannedCount(int n) {
    return '$n recordatorios programados';
  }

  @override
  String get qiblaMapMe => 'Yo';

  @override
  String get qiblaMapRoute => 'Ruta completa';

  @override
  String get qiblaKaabaShort => 'Kaaba';

  @override
  String leftHm(int h, int m) {
    return 'faltan $h h $m min';
  }

  @override
  String leftM(int m) {
    return 'faltan $m min';
  }

  @override
  String get weatherClear => 'despejado';

  @override
  String get weatherPartly => 'poco nuboso';

  @override
  String get weatherCloudy => 'nublado';

  @override
  String get weatherFog => 'niebla';

  @override
  String get weatherRain => 'lluvia';

  @override
  String get weatherSnow => 'nieve';

  @override
  String get weatherStorm => 'tormenta';

  @override
  String get moonNew => 'luna nueva';

  @override
  String get moonWaxingCrescent => 'creciente';

  @override
  String get moonFirstQuarter => 'cuarto creciente';

  @override
  String get moonWaxingGibbous => 'gibosa creciente';

  @override
  String get moonFull => 'luna llena';

  @override
  String get moonWaningGibbous => 'gibosa menguante';

  @override
  String get moonLastQuarter => 'cuarto menguante';

  @override
  String get moonWaningCrescent => 'menguante';

  @override
  String moonToday(String name, int percent) {
    return 'Luna de hoy: $name, iluminada al $percent %';
  }

  @override
  String get remindersTitle => 'Recordatorios';

  @override
  String get presetsLabel => 'Temas';

  @override
  String get presetEmerald => 'Esmeralda';

  @override
  String get presetMidnight => 'Medianoche';

  @override
  String get presetLagoon => 'Laguna';

  @override
  String get presetGarnet => 'Granate';

  @override
  String get presetGraphite => 'Grafito';

  @override
  String get presetSand => 'Arena';

  @override
  String get presetDawn => 'Alba';

  @override
  String get presetMint => 'Menta';

  @override
  String get homeBgLabel => 'Fondo de inicio';

  @override
  String get bgStyleSky => 'Cielo';

  @override
  String get skyHint =>
      'El sol cruza el cielo del amanecer al Magrib; de noche, estrellas y la fase real de la luna.';

  @override
  String get liveSkyLabel => 'Sol, luna y estrellas';

  @override
  String get liveSkyHint => 'Sobre tu fondo. Desactívalo para dejarlo simple.';

  @override
  String get weatherLabel => 'Tiempo junto a la ciudad';

  @override
  String get weatherHint =>
      'Fuente: Open-Meteo. Solo se envían coordenadas redondeadas a unos 10 km.';

  @override
  String get shapeTop => 'Arriba';

  @override
  String get shapeBottom => 'Abajo';

  @override
  String get shapeCorner => 'Esquina';

  @override
  String get shapeGlow => 'Brillo';

  @override
  String get shapeSoft => 'Suave';

  @override
  String get ownColors => 'Tus colores';

  @override
  String get themeColors => 'Colores del tema';

  @override
  String get ownPhoto => 'Tu foto';

  @override
  String get accentOfTheme => 'Del tema';

  @override
  String get autoThemeLabel => 'Clara de día, oscura de noche';

  @override
  String get autoThemeHint =>
      'Sigue al teléfono: elige un tema claro y uno oscuro';

  @override
  String get appearanceReset => 'Restablecer';

  @override
  String get appearanceResetDone => 'Aspecto predeterminado';

  @override
  String get ayahDisplayLabel => 'Cómo mostrar las aleyas';

  @override
  String get ayahArabic => 'Árabe';

  @override
  String get ayahTranslit => 'Transcripción';

  @override
  String get ayahTranslation => 'Traducción';

  @override
  String get ayahDisplayHint => 'Activa los que quieras, juntos o por separado';

  @override
  String get translationLangLabel => 'Idioma de la traducción';

  @override
  String get mosqueLabel => 'Mezquita';

  @override
  String get mosqueHint => 'Desactívala para dejar solo el cielo';

  @override
  String get qiblaMapTurn => 'Gira hasta que la flecha se ponga verde';

  @override
  String get photoFrameTitle => 'Ajustar foto';

  @override
  String get photoFrameHint =>
      'Arrastra la foto y pellizca para ampliar. El círculo marca el punto más alto de la luna: deja cielo ahí.';

  @override
  String get photoFrameError => 'No se puede abrir esta foto. Elige otra.';

  @override
  String get mosquePalm => 'Palmera';

  @override
  String get mosqueLake => 'Junto al agua';

  @override
  String get mosqueCourt => 'Dos minaretes';

  @override
  String get locRecent => 'Recientes';

  @override
  String get locPopular => 'Grandes ciudades';

  @override
  String get widgetsAddBtn => 'Añadir a la pantalla';

  @override
  String get widgetsPinAsked =>
      'Confirma en la ventana del teléfono. Si no aparece, permite los «accesos directos en la pantalla de inicio» para KIRAA o añade el widget a mano.';

  @override
  String get widgetsLiveTitle => 'Cuenta atrás al segundo';

  @override
  String get widgetsClassicTitle => 'Clásicos';

  @override
  String get widgetGlass => 'Cristal';

  @override
  String get widgetLiveCount => 'Cuenta atrás · 2×2';

  @override
  String get widgetLiveRing => 'Anillo · 2×2';

  @override
  String get widgetLiveStrip => 'Línea · 4×1';

  @override
  String get widgetLiveMini => 'Mini · 2×1';

  @override
  String get widgetLiveSky => 'Cielo y mezquita · 4×2';

  @override
  String get widgetLiveDay => 'Cuenta atrás y día · 4×2';

  @override
  String get widgetLiveArc => 'Camino del sol · 4×2';

  @override
  String get widgetLiveFive => 'Cinco oraciones · 4×2';

  @override
  String get moreTitle => 'Más';

  @override
  String get prayerJumua => 'Yumu\'ah';

  @override
  String get calendarTitle => 'Calendario de oraciones';

  @override
  String get calendarSubtitle => 'Cada día, con un año de antelación';

  @override
  String get calendarTimes => 'Horarios';

  @override
  String get calendarDates => 'Fechas importantes';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'Las fechas de la hégira siguen el calendario Umm al-Qura y pueden variar un día respecto al anuncio de tu mezquita. Puedes corregirlo en la página de Ramadán.';

  @override
  String get eventNewYear => 'Año nuevo islámico';

  @override
  String get eventAshura => 'Día de Ashura';

  @override
  String get eventRamadan => 'Comienzo de Ramadán';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventArafah => 'Día de Arafah';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get ramadanTitle => 'Ramadán';

  @override
  String get ramadanDays => 'Días hasta el Ramadán';

  @override
  String ramadanDayN(Object n) {
    return 'Día $n';
  }

  @override
  String get ramadanToIftar => 'Hasta el iftar';

  @override
  String get ramadanToSuhoor => 'Hasta el fin del suhur';

  @override
  String get suhoorLabel => 'Suhur hasta';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get ramadanCalendar => 'Calendario del ayuno';

  @override
  String get hijriShift => 'Corrección lunar';

  @override
  String get hijriShiftDesc =>
      'Si el mes empezó un día antes o después en tu mezquita';

  @override
  String get iftarDua => 'Súplica al romper el ayuno';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get tasbihTap => 'Toca el círculo';

  @override
  String tasbihRound(Object n) {
    return 'Vuelta $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'Hoy: $n';
  }

  @override
  String get tasbihReset => 'Reiniciar';

  @override
  String get azkarTitle => 'Azkar';

  @override
  String get azkarMorning => 'Mañana';

  @override
  String get azkarEvening => 'Tarde';

  @override
  String get azkarPrayer => 'Tras la oración';

  @override
  String get azkarSleep => 'Antes de dormir';

  @override
  String get azkarDone => 'Todos los azkar completados';

  @override
  String get azkarAgain => 'Empezar de nuevo';

  @override
  String get namesTitle => '99 nombres de Allah';

  @override
  String get nameOfDay => 'Nombre del día';

  @override
  String get mosquesTitle => 'Mezquitas cercanas';

  @override
  String get mosqueUnnamed => 'Mezquita';

  @override
  String get mosquesNone => 'No se encontraron mezquitas cercanas';

  @override
  String get mosquesError =>
      'No se pudo cargar la lista. Comprueba la conexión.';

  @override
  String get mosqueRoute => 'Cómo llegar';

  @override
  String get mosquesPrivacy =>
      'Datos de OpenStreetMap. Solo se envía un lugar aproximado, de 1 km.';

  @override
  String kmShort(Object n) {
    return '$n km';
  }

  @override
  String mShort(Object n) {
    return '$n m';
  }

  @override
  String get downloadsTitle => 'Corán sin conexión';

  @override
  String get downloadAll => 'Descargar todo el Corán';

  @override
  String get downloadStop => 'Detener';

  @override
  String get downloadDelete => 'Eliminar descargas';

  @override
  String downloadsUsed(Object mb, Object n) {
    return '$n de 114 descargadas · $mb MB';
  }

  @override
  String get downloadsHint =>
      'El Corán entero ocupa 1–2 GB, mejor con Wi-Fi. Mantén la app abierta hasta terminar.';

  @override
  String get downloadFailed =>
      'Descarga interrumpida. Comprueba la conexión y el espacio libre.';

  @override
  String get downloadOne => 'Descargar';

  @override
  String get downloaded => 'Descargado';

  @override
  String get sleepTimer => 'Temporizador';

  @override
  String get sleepOff => 'Apagado';

  @override
  String minutesN(Object n) {
    return '$n min';
  }

  @override
  String get playStop => 'Una sura';

  @override
  String get playNext => 'Continuo';

  @override
  String get playRepeat => 'Repetir';

  @override
  String get memorizeTitle => 'Memorizar';

  @override
  String get memorizeFrom => 'Desde';

  @override
  String get memorizeTo => 'Hasta';

  @override
  String get memorizeTimes => 'Repeticiones por versículo';

  @override
  String get memorizePause => 'Pausa para repetir';

  @override
  String get memorizeLoop => 'Repetir el pasaje en bucle';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'Versículo $v · repetición $i de $n';
  }

  @override
  String get adhanTitle => 'Adhan';

  @override
  String get adhanChime => 'Señal corta';

  @override
  String get adhanMedina => 'Medina, Mezquita del Profeta';

  @override
  String get adhanDoha => 'Doha, Catar';

  @override
  String get adhanAzeez => 'Aaqib Azeez, adhan corto';

  @override
  String get adhanFor => 'El adhan suena en';

  @override
  String get adhanFajrNote =>
      'El Fajr tiene su propio adhan con «La oración es mejor que el sueño». Sin adhan suena la señal corta.';

  @override
  String get adhanLoud => 'Incluso en silencio';

  @override
  String get adhanLoudDesc => 'El adhan usa el volumen de la alarma';

  @override
  String get adhanNeedSound => 'El adhan necesita el estilo con sonido';

  @override
  String get extraReminders => 'Otros recordatorios';

  @override
  String get kahfLabel => 'Sura Al-Kahf los viernes';

  @override
  String get kahfBody => 'Es viernes. Hora de leer la sura Al-Kahf.';

  @override
  String get azkarRemind => 'Azkar de mañana y tarde';

  @override
  String get azkarMorningBody => 'Hora de los azkar de la mañana';

  @override
  String get azkarEveningBody => 'Hora de los azkar de la tarde';

  @override
  String get suhoorRemind => 'Suhur en Ramadán';

  @override
  String get suhoorRemindDesc => '45 minutos antes del Fajr';

  @override
  String suhoorBody(Object time) {
    return 'El suhur termina a las $time';
  }

  @override
  String get widgetLiveRamadan => 'Ramadán · 4×2';

  @override
  String get widgetLiveNames => 'Nombre del día · 2×2';
}

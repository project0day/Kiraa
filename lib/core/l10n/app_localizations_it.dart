// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class SIt extends S {
  SIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'Le tue preghiere. La tua via. La tua pace.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get confirm => 'Conferma';

  @override
  String get retry => 'Riprova';

  @override
  String get back => 'Indietro';

  @override
  String get today => 'Oggi';

  @override
  String get tomorrow => 'Domani';

  @override
  String get done => 'Fatto';

  @override
  String get skip => 'Salta';

  @override
  String get onboardingTitle1 => 'Benvenuto in KIRAA';

  @override
  String get onboardingBody1 =>
      'Orari di preghiera precisi per la tua posizione, calcolati in tempo reale, ovunque tu sia nel mondo.';

  @override
  String get onboardingTitle2 => 'Trova la Qibla';

  @override
  String get onboardingBody2 =>
      'Una bussola precisa e una mappa interattiva ti mostrano sempre la direzione della Kaaba.';

  @override
  String get onboardingTitle3 => 'Il Corano, con te';

  @override
  String get onboardingBody3 =>
      'Leggi il Corano nell\'elegante scrittura uthmani e ascolta splendide recitazioni.';

  @override
  String get onboardingStart => 'Inizia';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get locTitle => 'Scegli la tua posizione';

  @override
  String get locSubtitle =>
      'KIRAA usa la tua posizione per calcolare orari di preghiera precisi.';

  @override
  String get locAutoBtn => 'Usa la mia posizione attuale';

  @override
  String get locAutoDesc => 'Rilevamento preciso tramite GPS';

  @override
  String get locOr => 'oppure';

  @override
  String get locManualBtn => 'Scegli una città';

  @override
  String get locSearchHint => 'Cerca una città…';

  @override
  String get locUseCityBtn => 'Usa questa città';

  @override
  String get locLocating => 'Localizzazione…';

  @override
  String get locPermissionDeniedTitle => 'Posizione non disponibile';

  @override
  String get locPermissionDeniedBody =>
      'KIRAA non può accedere alla tua posizione. Puoi scegliere la città manualmente: gli orari saranno calcolati per le sue coordinate.';

  @override
  String get locOpenSettings => 'Apri impostazioni';

  @override
  String get locServiceOffBody =>
      'I servizi di localizzazione sono disattivati. Attivali o scegli la città manualmente.';

  @override
  String get locPickCityTitle => 'Seleziona una città';

  @override
  String get locDetected => 'Posizione rilevata';

  @override
  String get tabHome => 'Preghiere';

  @override
  String get tabQibla => 'Qibla';

  @override
  String get tabQuran => 'Corano';

  @override
  String get nextPrayerLabel => 'Prossima preghiera';

  @override
  String countdownHM(int h, int m) {
    return '${h}h ${m}min';
  }

  @override
  String get todayPrayers => 'Preghiere di oggi';

  @override
  String get viewSchedule => 'Vedi gli orari';

  @override
  String get verseOfDay => 'Versetto del giorno';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Alba';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerPassed => 'Passata';

  @override
  String get prayerCurrent => 'Ora';

  @override
  String get scheduleTitle => 'Orari di preghiera';

  @override
  String get scheduleLocation => 'Posizione';

  @override
  String get scheduleMethod => 'Metodo di calcolo';

  @override
  String get scheduleAsr => 'Calcolo dell\'Asr';

  @override
  String get madhabStandard => 'Standard (sciafeita, malikita, hanbalita)';

  @override
  String get madhabHanafi => 'Hanafita';

  @override
  String get scheduleTimezone => 'Fuso orario';

  @override
  String get sunriseNote =>
      'L\'alba non è una preghiera: segna la fine del tempo del Fajr.';

  @override
  String get methodMWL => 'Lega Musulmana Mondiale';

  @override
  String get methodISNA => 'Società Islamica del Nord America (ISNA)';

  @override
  String get methodEgypt => 'Autorità Generale Egiziana di Topografia';

  @override
  String get methodMakkah => 'Umm al-Qura, La Mecca';

  @override
  String get methodKarachi => 'Università di Scienze Islamiche, Karachi';

  @override
  String get methodTehran => 'Istituto di Geofisica, Teheran';

  @override
  String get methodJafari => 'Sciita duodecimano, Jafari';

  @override
  String get methodDubai => 'Dubai (EAU)';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Diyanet, Turchia';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String get qiblaInstructions =>
      'Tieni il telefono in piano e gira finché la Kaaba non è sotto il segno in alto';

  @override
  String get qiblaAlignedMsg => 'Allineato con la Qibla';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° dal Nord';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km km dalla Kaaba';
  }

  @override
  String get qiblaOpenMap => 'Mostra sulla mappa';

  @override
  String get qiblaMapTitle => 'Direzione della Qibla';

  @override
  String get qiblaYourLocation => 'La tua posizione';

  @override
  String get qiblaKaabaLoc => 'Kaaba, La Mecca';

  @override
  String get qiblaCompassUnavailable => 'Bussola non disponibile';

  @override
  String get qiblaCompassUnavailableBody =>
      'Il tuo dispositivo non ha una bussola. Usa la mappa per trovare la direzione della Qibla.';

  @override
  String qiblaAccuracy(String acc) {
    return 'Precisione: $acc°';
  }

  @override
  String get quranTitle => 'Corano';

  @override
  String get quranSearchHint => 'Cerca una sura…';

  @override
  String surahVerses(int n) {
    return '$n versetti';
  }

  @override
  String get surahMeccan => 'Meccana';

  @override
  String get surahMedinan => 'Medinese';

  @override
  String get openReader => 'Leggi';

  @override
  String get openPlayer => 'Ascolta';

  @override
  String get basmalah =>
      'In nome di Allah, il Compassionevole, il Misericordioso';

  @override
  String verseLabel(int n) {
    return 'Versetto $n';
  }

  @override
  String get fontSizeLabel => 'Dimensione del testo';

  @override
  String get readerHint => 'Tocca un versetto per salvare il segnalibro';

  @override
  String get playerTitle => 'Recitazione del Corano';

  @override
  String get reciterLabel => 'Recitatore';

  @override
  String get playingLabel => 'In riproduzione';

  @override
  String get pausedLabel => 'In pausa';

  @override
  String get bufferingLabel => 'Buffering…';

  @override
  String get loadingLabel => 'Caricamento…';

  @override
  String get completedLabel => 'Terminata';

  @override
  String get errorLabel => 'Errore di riproduzione';

  @override
  String get errorNetwork =>
      'Nessuna connessione a Internet. Controlla la rete e riprova.';

  @override
  String get errorServer => 'Server audio non raggiungibile. Riprova tra poco.';

  @override
  String get errorFormat =>
      'Formato audio non supportato da questo dispositivo.';

  @override
  String get errorNotFound =>
      'Questa recitazione non è disponibile. Prova un\'altra sura.';

  @override
  String get playerNote =>
      'L\'audio è in streaming: la qualità si adatta alla connessione.';

  @override
  String get prevSurah => 'Sura precedente';

  @override
  String get nextSurah => 'Sura successiva';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get notificationsLabel => 'Notifiche';

  @override
  String get appearanceLabel => 'Aspetto';

  @override
  String get aboutLabel => 'Informazioni';

  @override
  String get calcMethodLabel => 'Metodo di calcolo';

  @override
  String get asrMadhabLabel => 'Calcolo dell\'Asr';

  @override
  String get locationLabel => 'Posizione';

  @override
  String get changeLocationBtn => 'Cambia posizione';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get themeModeLabel => 'Tema';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get customBgTitle => 'Sfondo personale';

  @override
  String get customBgSubtitle => 'Usa una tua foto come sfondo dell\'app';

  @override
  String get customBgChooseBtn => 'Scegli una foto';

  @override
  String get customBgReplaceBtn => 'Sostituisci foto';

  @override
  String get customBgActiveBadge => 'Attivo';

  @override
  String get standardBgTitle => 'Sfondi standard';

  @override
  String get bgNone => 'Tinta unita';

  @override
  String get bgDefault => 'Notte smeraldo';

  @override
  String get bgKaaba => 'La Kaaba';

  @override
  String get bgNight => 'Moschea illuminata';

  @override
  String get bgDesert => 'Dune del deserto';

  @override
  String get bgArch => 'Archi moreschi';

  @override
  String get notificationsTitle => 'Notifiche';

  @override
  String get notifMasterLabel => 'Promemoria di preghiera';

  @override
  String get notifMasterDesc =>
      'Mostra una notifica e vibra a ogni ora di preghiera';

  @override
  String get preRemindersLabel => 'Promemoria anticipati';

  @override
  String get pre15Label => '15 minuti prima';

  @override
  String get pre15Desc => 'Preparati alla prossima preghiera';

  @override
  String get pre30Label => '30 minuti prima';

  @override
  String get pre30Desc => 'Avviso anticipato';

  @override
  String get soundTestLabel => 'Prova il suono di notifica';

  @override
  String get vibrationTestLabel => 'Prova la vibrazione';

  @override
  String get testNotifTitle => 'Promemoria di preghiera';

  @override
  String get testNotifBody =>
      'Così KIRAA ti avviserà all\'ora della preghiera.';

  @override
  String get testVibrationBody =>
      'Questa notifica usa la vibrazione dell\'ora di preghiera.';

  @override
  String get exactAlarmHint =>
      'Perché i promemoria arrivino al minuto esatto, consenti a KIRAA di impostare sveglie e promemoria nelle impostazioni di sistema.';

  @override
  String get exactAlarmOpen => 'Apri impostazioni sveglie';

  @override
  String get notifPermissionTitle => 'Notifiche bloccate';

  @override
  String get notifPermissionBody =>
      'KIRAA ha bisogno del tuo permesso per mostrare i promemoria.';

  @override
  String get grantBtn => 'Consenti';

  @override
  String get notifScheduledOk => 'Promemoria programmati';

  @override
  String get aboutTitle => 'Informazioni su KIRAA';

  @override
  String get aboutBody =>
      'KIRAA è un\'app per la preghiera musulmana: orari precisi, una bussola per la Qibla e il Corano completo con recitazioni, nel rispetto della tua privacy. Nessun account, nessun tracciamento, nessuna pubblicità. Il meteo invia solo le coordinate approssimative della tua città e si può disattivare in Aspetto.';

  @override
  String get versionLabel => 'Versione';

  @override
  String get supportTitle => 'Sostieni il progetto';

  @override
  String get supportBody =>
      'KIRAA è gratuita e senza pubblicità. Se ti piace, puoi offrire un caffè all’autore su Ko-fi.';

  @override
  String get cryptoTitle => 'Criptovalute';

  @override
  String get cryptoHint => 'Tocca un indirizzo per copiarlo.';

  @override
  String get copy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get gramComment => 'Commento per Gram';

  @override
  String get gramCommentHint =>
      'Aggiungi questo commento al trasferimento Gram, altrimenti potrebbe non arrivare.';

  @override
  String get licensesLabel => 'Licenze open source';

  @override
  String get sourcesLabel => 'Fonti';

  @override
  String get sourcesBody =>
      'Orari di preghiera: algoritmo adhan · Testo del Corano: scrittura uthmani · Recitazioni: quranicaudio.com';

  @override
  String get quoteTitle => 'Versetto';

  @override
  String get quoteRefresh => 'Un altro versetto';

  @override
  String get exitConfirm => 'Premi di nuovo indietro per uscire';

  @override
  String get errorGenericTitle => 'Qualcosa è andato storto';

  @override
  String get errorCalcBody =>
      'Impossibile calcolare gli orari per questa posizione. Prova un altro luogo o metodo.';

  @override
  String get permissionsJustification =>
      'KIRAA usa la tua posizione solo per calcolare gli orari di preghiera e la direzione della Qibla, mai per tracciarti.';

  @override
  String notifTimeFor(String prayer) {
    return 'È l\'ora di $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer tra $minutes minuti.';
  }

  @override
  String get accentColorLabel => 'Colore d\'accento';

  @override
  String get accentDefault => 'Oro';

  @override
  String get accentCustom => 'Personale';

  @override
  String get themeColorLabel => 'Colore del tema';

  @override
  String get themeColorDefault => 'Predefinito';

  @override
  String get themeColorHint =>
      'Ricolora tutta l\'app, superfici, schede e accenti, sia nel tema scuro sia in quello chiaro.';

  @override
  String get bgStyleLabel => 'Sfondo dell\'app';

  @override
  String get bgStylePhotos => 'Foto';

  @override
  String get bgStyleSolid => 'Colore';

  @override
  String get bgStyleGradient => 'Sfumatura';

  @override
  String get gradTopLabel => 'Alto';

  @override
  String get gradBottomLabel => 'Basso';

  @override
  String get pickColorTitle => 'Scegli un colore';

  @override
  String get notifStyleLabel => 'Stile di notifica';

  @override
  String get notifStyleSound => 'Notifica con suono';

  @override
  String get notifStyleSoundDesc => 'Suono e vibrazione all\'ora di preghiera';

  @override
  String get notifStyleVibrate => 'Notifica + vibrazione';

  @override
  String get notifStyleVibrateDesc => 'Senza suono, solo vibrazione';

  @override
  String get notifStyleSilent => 'Solo notifica';

  @override
  String get notifStyleSilentDesc =>
      'Notifica discreta, senza suono né vibrazione';

  @override
  String get settingsSectionGeneral => 'Generali';

  @override
  String get settingsSectionPrayer => 'Preghiera e calcolo';

  @override
  String get settingsWidgetsLabel => 'Widget della schermata Home';

  @override
  String get settingsWidgetsDesc => '25 widget · trasparenza a scelta';

  @override
  String get widgetsScreenTitle => 'Widget';

  @override
  String get widgetsIntro =>
      'Scegli un colore e aggiungi un widget alla schermata Home. Per colori e trasparenza in seguito: tieni premuto il widget → «Impostazioni».';

  @override
  String get widgetFamilyNext => 'Prossima preghiera, conto alla rovescia';

  @override
  String get widgetFamilyTimes => 'Orari di oggi, tutti e 6';

  @override
  String get widgetFamilyDate => 'Data gregoriana e hijri';

  @override
  String get widgetFamilyQibla => 'Qibla, direzione della Mecca';

  @override
  String get widgetFamilyQuote => 'Versetto del giorno';

  @override
  String get widgetsHowTo =>
      'A mano: tieni premuto uno spazio vuoto della schermata Home → Widget → KIRAA.';

  @override
  String get widgetsRefreshBtn => 'Aggiorna i widget';

  @override
  String get widgetsRefreshDone => 'Widget aggiornati';

  @override
  String get notifSectionPermissions => 'Autorizzazioni di sistema';

  @override
  String get notifPermGranted => 'Concessa';

  @override
  String get notifPermDenied => 'Negata';

  @override
  String get notifPermNotifications => 'Notifiche';

  @override
  String get notifPermExact => 'Sveglie esatte';

  @override
  String get notifPermBattery => 'Batteria';

  @override
  String get notifBatteryOk => 'Senza restrizioni ✓';

  @override
  String get notifBatteryRestricted => 'Ottimizzata dal sistema';

  @override
  String get notifBatteryHint =>
      'Alcuni telefoni (Xiaomi, Huawei, Samsung…) ritardano o bloccano i promemoria. Tocca «Batteria» e consenti a KIRAA di ignorare l\'ottimizzazione: arriveranno al minuto esatto.';

  @override
  String get notifSectionPrayers => 'Promemoria per preghiera';

  @override
  String get notifSectionTests => 'Prove';

  @override
  String get locNoCities =>
      'Nessuna città trovata. Prova un altro nome (fr, en, ru o es).';

  @override
  String locCitiesCount(int n) {
    return '$n luoghi, funziona offline';
  }

  @override
  String get notifStateOff => 'Disattivate';

  @override
  String get methodAuto => 'Automatico (per regione)';

  @override
  String get methodFrance => 'Musulmans de France (12°)';

  @override
  String get methodRussia =>
      'Amministrazione Spirituale dei Musulmani di Russia';

  @override
  String get methodMorocco => 'Ministero degli Habous, Marocco';

  @override
  String get adjustLabel => 'Regolazione degli orari';

  @override
  String get adjustDesc =>
      'Adatta ogni orario alla tua moschea, minuto per minuto.';

  @override
  String get adjustNone => 'Nessuna regolazione';

  @override
  String get adjustActive => 'Orari regolati';

  @override
  String get scheduledTestLabel => 'Prova un promemoria tra 10 secondi';

  @override
  String get scheduledTestDesc =>
      'Blocca il telefono: il promemoria deve arrivare da solo';

  @override
  String get scheduledTestDone =>
      'Promemoria programmato. Arriva tra 10 secondi.';

  @override
  String get creditsLabel => 'Crediti';

  @override
  String get timeLeft => 'Tempo rimasto';

  @override
  String notifPlannedCount(int n) {
    return '$n promemoria programmati';
  }

  @override
  String get qiblaMapMe => 'Io';

  @override
  String get qiblaMapRoute => 'Intero percorso';

  @override
  String get qiblaKaabaShort => 'Kaaba';

  @override
  String leftHm(int h, int m) {
    return 'mancano $h h $m min';
  }

  @override
  String leftM(int m) {
    return 'mancano $m min';
  }

  @override
  String get weatherClear => 'sereno';

  @override
  String get weatherPartly => 'parzialmente nuvoloso';

  @override
  String get weatherCloudy => 'nuvoloso';

  @override
  String get weatherFog => 'nebbia';

  @override
  String get weatherRain => 'pioggia';

  @override
  String get weatherSnow => 'neve';

  @override
  String get weatherStorm => 'temporale';

  @override
  String get moonNew => 'luna nuova';

  @override
  String get moonWaxingCrescent => 'luna crescente';

  @override
  String get moonFirstQuarter => 'primo quarto';

  @override
  String get moonWaxingGibbous => 'gibbosa crescente';

  @override
  String get moonFull => 'luna piena';

  @override
  String get moonWaningGibbous => 'gibbosa calante';

  @override
  String get moonLastQuarter => 'ultimo quarto';

  @override
  String get moonWaningCrescent => 'luna calante';

  @override
  String moonToday(String name, int percent) {
    return 'Luna oggi: $name, illuminata al $percent%';
  }

  @override
  String get remindersTitle => 'Promemoria';

  @override
  String get presetsLabel => 'Temi';

  @override
  String get presetEmerald => 'Smeraldo';

  @override
  String get presetMidnight => 'Mezzanotte';

  @override
  String get presetLagoon => 'Laguna';

  @override
  String get presetGarnet => 'Granato';

  @override
  String get presetGraphite => 'Grafite';

  @override
  String get presetSand => 'Sabbia';

  @override
  String get presetDawn => 'Aurora';

  @override
  String get presetMint => 'Menta';

  @override
  String get homeBgLabel => 'Sfondo della Home';

  @override
  String get bgStyleSky => 'Cielo';

  @override
  String get skyHint =>
      'Il sole attraversa il cielo dall\'alba al Maghrib; di notte, le stelle e la fase reale della luna.';

  @override
  String get liveSkyLabel => 'Sole, luna e stelle';

  @override
  String get liveSkyHint =>
      'Sopra il tuo sfondo. Disattiva per lasciarlo semplice.';

  @override
  String get weatherLabel => 'Meteo accanto alla città';

  @override
  String get weatherHint =>
      'Fonte: Open-Meteo. Si inviano solo coordinate arrotondate a circa 10 km.';

  @override
  String get shapeTop => 'Alto';

  @override
  String get shapeBottom => 'Basso';

  @override
  String get shapeCorner => 'Angolo';

  @override
  String get shapeGlow => 'Bagliore';

  @override
  String get shapeSoft => 'Morbido';

  @override
  String get ownColors => 'Colori personali';

  @override
  String get themeColors => 'Colori del tema';

  @override
  String get ownPhoto => 'La tua foto';

  @override
  String get accentOfTheme => 'Tema';

  @override
  String get autoThemeLabel => 'Chiaro di giorno, scuro di notte';

  @override
  String get autoThemeHint =>
      'Segue il telefono: scegli un tema chiaro e uno scuro';

  @override
  String get appearanceReset => 'Ripristina';

  @override
  String get appearanceResetDone => 'Aspetto predefinito ripristinato';

  @override
  String get ayahDisplayLabel => 'Come mostrare i versetti';

  @override
  String get ayahArabic => 'Arabo';

  @override
  String get ayahTranslit => 'Trascrizione';

  @override
  String get ayahTranslation => 'Traduzione';

  @override
  String get ayahDisplayHint => 'Attivane uno o più, insieme o da soli';

  @override
  String get translationLangLabel => 'Lingua della traduzione';

  @override
  String get mosqueLabel => 'Moschea';

  @override
  String get mosqueHint => 'Disattiva per lasciare solo il cielo';

  @override
  String get qiblaMapTurn => 'Gira finché la freccia non diventa verde';

  @override
  String get photoFrameTitle => 'Regola la foto';

  @override
  String get photoFrameHint =>
      'Trascina la foto, pizzica per ingrandire. Il cerchio indica il punto più alto della luna: lascia lì il cielo libero.';

  @override
  String get photoFrameError =>
      'Impossibile aprire questa foto. Scegline un\'altra.';

  @override
  String get mosquePalm => 'Palma';

  @override
  String get mosqueLake => 'Sull\'acqua';

  @override
  String get mosqueCourt => 'Due minareti';

  @override
  String get locRecent => 'Recenti';

  @override
  String get locPopular => 'Grandi città';

  @override
  String get widgetsAddBtn => 'Aggiungi alla Home';

  @override
  String get widgetsPinAsked =>
      'Conferma nella finestra del telefono. Se non appare, consenti «Scorciatoie nella schermata Home» per KIRAA nelle impostazioni, oppure aggiungi il widget a mano.';

  @override
  String get widgetsLiveTitle => 'Conto alla rovescia al secondo';

  @override
  String get widgetsClassicTitle => 'Classici';

  @override
  String get widgetGlass => 'Vetro';

  @override
  String get widgetLiveCount => 'Conto alla rovescia · 2×2';

  @override
  String get widgetLiveRing => 'Anello · 2×2';

  @override
  String get widgetLiveStrip => 'Linea · 4×1';

  @override
  String get widgetLiveMini => 'Mini · 2×1';

  @override
  String get widgetLiveSky => 'Cielo con la moschea · 4×2';

  @override
  String get widgetLiveDay => 'Conto alla rovescia e giornata · 4×2';

  @override
  String get widgetLiveArc => 'Percorso del sole · 4×2';

  @override
  String get widgetLiveFive => 'Cinque preghiere · 4×2';

  @override
  String get moreTitle => 'Altro';

  @override
  String get prayerJumua => 'Jumu\'ah';

  @override
  String get calendarTitle => 'Calendario delle preghiere';

  @override
  String get calendarSubtitle => 'Ogni giorno per un anno';

  @override
  String get calendarTimes => 'Orari';

  @override
  String get calendarDates => 'Date importanti';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'Le date dell’Egira seguono il calendario Umm al-Qura e possono differire di un giorno dall’annuncio della tua moschea. Puoi correggerle nella pagina Ramadan.';

  @override
  String get eventNewYear => 'Capodanno islamico';

  @override
  String get eventAshura => 'Giorno di Ashura';

  @override
  String get eventRamadan => 'Inizio del Ramadan';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventArafah => 'Giorno di Arafah';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get ramadanTitle => 'Ramadan';

  @override
  String get ramadanDays => 'Giorni al Ramadan';

  @override
  String ramadanDayN(Object n) {
    return 'Giorno $n';
  }

  @override
  String get ramadanToIftar => 'All\'iftar';

  @override
  String get ramadanToSuhoor => 'Alla fine del suhur';

  @override
  String get suhoorLabel => 'Suhur fino alle';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get ramadanCalendar => 'Calendario del digiuno';

  @override
  String get hijriShift => 'Correzione lunare';

  @override
  String get hijriShiftDesc =>
      'Se nella tua moschea il mese è iniziato un giorno prima o dopo';

  @override
  String get iftarDua => 'Invocazione per l\'iftar';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get tasbihTap => 'Tocca un punto qualsiasi del cerchio';

  @override
  String tasbihRound(Object n) {
    return 'Giro $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'Oggi: $n';
  }

  @override
  String get tasbihReset => 'Azzera';

  @override
  String get azkarTitle => 'Azkar';

  @override
  String get azkarMorning => 'Mattino';

  @override
  String get azkarEvening => 'Sera';

  @override
  String get azkarPrayer => 'Dopo la preghiera';

  @override
  String get azkarSleep => 'Prima di dormire';

  @override
  String get azkarDone => 'Tutti gli azkar completati';

  @override
  String get azkarAgain => 'Ricomincia';

  @override
  String get namesTitle => '99 nomi di Allah';

  @override
  String get nameOfDay => 'Nome del giorno';

  @override
  String get mosquesTitle => 'Moschee vicine';

  @override
  String get mosqueUnnamed => 'Moschea';

  @override
  String get mosquesNone => 'Nessuna moschea trovata nelle vicinanze';

  @override
  String get mosquesError =>
      'Impossibile caricare l\'elenco. Controlla la connessione.';

  @override
  String get mosqueRoute => 'Indicazioni';

  @override
  String get mosquesPrivacy =>
      'Dati OpenStreetMap. Si invia solo un luogo approssimativo, circa 1 km.';

  @override
  String kmShort(Object n) {
    return '$n km';
  }

  @override
  String mShort(Object n) {
    return '$n m';
  }

  @override
  String get downloadsTitle => 'Corano offline';

  @override
  String get downloadAll => 'Scarica tutto il Corano';

  @override
  String get downloadStop => 'Ferma';

  @override
  String get downloadDelete => 'Elimina i download';

  @override
  String downloadsUsed(Object mb, Object n) {
    return '$n di 114 scaricate · $mb MB';
  }

  @override
  String get downloadsHint =>
      'Il Corano intero occupa 1–2 GB, meglio con il Wi-Fi. Tieni l\'app aperta fino alla fine.';

  @override
  String get downloadFailed =>
      'Download interrotto. Controlla la connessione e lo spazio libero.';

  @override
  String get downloadOne => 'Scarica';

  @override
  String get downloaded => 'Scaricata';

  @override
  String get sleepTimer => 'Timer';

  @override
  String get sleepOff => 'Disattivato';

  @override
  String minutesN(Object n) {
    return '$n min';
  }

  @override
  String get playStop => 'Una sura';

  @override
  String get playNext => 'Continuo';

  @override
  String get playRepeat => 'Ripeti';

  @override
  String get memorizeTitle => 'Memorizza';

  @override
  String get memorizeFrom => 'Dal versetto';

  @override
  String get memorizeTo => 'Al versetto';

  @override
  String get memorizeTimes => 'Ripetizioni per versetto';

  @override
  String get memorizePause => 'Pausa per ripetere ad alta voce';

  @override
  String get memorizeLoop => 'Ripeti il passaggio in ciclo';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'Versetto $v · ripetizione $i di $n';
  }

  @override
  String get adhanTitle => 'Adhan';

  @override
  String get adhanChime => 'Suono breve';

  @override
  String get adhanMedina => 'Medina, Moschea del Profeta';

  @override
  String get adhanDoha => 'Doha, Qatar';

  @override
  String get adhanAzeez => 'Aaqib Azeez, adhan breve';

  @override
  String get adhanFor => 'L\'adhan suona per';

  @override
  String get adhanFajrNote =>
      'Il Fajr ha un proprio adhan con «La preghiera è meglio del sonno». Senza adhan suona il segnale breve.';

  @override
  String get adhanLoud => 'Anche in modalità silenziosa';

  @override
  String get adhanLoudDesc => 'L\'adhan suona al volume della sveglia';

  @override
  String get adhanNeedSound => 'L\'adhan richiede lo stile con suono';

  @override
  String get extraReminders => 'Altri promemoria';

  @override
  String get kahfLabel => 'Sura Al-Kahf il venerdì';

  @override
  String get kahfBody => 'È venerdì. È il momento di leggere la sura Al-Kahf.';

  @override
  String get azkarRemind => 'Azkar del mattino e della sera';

  @override
  String get azkarMorningBody => 'È l\'ora degli azkar del mattino';

  @override
  String get azkarEveningBody => 'È l\'ora degli azkar della sera';

  @override
  String get suhoorRemind => 'Suhur in Ramadan';

  @override
  String get suhoorRemindDesc => '45 minuti prima del Fajr';

  @override
  String suhoorBody(Object time) {
    return 'Il suhur termina alle $time';
  }

  @override
  String get widgetLiveRamadan => 'Ramadan · 4×2';

  @override
  String get widgetLiveNames => 'Nome del giorno · 2×2';
}

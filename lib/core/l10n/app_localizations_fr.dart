// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SFr extends S {
  SFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'KIRAA';

  @override
  String get slogan => 'Vos prières. Votre chemin. Votre paix.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get retry => 'Réessayer';

  @override
  String get back => 'Retour';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String get done => 'Terminé';

  @override
  String get skip => 'Passer';

  @override
  String get onboardingTitle1 => 'Bienvenue sur KIRAA';

  @override
  String get onboardingBody1 =>
      'Des horaires de prière précis pour votre position, calculés en temps réel — où que vous soyez dans le monde.';

  @override
  String get onboardingTitle2 => 'Trouvez votre Qibla';

  @override
  String get onboardingBody2 =>
      'Une boussole précise et une carte interactive vous indiquent toujours la direction de la Kaaba.';

  @override
  String get onboardingTitle3 => 'Le Coran avec vous';

  @override
  String get onboardingBody3 =>
      'Lisez le Coran en calligraphie outhmanie élégante et écoutez de belles récititions.';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get locTitle => 'Choisissez votre position';

  @override
  String get locSubtitle =>
      'KIRAA utilise votre position pour calculer des horaires de prière précis.';

  @override
  String get locAutoBtn => 'Utiliser ma position actuelle';

  @override
  String get locAutoDesc => 'Détection précise par GPS';

  @override
  String get locOr => 'ou';

  @override
  String get locManualBtn => 'Choisir une ville';

  @override
  String get locSearchHint => 'Rechercher une ville…';

  @override
  String get locUseCityBtn => 'Utiliser cette ville';

  @override
  String get locLocating => 'Localisation…';

  @override
  String get locPermissionDeniedTitle => 'Position indisponible';

  @override
  String get locPermissionDeniedBody =>
      'KIRAA n\'a pas pu accéder à votre position. Vous pouvez choisir votre ville manuellement — les horaires seront calculés pour ses coordonnées.';

  @override
  String get locOpenSettings => 'Ouvrir les réglages';

  @override
  String get locServiceOffBody =>
      'Les services de localisation sont désactivés. Activez-les ou choisissez votre ville manuellement.';

  @override
  String get locPickCityTitle => 'Sélectionner une ville';

  @override
  String get locDetected => 'Position détectée';

  @override
  String get tabHome => 'Prières';

  @override
  String get tabQibla => 'Qibla';

  @override
  String get tabQuran => 'Coran';

  @override
  String get nextPrayerLabel => 'Prochaine prière';

  @override
  String countdownHM(int h, int m) {
    return '${h}h ${m}min';
  }

  @override
  String get todayPrayers => 'Prières d\'aujourd\'hui';

  @override
  String get viewSchedule => 'Voir les horaires';

  @override
  String get verseOfDay => 'Verset du jour';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Lever du soleil';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerPassed => 'Passée';

  @override
  String get prayerCurrent => 'En cours';

  @override
  String get scheduleTitle => 'Horaires de prière';

  @override
  String get scheduleLocation => 'Position';

  @override
  String get scheduleMethod => 'Méthode de calcul';

  @override
  String get scheduleAsr => 'Calcul de l\'Asr';

  @override
  String get madhabStandard => 'Standard (Shafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafite';

  @override
  String get scheduleTimezone => 'Fuseau horaire';

  @override
  String get sunriseNote =>
      'Le lever du soleil n\'est pas une prière — il marque la fin du temps du Fajr.';

  @override
  String get methodMWL => 'Ligue islamique mondiale';

  @override
  String get methodISNA => 'Islamic Society of North America (ISNA)';

  @override
  String get methodEgypt => 'Autorité générale égyptienne de topographie';

  @override
  String get methodMakkah => 'Umm al-Qura, La Mecque';

  @override
  String get methodKarachi => 'Université des sciences islamiques, Karachi';

  @override
  String get methodTehran => 'Institut de géophysique, Téhéran';

  @override
  String get methodJafari => 'Chiite duodécimain, Jafari';

  @override
  String get methodDubai => 'Dubaï (EAU)';

  @override
  String get methodKuwait => 'Koweït';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapour';

  @override
  String get methodTurkey => 'Diyanet, Turquie';

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String get qiblaInstructions =>
      'Tenez le téléphone à plat et tournez jusqu\'à amener la Kaaba sous le repère du haut';

  @override
  String get qiblaAlignedMsg => 'Aligné avec la Qibla';

  @override
  String qiblaDegValue(String deg) {
    return '$deg° par rapport au Nord';
  }

  @override
  String qiblaDistanceKm(String km) {
    return '$km km de la Kaaba';
  }

  @override
  String get qiblaOpenMap => 'Voir sur la carte';

  @override
  String get qiblaMapTitle => 'Direction de la Qibla';

  @override
  String get qiblaYourLocation => 'Votre position';

  @override
  String get qiblaKaabaLoc => 'Kaaba, La Mecque';

  @override
  String get qiblaCompassUnavailable => 'Boussole indisponible';

  @override
  String get qiblaCompassUnavailableBody =>
      'Votre appareil ne fournit pas de capteur de boussole. Utilisez la carte pour trouver la direction de la Qibla.';

  @override
  String qiblaAccuracy(String acc) {
    return 'Précision : $acc°';
  }

  @override
  String get quranTitle => 'Coran';

  @override
  String get quranSearchHint => 'Rechercher une sourate…';

  @override
  String surahVerses(int n) {
    return '$n versets';
  }

  @override
  String get surahMeccan => 'Mecquoise';

  @override
  String get surahMedinan => 'Médinoise';

  @override
  String get openReader => 'Lire';

  @override
  String get openPlayer => 'Écouter';

  @override
  String get basmalah =>
      'Au nom d\'Allah, le Tout Miséricordieux, le Très Miséricordieux';

  @override
  String verseLabel(int n) {
    return 'Verset $n';
  }

  @override
  String get fontSizeLabel => 'Taille du texte';

  @override
  String get readerHint => 'Touchez un verset pour marquer votre lecture';

  @override
  String get playerTitle => 'Récitation du Coran';

  @override
  String get reciterLabel => 'Réciteur';

  @override
  String get playingLabel => 'Lecture en cours';

  @override
  String get pausedLabel => 'En pause';

  @override
  String get bufferingLabel => 'Mise en mémoire…';

  @override
  String get loadingLabel => 'Chargement…';

  @override
  String get completedLabel => 'Terminé';

  @override
  String get errorLabel => 'Erreur de lecture';

  @override
  String get errorNetwork =>
      'Aucune connexion internet. Vérifiez votre réseau et réessayez.';

  @override
  String get errorServer =>
      'Serveur audio injoignable. Réessayez dans un instant.';

  @override
  String get errorFormat => 'Format audio non pris en charge par cet appareil.';

  @override
  String get errorNotFound =>
      'Ce fichier de récitation est indisponible. Essayez une autre sourate.';

  @override
  String get playerNote =>
      'L\'audio est diffusé en streaming — la qualité s\'adapte à votre connexion.';

  @override
  String get prevSurah => 'Sourate précédente';

  @override
  String get nextSurah => 'Sourate suivante';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get languageLabel => 'Langue';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get appearanceLabel => 'Apparence';

  @override
  String get aboutLabel => 'À propos';

  @override
  String get calcMethodLabel => 'Méthode de calcul';

  @override
  String get asrMadhabLabel => 'Calcul de l\'Asr';

  @override
  String get locationLabel => 'Position';

  @override
  String get changeLocationBtn => 'Changer de position';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get themeModeLabel => 'Thème';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeSystem => 'Système';

  @override
  String get customBgTitle => 'Arrière-plan personnalisé';

  @override
  String get customBgSubtitle =>
      'Utilisez votre propre photo comme arrière-plan de l\'application';

  @override
  String get customBgChooseBtn => 'Choisir une photo';

  @override
  String get customBgReplaceBtn => 'Remplacer la photo';

  @override
  String get customBgActiveBadge => 'Actif';

  @override
  String get standardBgTitle => 'Arrière-plans standards';

  @override
  String get bgNone => 'Couleur unie';

  @override
  String get bgDefault => 'Nuit émeraude';

  @override
  String get bgKaaba => 'La Kaaba';

  @override
  String get bgNight => 'Mosquée illuminée';

  @override
  String get bgDesert => 'Dunes du désert';

  @override
  String get bgArch => 'Arcs mauresques';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notifMasterLabel => 'Rappels de prière';

  @override
  String get notifMasterDesc =>
      'Afficher une notification et vibrer à chaque heure de prière';

  @override
  String get preRemindersLabel => 'Rappels anticipés';

  @override
  String get pre15Label => '15 minutes avant';

  @override
  String get pre15Desc => 'Se préparer pour la prière à venir';

  @override
  String get pre30Label => '30 minutes avant';

  @override
  String get pre30Desc => 'Prévenir à l\'avance';

  @override
  String get soundTestLabel => 'Tester le son des notifications';

  @override
  String get vibrationTestLabel => 'Tester la vibration';

  @override
  String get testNotifTitle => 'Rappel de prière';

  @override
  String get testNotifBody =>
      'Voici comment KIRAA vous notifiera à l\'heure de la prière.';

  @override
  String get testVibrationBody =>
      'Cette notification porte le schéma de vibration utilisé à l\'heure de la prière.';

  @override
  String get exactAlarmHint =>
      'Pour que les rappels sonnent à la minute exacte, autorisez KIRAA à définir des alarmes et rappels dans les réglages système.';

  @override
  String get exactAlarmOpen => 'Ouvrir les réglages d\'alarme';

  @override
  String get notifPermissionTitle => 'Notifications bloquées';

  @override
  String get notifPermissionBody =>
      'KIRAA a besoin de votre autorisation pour afficher les rappels de prière.';

  @override
  String get grantBtn => 'Autoriser';

  @override
  String get notifScheduledOk => 'Les rappels sont programmés';

  @override
  String get aboutTitle => 'À propos de KIRAA';

  @override
  String get aboutBody =>
      'KIRAA est une application premium pour la prière musulmane : des horaires précis, une boussole Qibla fiable et le Coran complet avec récitations — dans le respect de votre vie privée. Sans compte, sans traçage, sans publicité. La météo n’envoie que les coordonnées approximatives de votre ville et se désactive dans Apparence.';

  @override
  String get versionLabel => 'Version';

  @override
  String get supportTitle => 'Soutenir le projet';

  @override
  String get supportBody =>
      'KIRAA est gratuite et sans publicité. Si elle vous plaît, vous pouvez offrir un café à l’auteur sur Ko-fi.';

  @override
  String get cryptoTitle => 'Cryptomonnaie';

  @override
  String get cryptoHint => 'Touchez une adresse pour la copier.';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get gramComment => 'Commentaire pour Gram';

  @override
  String get gramCommentHint =>
      'Ajoutez ce commentaire au transfert Gram, sinon il pourrait ne pas arriver.';

  @override
  String get licensesLabel => 'Licences open source';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String get sourcesBody =>
      'Horaires : algorithme adhan · Texte du Coran : riwaya outhmanie · Récitations : quranicaudio.com';

  @override
  String get quoteTitle => 'Verset';

  @override
  String get quoteRefresh => 'Un autre verset';

  @override
  String get exitConfirm => 'Appuyez à nouveau pour quitter';

  @override
  String get errorGenericTitle => 'Une erreur est survenue';

  @override
  String get errorCalcBody =>
      'Les horaires de prière n\'ont pas pu être calculés pour cette position. Essayez une autre position ou une autre méthode.';

  @override
  String get permissionsJustification =>
      'KIRAA utilise votre position uniquement pour calculer les horaires de prière et la direction de la Qibla — jamais pour vous suivre.';

  @override
  String notifTimeFor(String prayer) {
    return 'C\'est l\'heure de la prière du $prayer.';
  }

  @override
  String notifSoon(String prayer, int minutes) {
    return '$prayer dans $minutes minutes.';
  }

  @override
  String get accentColorLabel => 'Couleur d\'accent';

  @override
  String get accentDefault => 'Or';

  @override
  String get accentCustom => 'Perso';

  @override
  String get themeColorLabel => 'Couleur du thème';

  @override
  String get themeColorDefault => 'Défaut';

  @override
  String get themeColorHint =>
      'Recolore toute l\'application — surfaces, cartes et accents — dans la couleur choisie, pour les thèmes sombre et clair.';

  @override
  String get bgStyleLabel => 'Fond de l\'application';

  @override
  String get bgStylePhotos => 'Photos';

  @override
  String get bgStyleSolid => 'Couleur';

  @override
  String get bgStyleGradient => 'Dégradé';

  @override
  String get gradTopLabel => 'Haut';

  @override
  String get gradBottomLabel => 'Bas';

  @override
  String get pickColorTitle => 'Choisir une couleur';

  @override
  String get notifStyleLabel => 'Style de notification';

  @override
  String get notifStyleSound => 'Push avec son';

  @override
  String get notifStyleSoundDesc =>
      'Carillon et vibration à l\'heure de la prière';

  @override
  String get notifStyleVibrate => 'Push + vibration';

  @override
  String get notifStyleVibrateDesc => 'Push silencieux, vibration seule';

  @override
  String get notifStyleSilent => 'Push seul';

  @override
  String get notifStyleSilentDesc =>
      'Notification discrète, sans son ni vibration';

  @override
  String get settingsSectionGeneral => 'Général';

  @override
  String get settingsSectionPrayer => 'Prière & calcul';

  @override
  String get settingsWidgetsLabel => 'Widgets d\'accueil';

  @override
  String get settingsWidgetsDesc => '25 widgets · transparence au choix';

  @override
  String get widgetsScreenTitle => 'Widgets';

  @override
  String get widgetsIntro =>
      'Choisissez une couleur et ajoutez un widget à l’écran d’accueil. Couleurs et transparence ensuite : maintenez le widget → « Paramètres ».';

  @override
  String get widgetFamilyNext =>
      'Prochaine prière — compte à rebours en direct';

  @override
  String get widgetFamilyTimes => 'Horaires du jour — les 6 prières';

  @override
  String get widgetFamilyDate => 'Date — grégorienne & hégirienne';

  @override
  String get widgetFamilyQibla => 'Qibla — direction de La Mecque';

  @override
  String get widgetFamilyQuote => 'Verset du jour';

  @override
  String get widgetsHowTo =>
      'À la main : appui long sur un endroit vide de l’écran d’accueil → Widgets → KIRAA.';

  @override
  String get widgetsRefreshBtn => 'Actualiser les widgets';

  @override
  String get widgetsRefreshDone => 'Widgets actualisés';

  @override
  String get notifSectionPermissions => 'Autorisations système';

  @override
  String get notifPermGranted => 'Accordé';

  @override
  String get notifPermDenied => 'Refusé';

  @override
  String get notifPermNotifications => 'Notifications';

  @override
  String get notifPermExact => 'Alarmes exactes';

  @override
  String get notifPermBattery => 'Batterie';

  @override
  String get notifBatteryOk => 'Optimisation ignorée ✓';

  @override
  String get notifBatteryRestricted => 'Optimisée par le système';

  @override
  String get notifBatteryHint =>
      'Certains téléphones (Xiaomi, Huawei, Samsung…) retardent ou suppriment les rappels. Touchez « Batterie » puis autorisez KIRAA à ignorer l\'optimisation : vos rappels partiront alors à la minute exacte.';

  @override
  String get notifSectionPrayers => 'Rappels par prière';

  @override
  String get notifSectionTests => 'Tests';

  @override
  String get locNoCities =>
      'Aucune ville trouvée. Essayez un autre nom (fr, en, ru ou es).';

  @override
  String locCitiesCount(int n) {
    return '$n localités, recherche hors ligne';
  }

  @override
  String get notifStateOff => 'Désactivés';

  @override
  String get methodAuto => 'Automatique (selon la région)';

  @override
  String get methodFrance => 'Musulmans de France (12°)';

  @override
  String get methodRussia =>
      'Administration spirituelle des musulmans de Russie';

  @override
  String get methodMorocco => 'Ministère des Habous, Maroc';

  @override
  String get adjustLabel => 'Ajustement des horaires';

  @override
  String get adjustDesc =>
      'Alignez chaque horaire sur votre mosquée, à la minute près.';

  @override
  String get adjustNone => 'Aucun ajustement';

  @override
  String get adjustActive => 'Horaires ajustés';

  @override
  String get scheduledTestLabel => 'Tester un rappel dans 10 secondes';

  @override
  String get scheduledTestDesc =>
      'Verrouillez le téléphone : le rappel doit arriver tout seul';

  @override
  String get scheduledTestDone =>
      'Rappel programmé. Il arrive dans 10 secondes.';

  @override
  String get creditsLabel => 'Crédits graphiques';

  @override
  String get timeLeft => 'Temps restant';

  @override
  String notifPlannedCount(int n) {
    return '$n rappels programmés';
  }

  @override
  String get qiblaMapMe => 'Moi';

  @override
  String get qiblaMapRoute => 'Tout le trajet';

  @override
  String get qiblaKaabaShort => 'Kaaba';

  @override
  String leftHm(int h, int m) {
    return 'dans $h h $m min';
  }

  @override
  String leftM(int m) {
    return 'dans $m min';
  }

  @override
  String get weatherClear => 'dégagé';

  @override
  String get weatherPartly => 'éclaircies';

  @override
  String get weatherCloudy => 'nuageux';

  @override
  String get weatherFog => 'brouillard';

  @override
  String get weatherRain => 'pluie';

  @override
  String get weatherSnow => 'neige';

  @override
  String get weatherStorm => 'orage';

  @override
  String get moonNew => 'nouvelle lune';

  @override
  String get moonWaxingCrescent => 'premier croissant';

  @override
  String get moonFirstQuarter => 'premier quartier';

  @override
  String get moonWaxingGibbous => 'gibbeuse croissante';

  @override
  String get moonFull => 'pleine lune';

  @override
  String get moonWaningGibbous => 'gibbeuse décroissante';

  @override
  String get moonLastQuarter => 'dernier quartier';

  @override
  String get moonWaningCrescent => 'dernier croissant';

  @override
  String moonToday(String name, int percent) {
    return 'Lune ce soir : $name, éclairée à $percent %';
  }

  @override
  String get remindersTitle => 'Rappels';

  @override
  String get presetsLabel => 'Thèmes';

  @override
  String get presetEmerald => 'Émeraude';

  @override
  String get presetMidnight => 'Minuit';

  @override
  String get presetLagoon => 'Lagon';

  @override
  String get presetGarnet => 'Grenat';

  @override
  String get presetGraphite => 'Graphite';

  @override
  String get presetSand => 'Sable';

  @override
  String get presetDawn => 'Aurore';

  @override
  String get presetMint => 'Menthe';

  @override
  String get homeBgLabel => 'Fond de l’accueil';

  @override
  String get bgStyleSky => 'Ciel';

  @override
  String get skyHint =>
      'Le soleil traverse le ciel du lever au Maghrib ; la nuit, étoiles et vraie phase de la lune.';

  @override
  String get liveSkyLabel => 'Soleil, lune et étoiles';

  @override
  String get liveSkyHint =>
      'Par-dessus votre fond. Désactivez pour un fond simple.';

  @override
  String get weatherLabel => 'Météo à côté de la ville';

  @override
  String get weatherHint =>
      'Source : Open-Meteo. Seules des coordonnées arrondies à environ 10 km sont envoyées.';

  @override
  String get shapeTop => 'Haut';

  @override
  String get shapeBottom => 'Bas';

  @override
  String get shapeCorner => 'Angle';

  @override
  String get shapeGlow => 'Halo';

  @override
  String get shapeSoft => 'Doux';

  @override
  String get ownColors => 'Vos couleurs';

  @override
  String get themeColors => 'Couleurs du thème';

  @override
  String get ownPhoto => 'Votre photo';

  @override
  String get accentOfTheme => 'Du thème';

  @override
  String get autoThemeLabel => 'Claire le jour, sombre la nuit';

  @override
  String get autoThemeHint =>
      'Suit le téléphone : choisissez un thème clair et un sombre';

  @override
  String get appearanceReset => 'Réinitialiser';

  @override
  String get appearanceResetDone => 'Apparence par défaut';

  @override
  String get ayahDisplayLabel => 'Affichage des versets';

  @override
  String get ayahArabic => 'Arabe';

  @override
  String get ayahTranslit => 'Transcription';

  @override
  String get ayahTranslation => 'Traduction';

  @override
  String get ayahDisplayHint => 'Activez-les ensemble ou un par un';

  @override
  String get translationLangLabel => 'Langue de traduction';

  @override
  String get mosqueLabel => 'Mosquée';

  @override
  String get mosqueHint => 'Désactivez pour ne garder que le ciel';

  @override
  String get qiblaMapTurn => 'Tournez-vous jusqu’à ce que la flèche soit verte';

  @override
  String get photoFrameTitle => 'Ajuster la photo';

  @override
  String get photoFrameHint =>
      'Déplacez la photo, pincez pour zoomer. Le cercle indique le point le plus haut de la lune : laissez-y du ciel.';

  @override
  String get photoFrameError =>
      'Impossible d’ouvrir cette photo. Choisissez-en une autre.';

  @override
  String get mosquePalm => 'Palmier';

  @override
  String get mosqueLake => 'Au bord de l’eau';

  @override
  String get mosqueCourt => 'Deux minarets';

  @override
  String get locRecent => 'Récents';

  @override
  String get locPopular => 'Grandes villes';

  @override
  String get widgetsAddBtn => 'Ajouter à l’écran';

  @override
  String get widgetsPinAsked =>
      'Confirmez dans la fenêtre du téléphone. Si rien n’apparaît, autorisez les « raccourcis de l’écran d’accueil » pour KIRAA ou ajoutez le widget à la main.';

  @override
  String get widgetsLiveTitle => 'Décompte à la seconde';

  @override
  String get widgetsClassicTitle => 'Classiques';

  @override
  String get widgetGlass => 'Verre';

  @override
  String get widgetLiveCount => 'Compte à rebours · 2×2';

  @override
  String get widgetLiveRing => 'Anneau · 2×2';

  @override
  String get widgetLiveStrip => 'Ligne · 4×1';

  @override
  String get widgetLiveMini => 'Mini · 2×1';

  @override
  String get widgetLiveSky => 'Ciel et mosquée · 4×2';

  @override
  String get widgetLiveDay => 'Décompte et journée · 4×2';

  @override
  String get widgetLiveArc => 'Course du soleil · 4×2';

  @override
  String get widgetLiveFive => 'Cinq prières · 4×2';

  @override
  String get moreTitle => 'Plus';

  @override
  String get prayerJumua => 'Joumou\'a';

  @override
  String get calendarTitle => 'Calendrier des prières';

  @override
  String get calendarSubtitle => 'Chaque jour, un an à l’avance';

  @override
  String get calendarTimes => 'Horaires';

  @override
  String get calendarDates => 'Dates importantes';

  @override
  String calendarIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
    );
    return '$_temp0';
  }

  @override
  String get calendarNote =>
      'Les dates de l’hégire suivent le calendrier Umm al-Qura et peuvent différer d’un jour de l’annonce de votre mosquée. La correction se trouve sur la page Ramadan.';

  @override
  String get eventNewYear => 'Nouvel an de l’hégire';

  @override
  String get eventAshura => 'Jour d’Achoura';

  @override
  String get eventRamadan => 'Début du Ramadan';

  @override
  String get eventEidFitr => 'Aïd al-Fitr';

  @override
  String get eventArafah => 'Jour d’Arafat';

  @override
  String get eventEidAdha => 'Aïd al-Adha';

  @override
  String get ramadanTitle => 'Ramadan';

  @override
  String get ramadanDays => 'Jours avant le Ramadan';

  @override
  String ramadanDayN(Object n) {
    return 'Jour $n';
  }

  @override
  String get ramadanToIftar => 'Avant l’iftar';

  @override
  String get ramadanToSuhoor => 'Avant la fin du souhour';

  @override
  String get suhoorLabel => 'Souhour jusqu’à';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get ramadanCalendar => 'Calendrier du jeûne';

  @override
  String get hijriShift => 'Correction lunaire';

  @override
  String get hijriShiftDesc =>
      'Si le mois a commencé un jour plus tôt ou plus tard dans votre mosquée';

  @override
  String get iftarDua => 'Invocation de rupture du jeûne';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get tasbihTap => 'Touchez le cercle';

  @override
  String tasbihRound(Object n) {
    return 'Tour $n';
  }

  @override
  String tasbihToday(Object n) {
    return 'Aujourd’hui : $n';
  }

  @override
  String get tasbihReset => 'Réinitialiser';

  @override
  String get azkarTitle => 'Azkar';

  @override
  String get azkarMorning => 'Matin';

  @override
  String get azkarEvening => 'Soir';

  @override
  String get azkarPrayer => 'Après la prière';

  @override
  String get azkarSleep => 'Avant de dormir';

  @override
  String get azkarDone => 'Tous les azkar sont terminés';

  @override
  String get azkarAgain => 'Recommencer';

  @override
  String get namesTitle => '99 noms d’Allah';

  @override
  String get nameOfDay => 'Nom du jour';

  @override
  String get mosquesTitle => 'Mosquées proches';

  @override
  String get mosqueUnnamed => 'Mosquée';

  @override
  String get mosquesNone => 'Aucune mosquée trouvée à proximité';

  @override
  String get mosquesError =>
      'Impossible de charger la liste. Vérifiez la connexion.';

  @override
  String get mosqueRoute => 'Itinéraire';

  @override
  String get mosquesPrivacy =>
      'Données OpenStreetMap. Seul un lieu approximatif est envoyé, environ 1 km.';

  @override
  String kmShort(Object n) {
    return '$n km';
  }

  @override
  String mShort(Object n) {
    return '$n m';
  }

  @override
  String get downloadsTitle => 'Coran hors ligne';

  @override
  String get downloadAll => 'Télécharger tout le Coran';

  @override
  String get downloadStop => 'Arrêter';

  @override
  String get downloadDelete => 'Supprimer les téléchargements';

  @override
  String downloadsUsed(Object mb, Object n) {
    return '$n sur 114 téléchargées · $mb Mo';
  }

  @override
  String get downloadsHint =>
      'Le Coran entier pèse 1 à 2 Go, préférez le Wi-Fi. Gardez l’application ouverte jusqu’à la fin.';

  @override
  String get downloadFailed =>
      'Téléchargement interrompu. Vérifiez la connexion et l’espace libre.';

  @override
  String get downloadOne => 'Télécharger';

  @override
  String get downloaded => 'Téléchargé';

  @override
  String get sleepTimer => 'Minuterie';

  @override
  String get sleepOff => 'Désactivée';

  @override
  String minutesN(Object n) {
    return '$n min';
  }

  @override
  String get playStop => 'Une sourate';

  @override
  String get playNext => 'En continu';

  @override
  String get playRepeat => 'Répéter';

  @override
  String get memorizeTitle => 'Mémorisation';

  @override
  String get memorizeFrom => 'Du verset';

  @override
  String get memorizeTo => 'Au verset';

  @override
  String get memorizeTimes => 'Répétitions par verset';

  @override
  String get memorizePause => 'Pause pour répéter';

  @override
  String get memorizeLoop => 'Répéter le passage en boucle';

  @override
  String memorizeProgress(Object i, Object n, Object v) {
    return 'Verset $v · répétition $i sur $n';
  }

  @override
  String get adhanTitle => 'Adhan';

  @override
  String get adhanChime => 'Signal court';

  @override
  String get adhanMedina => 'Médine, mosquée du Prophète';

  @override
  String get adhanDoha => 'Doha, Qatar';

  @override
  String get adhanAzeez => 'Aaqib Azeez, adhan court';

  @override
  String get adhanFor => 'L’adhan retentit pour';

  @override
  String get adhanFajrNote =>
      'Le Fajr a son propre adhan avec « La prière est meilleure que le sommeil ». Sans adhan, un signal court retentit.';

  @override
  String get adhanLoud => 'Même en mode silencieux';

  @override
  String get adhanLoudDesc => 'L’adhan utilise le volume de l’alarme';

  @override
  String get adhanNeedSound => 'L’adhan nécessite le style avec son';

  @override
  String get extraReminders => 'Autres rappels';

  @override
  String get kahfLabel => 'Sourate Al-Kahf le vendredi';

  @override
  String get kahfBody => 'C’est vendredi. Lisez la sourate Al-Kahf.';

  @override
  String get azkarRemind => 'Azkar du matin et du soir';

  @override
  String get azkarMorningBody => 'C’est l’heure des azkar du matin';

  @override
  String get azkarEveningBody => 'C’est l’heure des azkar du soir';

  @override
  String get suhoorRemind => 'Souhour pendant le Ramadan';

  @override
  String get suhoorRemindDesc => '45 minutes avant le Fajr';

  @override
  String suhoorBody(Object time) {
    return 'Le souhour se termine à $time';
  }

  @override
  String get widgetLiveRamadan => 'Ramadan · 4×2';

  @override
  String get widgetLiveNames => 'Nom du jour · 2×2';
}

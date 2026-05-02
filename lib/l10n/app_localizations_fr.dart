// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'SafeChild';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabHistory => 'Historique';

  @override
  String get tabAlerts => 'Alertes';

  @override
  String get tabSettings => 'Parametres';

  @override
  String get settingsTitle => 'Parametres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageHint => 'Choisissez la langue de l application';

  @override
  String get langFr => 'Francais';

  @override
  String get langEn => 'Anglais';

  @override
  String get langAr => 'Arabe';

  @override
  String get splashStart => 'Commencer';

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginSubtitle => 'Connectez-vous pour surveiller votre bebe';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginSignIn => 'Se connecter';

  @override
  String get loginForgotPassword => 'Mot de passe oublie ?';

  @override
  String get loginNewUser => 'Nouveau sur SafeChild ?';

  @override
  String get loginCreateSetup => 'Creer un compte et configurer l appareil';

  @override
  String get loginCreateSetupHint =>
      'Creez votre compte, puis associez votre peluche et connectez le Wi-Fi en une seule etape.';

  @override
  String get loginEmailHint => 'sarah@exemple.com';

  @override
  String get loginPasswordHint => '••••••••';

  @override
  String get loginOr => 'ou';

  @override
  String get loginWelcomeBackSnack => 'Bon retour !';

  @override
  String get loginForgotDialogTitle => 'Mot de passe oublie ?';

  @override
  String get loginForgotDialogSend => 'Envoyer le lien';

  @override
  String get loginForgotDialogSuccess =>
      'Lien de reinitialisation envoye. Verifiez votre boite mail.';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get errorRequired => 'Champ requis';

  @override
  String get errorInvalidEmail => 'Adresse email invalide';

  @override
  String get errorPasswordTooShort =>
      'Le mot de passe doit contenir au moins 8 caracteres';

  @override
  String get errorAuthWrongCredentials => 'Email ou mot de passe invalide.';

  @override
  String get errorAuthUserDisabled => 'Ce compte a ete desactive.';

  @override
  String get errorAuthOpNotAllowed =>
      'La connexion email/mot de passe est desactivee dans Firebase Authentication.';

  @override
  String get errorNetwork =>
      'Erreur reseau. Verifiez votre connexion internet.';

  @override
  String get errorFirebaseNotConfigured =>
      'Firebase n est pas configure. Ajoutez un google-services.json valide et redemarrez l application.';

  @override
  String get errorSignInGeneric => 'Echec de connexion. Veuillez reessayer.';

  @override
  String get errorResetUserNotFound => 'Aucun compte trouve pour cet email.';

  @override
  String get errorResetOpNotAllowed =>
      'La reinitialisation du mot de passe n est pas activee dans Firebase Authentication.';

  @override
  String get errorResetGeneric =>
      'Echec de l envoi de l email de reinitialisation. Veuillez reessayer.';

  @override
  String get signupTitle => 'Creer un compte';

  @override
  String get signupStep => 'Etape 1 sur 6';

  @override
  String get signupSectionAccount => 'Votre compte';

  @override
  String get signupFullName => 'Nom complet';

  @override
  String get signupConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get signupBabyName => 'Nom du bebe';

  @override
  String get signupPhone => 'Telephone';

  @override
  String get signupCreate => 'Creer un compte';

  @override
  String get signupHaveAccount => 'Vous avez deja un compte ?';

  @override
  String get signupAccountCreated =>
      'Compte cree ! Configurez maintenant votre peluche.';

  @override
  String get signupHintFullName => 'ex: Sarah Martin';

  @override
  String get signupHintEmail => 'sarah@example.com';

  @override
  String get signupHintPassword => 'Au moins 8 caracteres';

  @override
  String get signupHintConfirmPassword => 'Repetez votre mot de passe';

  @override
  String get signupHintBabyName => 'ex: Emma';

  @override
  String get signupHintPhone => 'ex: +33 6 12 34 56 78';

  @override
  String get signupValidationEnterFullName =>
      'Veuillez entrer votre nom complet';

  @override
  String get signupValidationEnterEmail => 'Veuillez entrer votre email';

  @override
  String get signupValidationEmailInvalid => 'Veuillez entrer un email valide';

  @override
  String get signupValidationEnterPassword => 'Veuillez entrer un mot de passe';

  @override
  String get signupValidationConfirmPassword =>
      'Veuillez confirmer votre mot de passe';

  @override
  String get signupValidationPasswordsMismatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get signupValidationEnterBabyName =>
      'Veuillez entrer le nom de votre bebe';

  @override
  String get signupValidationEnterPhone =>
      'Veuillez entrer votre numero de telephone';

  @override
  String get signupValidationPhoneInvalid =>
      'Veuillez entrer un numero de telephone valide';

  @override
  String get signupErrorEmailAlreadyInUse =>
      'Cet email est deja utilise. Connectez-vous ou utilisez un autre email.';

  @override
  String get signupErrorFailed => 'Echec de l inscription. Reessayez.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onbTitle1 => 'Serenite pour les parents';

  @override
  String get onbBody1 =>
      'SafeChild detecte les pleurs et vous aide a reagir rapidement, meme depuis une autre piece.';

  @override
  String get onbTitle2 => 'Votre peluche vous garde connecte';

  @override
  String get onbBody2 =>
      'La peluche detecte les pleurs, envoie des alertes via le Wi-Fi et peut apaiser votre bebe avec lumiere et berceuses.';

  @override
  String get onbTitle3 => 'Suivez le confort en temps reel';

  @override
  String get onbBody3 =>
      'Tableau de bord, Historique, Alertes et Parametres vous informent sur les episodes de pleurs et les periodes calmes.';

  @override
  String get onbTitle4 => 'Vous gardez le controle';

  @override
  String get onbBody4 =>
      'Vous choisissez les notifications, le reseau Wi-Fi et les actions SafeChild.';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingFinish => 'Configurer SafeChild';

  @override
  String get pairingIntroTitle => 'Appairage de votre SafeChild';

  @override
  String get pairingIntroStart => 'Demarrer l appairage';

  @override
  String get pairingBeforeStart => 'Avant de commencer';

  @override
  String get pairingContinue => 'Continuer';

  @override
  String get pairingBluetoothTitle => 'Activer le Bluetooth';

  @override
  String get pairingBtDialogContent =>
      'Activez le Bluetooth dans les parametres de votre appareil.';

  @override
  String get commonOk => 'OK';

  @override
  String get pairingOpenBtSettings => 'Ouvrir les parametres Bluetooth';

  @override
  String get pairingPcHintSnackbar =>
      'Associez votre PC dans l ecran Bluetooth systeme, puis revenez ici.';

  @override
  String get pairingOpenBtSettingsError =>
      'Impossible d ouvrir les parametres Bluetooth';

  @override
  String get pairingScanWait => 'Patientez avant de relancer le scan';

  @override
  String get pairingScanError => 'Erreur de scan';

  @override
  String get pairingScanFailed => 'Echec du scan';

  @override
  String get pairingIntroSubtitleSignup =>
      'Compte cree. Associez maintenant votre appareil et connectez le Wi-Fi pour terminer.';

  @override
  String get pairingIntroSubtitleDefault =>
      'Suivez ces etapes pour connecter votre appareil.';

  @override
  String get pairingStepsTitle => 'Etapes de creation et d appairage';

  @override
  String get pairingChecklistTitle => 'Checklist';

  @override
  String get pairingBtPermission => 'Autoriser la permission Bluetooth';

  @override
  String get pairingBtEnabled => 'Bluetooth active';

  @override
  String get pairingBtDisabled => 'Bluetooth desactive';

  @override
  String get pairingBtEnabledHint =>
      'Vous pouvez continuer la recherche d appareils.';

  @override
  String get pairingBtDisabledHint =>
      'Activez le Bluetooth dans les parametres pour continuer.';

  @override
  String get pairingSearchDevices => 'Rechercher des appareils';

  @override
  String get pairingSelectDevice => 'Selectionner un appareil';

  @override
  String get pairingScanningDevices => 'Recherche des appareils…';

  @override
  String get pairingDevicesDetected => 'Appareils detectes';

  @override
  String get pairingScanAgain => 'Scanner a nouveau';

  @override
  String get pairingScanInProgress => 'Scan en cours...';

  @override
  String get pairingContinueSelectedDevice =>
      'Continuer avec l appareil selectionne';

  @override
  String get pairingWifiConnectTitle => 'Connexion au Wi-Fi';

  @override
  String get pairingNetworks => 'Reseaux';

  @override
  String get pairingScan => 'Scanner';

  @override
  String get pairingEnableLocationForWifi =>
      'Activez la localisation pour voir les reseaux Wi-Fi';

  @override
  String get pairingOpenSettings => 'Ouvrir les parametres';

  @override
  String get pairingPassword => 'Mot de passe';

  @override
  String get pairingSelectNetworkFirst =>
      'Selectionnez d abord un reseau dans la liste.';

  @override
  String get pairingConnectPlush => 'Connecter la peluche';

  @override
  String get commonBack => 'Retour';

  @override
  String get dashboardSyncing => 'Synchronisation du baby monitor...';

  @override
  String get commonView => 'Voir';

  @override
  String get dashboardParentTip => 'Conseil parent';

  @override
  String get dashboardTeddyLabel => 'Peluche';

  @override
  String get dashboardTeddySubtitle => 'Son ambiant : Fort';

  @override
  String dashboardTeddyConnectionStatus(String signal) {
    return 'Son ambiant : $signal';
  }

  @override
  String get commonOnline => 'En ligne';

  @override
  String get commonOffline => 'Hors ligne';

  @override
  String get dashboardSnapshotFailed => 'Echec de la demande de capture.';

  @override
  String get dashboardTakeSnapshot => 'Prendre une capture';

  @override
  String get alertsSnapshotSent => 'Demande de capture envoyee a l appareil.';

  @override
  String get alertsSnapshotFailed => 'Echec de la demande de capture.';

  @override
  String get alertsRequestSnapshot => 'Demander une capture';

  @override
  String get commonClose => 'Fermer';

  @override
  String get alertsLoading => 'Chargement des alertes...';

  @override
  String get alertsTitle => 'Notifications';

  @override
  String get alertsEmptyTitle => 'Aucune alerte pour le moment';

  @override
  String get alertsEmptySubtitle =>
      'Vous recevrez des alertes instantanees quand votre bebe a besoin de vous.';

  @override
  String get alertsFilterEmpty => 'Aucune alerte pour ce filtre.';

  @override
  String get alertsMarkAllRead => 'Tout marquer comme lu';

  @override
  String alertsNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes attendent votre attention',
      one: '1 alerte attend votre attention',
      zero: 'Aucune alerte non lue',
    );
    return '$_temp0';
  }

  @override
  String get alertsParentTip => 'Conseil parent';

  @override
  String get alertsRecommendedActions => 'Actions recommandees';

  @override
  String get alertsHide => 'Masquer';

  @override
  String get historyLoadingProfile => 'Chargement du profil famille...';

  @override
  String get historyLoading => 'Chargement de l historique bebe...';

  @override
  String get historyTitle => 'Historique de votre bebe';

  @override
  String get historySubtitlePrefix => 'Activite et confort de';

  @override
  String get historyLoadMorePrefix => 'Charger';

  @override
  String get historyLoadMoreSuffix => 'de plus';

  @override
  String get historyEmpty => 'Aucune activite enregistree';

  @override
  String get cameraRequestSent => 'Demande de capture envoyee a la peluche.';

  @override
  String get cameraRequestFailed => 'Echec de la demande de capture.';

  @override
  String get cameraLoading => 'Connexion aux snapshots camera...';

  @override
  String get cameraTitle => 'Camera de la peluche';

  @override
  String get cameraSubtitle => 'Flux de captures de la peluche';

  @override
  String get cameraLastSnapshot => 'Derniere capture';

  @override
  String get cameraTodayPrefix => 'Aujourd hui';

  @override
  String get cameraRequestInProgress => 'Demande en cours...';

  @override
  String get cameraRefresh => 'Rafraichir la capture';

  @override
  String get cameraRecent => 'Captures recentes';

  @override
  String get cameraEmpty =>
      'Aucune capture pour le moment. Demandez-en une pour commencer.';

  @override
  String get cameraPrivacyBold => 'La camera s active uniquement a la demande';

  @override
  String get cameraPrivacySuffix =>
      ' pour preserver la batterie et la vie privee.';

  @override
  String get alertsFilterAll => 'Toutes';

  @override
  String get alertsFilterCrying => 'Pleurs';

  @override
  String get alertsFilterDanger => 'Danger';

  @override
  String get alertsFilterConnection => 'Connexion';

  @override
  String get alertsFilterSystem => 'Systeme';

  @override
  String get alertsSectionUnread => 'NON LUES';

  @override
  String get alertsSectionOlder => 'PLUS ANCIENNES';

  @override
  String get alertsDetailWhen => 'Quand';

  @override
  String get alertsDetailCategory => 'Categorie';

  @override
  String get alertsDetailDescription => 'Description';

  @override
  String get alertsDetailCode => 'Code alerte';

  @override
  String get alertsRiskHigh => 'Priorite elevee';

  @override
  String get alertsRiskAttention => 'Attention requise';

  @override
  String get alertsRiskInfo => 'Information';

  @override
  String get historyFilterToday => 'Aujourd hui';

  @override
  String get historyFilterYesterday => 'Hier';

  @override
  String get historyFilterWeek => 'Cette semaine';

  @override
  String get historyFilterMonth => 'Ce mois';

  @override
  String get historyParentInsights => 'Apercus parent';

  @override
  String get historyVisualStats => 'Statistiques visuelles de l activite bebe';

  @override
  String get historyStatusCalm => 'Calme';

  @override
  String get historyStatusCrying => 'Pleurs';

  @override
  String get historyStatusHighAlert => 'Alerte haute';

  @override
  String get historyRecentTrend => 'Tendance recente';

  @override
  String get historyDetailWhen => 'Quand';

  @override
  String get historyDetailDetails => 'Details';

  @override
  String get historyDetailType => 'Type detection';

  @override
  String get historyRoomComfort => 'Confort de la chambre';

  @override
  String get historyLabelHighPriority => 'Priorite elevee';

  @override
  String get historyLabelAttention => 'Attention requise';

  @override
  String get historyLabelStable => 'Stable';

  @override
  String get historyView => 'Voir';

  @override
  String get pairingStepScan => 'Scan';

  @override
  String get pairingStepDevice => 'Appareil';

  @override
  String get pairingStepWifi => 'WiFi';

  @override
  String get dashboardStatusCalm => 'Calme';

  @override
  String get dashboardStatusCryingDetected => 'Pleurs detectes';

  @override
  String get dashboardLevelModerate => 'Modere';

  @override
  String get dashboardLevelHigh => 'Eleve';

  @override
  String get alertsGuidanceCryHigh =>
      'Votre bebe peut etre en detresse. Verifiez immediatement et apaisez-le.';

  @override
  String get alertsGuidanceCryMild =>
      'Un episode de pleurs a ete detecte. Observez votre bebe et surveillez l evolution.';

  @override
  String get alertsGuidanceTempHot =>
      'La temperature de la chambre est elevee. Rafraichissez la piece et verifiez le confort.';

  @override
  String get alertsGuidanceTempCold =>
      'La temperature de la chambre est basse. Rechauffez la piece et couvrez votre bebe.';

  @override
  String get alertsGuidanceHumidity =>
      'L humidite est hors plage de confort. Ajustez la ventilation ou l humidification.';

  @override
  String get alertsGuidanceGas =>
      'Risque sur la qualite de l air detecte. Aerez immediatement et verifiez la securite.';

  @override
  String get alertsGuidanceDefault =>
      'Veuillez verifier cette alerte et confirmer que votre bebe et la chambre sont en securite.';

  @override
  String get alertsActionCry1 => 'Allez verifier votre bebe physiquement.';

  @override
  String get alertsActionCry2 =>
      'Utilisez le mode apaisement (berceuse/vibration) si besoin.';

  @override
  String get alertsActionCry3 =>
      'Demandez une capture pour verifier l etat actuel.';

  @override
  String get alertsActionEnv1 =>
      'Ajustez l environnement de la chambre (clim/chauffage/humidificateur).';

  @override
  String get alertsActionEnv2 =>
      'Verifiez a nouveau les vetements et le confort du bebe.';

  @override
  String get alertsActionEnv3 =>
      'Surveillez les prochaines mesures dans Historique.';

  @override
  String get alertsActionGas1 => 'Aerez la chambre immediatement.';

  @override
  String get alertsActionGas2 =>
      'Deplacez le bebe vers un endroit plus sur si necessaire.';

  @override
  String get alertsActionGas3 =>
      'Inspectez une eventuelle source de gaz/fumee.';

  @override
  String get alertsActionDefault1 =>
      'Consultez attentivement les details de l alerte.';

  @override
  String get alertsActionDefault2 =>
      'Verifiez les dernieres mesures du dashboard.';

  @override
  String get alertsActionDefault3 =>
      'Continuez la surveillance pour detecter une recurrence.';

  @override
  String get historyGuidanceHigh =>
      'Verifiez votre bebe maintenant et le confort de la chambre.';

  @override
  String get historyGuidanceAttention =>
      'Observez votre bebe et surveillez si les pleurs continuent.';

  @override
  String get historyGuidanceStable =>
      'Aucune action urgente. Continuez la surveillance normale.';

  @override
  String get historyTempUnavailable => 'Temperature indisponible';

  @override
  String get historyTempCold => 'La chambre peut etre trop froide';

  @override
  String get historyTempHot => 'La chambre peut etre trop chaude';

  @override
  String get historyTempOk => 'La temperature de la chambre est confortable';

  @override
  String get historyHumidityUnavailable => 'Humidite indisponible';

  @override
  String get historyHumidityDry => 'L air peut etre trop sec';

  @override
  String get historyHumidityHumid => 'L air peut etre trop humide';

  @override
  String get historyHumidityOk => 'L humidite est dans une plage saine';

  @override
  String get splashBrandSafe => 'Safe';

  @override
  String get splashBrandChild => 'Child';

  @override
  String get splashTagline => 'Surveillance intelligente et rassurante';

  @override
  String get commonOff => 'Desactive';

  @override
  String get commonSaveFailed => 'Echec de l enregistrement.';

  @override
  String get teddyReactionsTitle => 'Reactions de la peluche';

  @override
  String get teddyLullabyLabel => 'Berceuse';

  @override
  String get lullabyTwinkle => 'Twinkle Twinkle';

  @override
  String get lullabyBrahms => 'Berceuse de Brahms';

  @override
  String get lullabyHushLittle => 'Hush Little Baby';

  @override
  String get lullabyRockABye => 'Rock-a-bye Baby';

  @override
  String get teddyVibrationLabel => 'Mode de vibration';

  @override
  String get teddyVibrationGentle => 'Doux';

  @override
  String get teddyVibrationStrong => 'Fort';

  @override
  String get teddyLedLabel => 'Lumiere (LED)';

  @override
  String get teddyLedSubtitle => 'Actionneur lumineux de la peluche';

  @override
  String get teddyLedAuto => 'Auto';

  @override
  String get teddyLedAlways => 'Toujours';

  @override
  String get dashboardGreetingMorning => 'Bonjour';

  @override
  String get dashboardGreetingAfternoon => 'Bon apres-midi';

  @override
  String get dashboardGreetingEvening => 'Bonsoir';

  @override
  String get commonFallbackParent => 'Parent';

  @override
  String get commonFallbackBaby => 'Bebe';

  @override
  String dashboardWatchingChild(String childName) {
    return 'Surveillance de $childName';
  }

  @override
  String dashboardAlertBannerCrying(String childName) {
    return '$childName — pleurs detectes';
  }

  @override
  String get dashboardAllWell => 'TOUT VA BIEN';

  @override
  String get dashboardCalmDescription =>
      'Votre bebe semble confortable. Aucune alerte critique recente.';

  @override
  String get dashboardAlertDescription =>
      'Verifiez votre bebe ou ouvrez les details.';

  @override
  String get dashboardSoundLabel => 'SON';

  @override
  String get dashboardLastCryLabel => 'DERNIERS PLEURS';

  @override
  String dashboardDurationPrefix(String value) {
    return 'Duree : $value';
  }

  @override
  String get commonJustNow => 'A l instant';

  @override
  String commonAgoMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n min',
      one: 'Il y a 1 min',
    );
    return '$_temp0';
  }

  @override
  String commonAgoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n h',
      one: 'Il y a 1 h',
    );
    return '$_temp0';
  }

  @override
  String commonAgoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n j',
      one: 'Il y a 1 j',
    );
    return '$_temp0';
  }

  @override
  String get dashboardEnvTemp => 'Temp';

  @override
  String get dashboardEnvHumidity => 'Humidite';

  @override
  String get dashboardEnvAir => 'Air';

  @override
  String get dashboardEnvLight => 'Lumiere';

  @override
  String get dashboardLightLow => 'Faible';

  @override
  String get dashboardLightHigh => 'Forte';

  @override
  String get dashboardTipTooHot => 'La chambre semble chaude. Visez 20-24 °C.';

  @override
  String get dashboardTipTooCold =>
      'La chambre semble froide. Ajoutez une couche legere.';

  @override
  String get dashboardTipHumidHigh =>
      'Humidite elevee. Aerez la chambre si possible.';

  @override
  String get dashboardTipHumidLow =>
      'Humidite basse. Pensez a un humidificateur.';

  @override
  String get dashboardTipAirPoor =>
      'Qualite de l air reduite. Verifiez la ventilation.';

  @override
  String get dashboardTipAllGood =>
      'L environnement semble confortable pour votre bebe.';

  @override
  String get signalStrong => 'Fort';

  @override
  String get signalMedium => 'Moyen';

  @override
  String get signalWeak => 'Faible';

  @override
  String get liveNow => 'A l\'instant';

  @override
  String liveSecondsAgo(int n) {
    return 'Mis a jour il y a ${n}s';
  }

  @override
  String liveMinutesAgo(int n) {
    return 'Il y a $n min';
  }

  @override
  String get liveRefreshing => 'Actualisation...';

  @override
  String dashboardLiveLabel(String timeAgo) {
    return 'Direct · $timeAgo';
  }

  @override
  String get dashboardLiveJustNow => 'Direct · Mis a jour a l instant';

  @override
  String dashboardLiveUpdatedAgo(String timeAgo) {
    return 'Direct · Mis a jour $timeAgo';
  }

  @override
  String alertModalTitle(String childName) {
    return '$childName pleure !';
  }

  @override
  String alertModalSubtitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Pleurs intenses detectes depuis $minutes minutes',
      one: 'Pleurs intenses detectes depuis 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get alertModalOpenCamera => 'Ouvrir la camera';

  @override
  String get alertModalPlayLullaby => 'Lancer la berceuse';

  @override
  String get alertModalImComing => 'J arrive';

  @override
  String get commonDismiss => 'Ignorer';

  @override
  String get historySummaryEmpty => 'Aucune activite enregistree';

  @override
  String historySummaryStats(int episodes, String longest, int ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other:
          '$episodes episodes de pleurs · Plus long : $longest · $ratio% calme',
      one: '1 episode de pleurs · Plus long : $longest · $ratio% calme',
      zero: 'Aucun episode de pleurs · Plus long : $longest · $ratio% calme',
    );
    return '$_temp0';
  }

  @override
  String get historyEmptyCta => 'Voir le tableau de bord';

  @override
  String alertsAiConfidence(int confidence) {
    return 'Confiance IA : $confidence%';
  }

  @override
  String alertsPlushReaction(String reaction) {
    return 'Reaction peluche : $reaction';
  }

  @override
  String get alertsViewSnapshot => 'Voir la capture';

  @override
  String get alertsEmptyCta => 'Voir le tableau de bord';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get settingsSectionPlushReactions => 'REACTIONS DE LA PELUCHE';

  @override
  String get settingsSectionAlertThresholds => 'SEUILS D ALERTE';

  @override
  String get settingsSectionNotifications => 'NOTIFICATIONS';

  @override
  String get settingsSectionParentRoutine => 'ROUTINE PARENT';

  @override
  String get settingsSectionDevice => 'APPAREIL';

  @override
  String get settingsSectionAccount => 'COMPTE';

  @override
  String get settingsLullabyOnCrying => 'Berceuse sur pleurs';

  @override
  String get settingsVibrationOnCrying => 'Vibration sur pleurs';

  @override
  String get settingsLedBreathing => 'Lumiere LED respirante';

  @override
  String get settingsChooseLullaby => 'Choisir la berceuse';

  @override
  String get settingsLullabySoon =>
      'La selection personnalisee de berceuse arrive bientot.';

  @override
  String get settingsCrySensitivity => 'Sensibilite pleurs';

  @override
  String get settingsSensitivityLow => 'Faible';

  @override
  String get settingsSensitivityMedium => 'Moyenne';

  @override
  String get settingsSensitivityHigh => 'Elevee';

  @override
  String get settingsAlertAfter => 'Alerter apres';

  @override
  String settingsMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsPushNotifications => 'Notifications push';

  @override
  String get settingsSoundAlerts => 'Alertes sonores';

  @override
  String get settingsVibrationAlerts => 'Alertes vibration';

  @override
  String get settingsActivateNightMode => 'Activer mode nuit';

  @override
  String get settingsActivateDayMode => 'Activer mode jour';

  @override
  String get settingsNightModeApplied => 'Mode nuit active';

  @override
  String get settingsDayModeApplied => 'Mode jour active';

  @override
  String get settingsPlushConnection => 'Connexion peluche';

  @override
  String get settingsConnected => 'Connecte';

  @override
  String get settingsDiagSoon => 'Le panneau de diagnostic arrive bientot.';

  @override
  String get settingsWifiNetwork => 'Reseau Wi-Fi';

  @override
  String get settingsFirmwareVersion => 'Version firmware';

  @override
  String get settingsBleRePair => 'Re-appairer la peluche via BLE';

  @override
  String get settingsChangePassword => 'Changer le mot de passe';

  @override
  String get settingsPrivacyData => 'Confidentialite et donnees';

  @override
  String get settingsLogout => 'Se deconnecter';

  @override
  String settingsWatching(String babyName) {
    return 'Surveillance : $babyName';
  }

  @override
  String get settingsEditProfile => 'Modifier profil';

  @override
  String get settingsPasswordUpdated => 'Mot de passe mis a jour avec succes.';

  @override
  String get settingsPasswordChangeFailed =>
      'Echec du changement du mot de passe. Reessayez.';

  @override
  String get settingsCurrentPasswordIncorrect =>
      'Le mot de passe actuel est incorrect.';

  @override
  String get settingsPasswordDifferentRequired =>
      'Le nouveau mot de passe doit etre different.';

  @override
  String get settingsGenericErrorRetry => 'Une erreur est survenue. Reessayez.';

  @override
  String get settingsCurrentPassword => 'Mot de passe actuel';

  @override
  String get settingsNewPassword => 'Nouveau mot de passe';

  @override
  String get settingsConfirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get settingsEnterCurrentPassword => 'Entrez votre mot de passe actuel';

  @override
  String get settingsEnterNewPassword => 'Entrez un nouveau mot de passe';

  @override
  String get settingsRepeatNewPassword => 'Repetez le nouveau mot de passe';

  @override
  String get settingsPasswordsMismatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get settingsPrivacyTitle => 'Confidentialite et donnees';

  @override
  String get settingsPrivacyBody =>
      'SafeChild stocke les donnees de surveillance dans votre projet Firebase. Les captures sont demandees a la demande pour preserver la vie privee.';

  @override
  String get settingsLogoutConfirmTitle => 'Se deconnecter';

  @override
  String get settingsLogoutConfirmBody =>
      'Voulez-vous vraiment vous deconnecter ?';

  @override
  String get settingsLogoutFailed => 'Echec de la deconnexion';

  @override
  String get settingsEditProfileTitle => 'Modifier le profil';

  @override
  String get settingsFullName => 'Nom complet';

  @override
  String get settingsChildName => 'Nom de l enfant';

  @override
  String get settingsProfileUpdated => 'Profil mis a jour';

  @override
  String get settingsProfileUpdateFailed => 'Echec de mise a jour du profil';

  @override
  String get settingsWifiTitle => 'Reseau Wi-Fi';

  @override
  String get settingsWifiOnlyBody =>
      'L application fonctionne uniquement lorsque vous etes connecte a ce reseau.';

  @override
  String get settingsWifiSsidLabel => 'Nom du reseau (SSID)';

  @override
  String settingsWifiSaved(String ssid) {
    return 'Wi-Fi defini sur \"$ssid\". Connectez-vous pour utiliser l application.';
  }

  @override
  String get settingsWifiSaveFailed => 'Echec d enregistrement du reseau Wi-Fi';

  @override
  String get settingsAppVersion => 'SafeChild v1.0.0 · Made with love';

  @override
  String get pairingBeforeStartSubtitle =>
      'Assurez-vous que tout est pret. Ensuite, nous activerons le Bluetooth et trouverons votre appareil.';

  @override
  String get pairingChecklistPowerOn =>
      'Allumez votre peluche SafeChild (bouton power).';

  @override
  String get pairingChecklistBtNext =>
      'Nous activerons le Bluetooth au prochain ecran.';

  @override
  String get pairingChecklistStayClose =>
      'Restez proche de votre appareil pour une connexion fiable.';

  @override
  String get pairingDevice => 'Appareil';

  @override
  String get pairingIntroStep1 =>
      'Creez votre compte (email, nom parent, nom enfant).';

  @override
  String get pairingIntroStep2 =>
      'Allumez votre peluche SafeChild (bouton power).';

  @override
  String get pairingIntroStep2Hint =>
      'Assurez-vous que la peluche est chargee et visible.';

  @override
  String get pairingIntroStep3 => 'Activez le Bluetooth sur votre telephone.';

  @override
  String get pairingIntroStep3Hint => 'Nous vous guidons a l ecran suivant.';

  @override
  String get pairingIntroStep4 => 'Selectionnez votre appareil dans la liste.';

  @override
  String get pairingIntroStep4Hint =>
      'Choisissez votre peluche ou votre PC pour un test.';

  @override
  String get pairingIntroStep5 => 'Connectez la peluche a votre reseau Wi-Fi.';

  @override
  String get pairingIntroStep5Hint =>
      'Selectionnez votre reseau domicile et entrez le mot de passe.';

  @override
  String get pairingIntroStep6 => 'Termine ! Votre peluche est prete.';

  @override
  String get pairingIntroStep6Hint =>
      'Vous pouvez commencer la surveillance depuis l application.';

  @override
  String pairingStepOfTotal(int step, int total) {
    return 'Etape $step sur $total';
  }

  @override
  String get pairingBluetoothNeededSubtitle =>
      'Le Bluetooth est necessaire pour trouver votre appareil SafeChild ou tester avec votre PC.';

  @override
  String get pairingBleWrongPlaceBanner =>
      'IMPORTANT — Si vous cherchez SafeChild dans Parametres du telephone puis Bluetooth puis Appareils disponibles : vous ne le verrez JAMAIS (ce n est pas du Bluetooth classique). Restez dans l app SafeChild sur CETTE page et touchez Scanner a nouveau (Bluetooth + localisation actives).';

  @override
  String get pairingPcPairHint =>
      'Le SafeChild utilise le Bluetooth basse consommation (BLE) : il n apparait en general pas dans les reglages Android sous Appareils disponibles. Utilisez uniquement Scanner a nouveau ici (Bluetooth + localisation actives).';

  @override
  String get pairingAllDetectedHint =>
      'Appareils BLE vus par cette etape (pas la liste des reglages systeme).';

  @override
  String get pairingNoDeviceDetectedHint =>
      'Activez Bluetooth et localisation puis Scanner. La carte doit clignoter (1er demarrage). Si deja appairée, elle n emet plus le BLE : moniteur serie 115200, tapez clear pairing puis Entree — ou Arduino : Effacer la flash a la compilation.';

  @override
  String get pairingSignalStrong => 'Signal fort';

  @override
  String get pairingSignalGood => 'Signal moyen';

  @override
  String get pairingSignalWeak => 'Signal faible';

  @override
  String get pairingForTestLabel => 'Pour test (sans appareil reel)';

  @override
  String get pairingDemoHint => 'Demo — continuer le test du flux';

  @override
  String get pairingWifiSubtitle =>
      'Votre peluche a besoin d acces internet. Selectionnez un reseau dans la liste.';

  @override
  String get pairingWifiGpsRequired =>
      'Sur Android, le scan Wi-Fi exige la localisation (GPS). Activez-la puis relancez le scan.';

  @override
  String get pairingWifiScanHint =>
      'Appuyez sur Scanner pour trouver les reseaux Wi-Fi proches. Si rien n apparait, activez le GPS et rescanez.';

  @override
  String pairingWifiSignalDbm(int level) {
    return 'Signal : $level dBm';
  }

  @override
  String get pairingHiddenNetwork => '(masque)';

  @override
  String get successStep6Of6 => 'Etape 6 sur 6';

  @override
  String get successLaunchingApp => 'Lancement de l application';

  @override
  String get successReadyTitle => 'Votre peluche est prete ! 🧸🎉';

  @override
  String get successReadySubtitle =>
      'SafeChild est connecte et pret a vous aider';

  @override
  String get successConfigDoneSnack => 'Configuration terminee. Bienvenue !';

  @override
  String get successLetsGo => 'Allons-y !';

  @override
  String get wifiGateChecking => 'Verification du reseau...';

  @override
  String get wifiGateConnectWifiTitle => 'Connectez-vous a un reseau Wi-Fi';

  @override
  String get wifiGateConnectWifiBody =>
      'Cette application fonctionne uniquement en Wi-Fi. Connectez-vous dans les parametres de votre appareil.';

  @override
  String get wifiGateWrongWifiTitle => 'Mauvais reseau Wi-Fi';

  @override
  String get wifiGateWrongWifiBody =>
      'Cette application fonctionne uniquement sur le Wi-Fi selectionne dans Parametres.';

  @override
  String get wifiGateAllowedLabel => 'Autorise (depuis Parametres) :';

  @override
  String get wifiGateCurrentLabel => 'Actuel :';

  @override
  String get wifiGateRecheck => 'Verifier a nouveau';

  @override
  String get wifiGateOpenSettings => 'Ouvrir les parametres';
}

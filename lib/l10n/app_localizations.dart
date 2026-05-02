import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'SafeChild'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get tabHome;

  /// No description provided for @tabHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get tabHistory;

  /// No description provided for @tabAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get tabAlerts;

  /// No description provided for @tabSettings.
  ///
  /// In fr, this message translates to:
  /// **'Parametres'**
  String get tabSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parametres'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la langue de l application'**
  String get settingsLanguageHint;

  /// No description provided for @langFr.
  ///
  /// In fr, this message translates to:
  /// **'Francais'**
  String get langFr;

  /// No description provided for @langEn.
  ///
  /// In fr, this message translates to:
  /// **'Anglais'**
  String get langEn;

  /// No description provided for @langAr.
  ///
  /// In fr, this message translates to:
  /// **'Arabe'**
  String get langAr;

  /// No description provided for @splashStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get splashStart;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour surveiller votre bebe'**
  String get loginSubtitle;

  /// No description provided for @loginEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get loginPassword;

  /// No description provided for @loginSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginSignIn;

  /// No description provided for @loginForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublie ?'**
  String get loginForgotPassword;

  /// No description provided for @loginNewUser.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau sur SafeChild ?'**
  String get loginNewUser;

  /// No description provided for @loginCreateSetup.
  ///
  /// In fr, this message translates to:
  /// **'Creer un compte et configurer l appareil'**
  String get loginCreateSetup;

  /// No description provided for @loginCreateSetupHint.
  ///
  /// In fr, this message translates to:
  /// **'Creez votre compte, puis associez votre peluche et connectez le Wi-Fi en une seule etape.'**
  String get loginCreateSetupHint;

  /// No description provided for @loginEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'sarah@exemple.com'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'••••••••'**
  String get loginPasswordHint;

  /// No description provided for @loginOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get loginOr;

  /// No description provided for @loginWelcomeBackSnack.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get loginWelcomeBackSnack;

  /// No description provided for @loginForgotDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublie ?'**
  String get loginForgotDialogTitle;

  /// No description provided for @loginForgotDialogSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get loginForgotDialogSend;

  /// No description provided for @loginForgotDialogSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Lien de reinitialisation envoye. Verifiez votre boite mail.'**
  String get loginForgotDialogSuccess;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @errorRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ requis'**
  String get errorRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get errorInvalidEmail;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caracteres'**
  String get errorPasswordTooShort;

  /// No description provided for @errorAuthWrongCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe invalide.'**
  String get errorAuthWrongCredentials;

  /// No description provided for @errorAuthUserDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a ete desactive.'**
  String get errorAuthUserDisabled;

  /// No description provided for @errorAuthOpNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'La connexion email/mot de passe est desactivee dans Firebase Authentication.'**
  String get errorAuthOpNotAllowed;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Erreur reseau. Verifiez votre connexion internet.'**
  String get errorNetwork;

  /// No description provided for @errorFirebaseNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Firebase n est pas configure. Ajoutez un google-services.json valide et redemarrez l application.'**
  String get errorFirebaseNotConfigured;

  /// No description provided for @errorSignInGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Echec de connexion. Veuillez reessayer.'**
  String get errorSignInGeneric;

  /// No description provided for @errorResetUserNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte trouve pour cet email.'**
  String get errorResetUserNotFound;

  /// No description provided for @errorResetOpNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'La reinitialisation du mot de passe n est pas activee dans Firebase Authentication.'**
  String get errorResetOpNotAllowed;

  /// No description provided for @errorResetGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Echec de l envoi de l email de reinitialisation. Veuillez reessayer.'**
  String get errorResetGeneric;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Creer un compte'**
  String get signupTitle;

  /// No description provided for @signupStep.
  ///
  /// In fr, this message translates to:
  /// **'Etape 1 sur 6'**
  String get signupStep;

  /// No description provided for @signupSectionAccount.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte'**
  String get signupSectionAccount;

  /// No description provided for @signupFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get signupFullName;

  /// No description provided for @signupConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get signupConfirmPassword;

  /// No description provided for @signupBabyName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du bebe'**
  String get signupBabyName;

  /// No description provided for @signupPhone.
  ///
  /// In fr, this message translates to:
  /// **'Telephone'**
  String get signupPhone;

  /// No description provided for @signupCreate.
  ///
  /// In fr, this message translates to:
  /// **'Creer un compte'**
  String get signupCreate;

  /// No description provided for @signupHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez deja un compte ?'**
  String get signupHaveAccount;

  /// No description provided for @signupAccountCreated.
  ///
  /// In fr, this message translates to:
  /// **'Compte cree ! Configurez maintenant votre peluche.'**
  String get signupAccountCreated;

  /// No description provided for @signupHintFullName.
  ///
  /// In fr, this message translates to:
  /// **'ex: Sarah Martin'**
  String get signupHintFullName;

  /// No description provided for @signupHintEmail.
  ///
  /// In fr, this message translates to:
  /// **'sarah@example.com'**
  String get signupHintEmail;

  /// No description provided for @signupHintPassword.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caracteres'**
  String get signupHintPassword;

  /// No description provided for @signupHintConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Repetez votre mot de passe'**
  String get signupHintConfirmPassword;

  /// No description provided for @signupHintBabyName.
  ///
  /// In fr, this message translates to:
  /// **'ex: Emma'**
  String get signupHintBabyName;

  /// No description provided for @signupHintPhone.
  ///
  /// In fr, this message translates to:
  /// **'ex: +33 6 12 34 56 78'**
  String get signupHintPhone;

  /// No description provided for @signupValidationEnterFullName.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer votre nom complet'**
  String get signupValidationEnterFullName;

  /// No description provided for @signupValidationEnterEmail.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer votre email'**
  String get signupValidationEnterEmail;

  /// No description provided for @signupValidationEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer un email valide'**
  String get signupValidationEmailInvalid;

  /// No description provided for @signupValidationEnterPassword.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer un mot de passe'**
  String get signupValidationEnterPassword;

  /// No description provided for @signupValidationConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez confirmer votre mot de passe'**
  String get signupValidationConfirmPassword;

  /// No description provided for @signupValidationPasswordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get signupValidationPasswordsMismatch;

  /// No description provided for @signupValidationEnterBabyName.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer le nom de votre bebe'**
  String get signupValidationEnterBabyName;

  /// No description provided for @signupValidationEnterPhone.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer votre numero de telephone'**
  String get signupValidationEnterPhone;

  /// No description provided for @signupValidationPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer un numero de telephone valide'**
  String get signupValidationPhoneInvalid;

  /// No description provided for @signupErrorEmailAlreadyInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cet email est deja utilise. Connectez-vous ou utilisez un autre email.'**
  String get signupErrorEmailAlreadyInUse;

  /// No description provided for @signupErrorFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de l inscription. Reessayez.'**
  String get signupErrorFailed;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onbTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Serenite pour les parents'**
  String get onbTitle1;

  /// No description provided for @onbBody1.
  ///
  /// In fr, this message translates to:
  /// **'SafeChild detecte les pleurs et vous aide a reagir rapidement, meme depuis une autre piece.'**
  String get onbBody1;

  /// No description provided for @onbTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Votre peluche vous garde connecte'**
  String get onbTitle2;

  /// No description provided for @onbBody2.
  ///
  /// In fr, this message translates to:
  /// **'La peluche detecte les pleurs, envoie des alertes via le Wi-Fi et peut apaiser votre bebe avec lumiere et berceuses.'**
  String get onbBody2;

  /// No description provided for @onbTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Suivez le confort en temps reel'**
  String get onbTitle3;

  /// No description provided for @onbBody3.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord, Historique, Alertes et Parametres vous informent sur les episodes de pleurs et les periodes calmes.'**
  String get onbBody3;

  /// No description provided for @onbTitle4.
  ///
  /// In fr, this message translates to:
  /// **'Vous gardez le controle'**
  String get onbTitle4;

  /// No description provided for @onbBody4.
  ///
  /// In fr, this message translates to:
  /// **'Vous choisissez les notifications, le reseau Wi-Fi et les actions SafeChild.'**
  String get onbBody4;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingFinish.
  ///
  /// In fr, this message translates to:
  /// **'Configurer SafeChild'**
  String get onboardingFinish;

  /// No description provided for @pairingIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appairage de votre SafeChild'**
  String get pairingIntroTitle;

  /// No description provided for @pairingIntroStart.
  ///
  /// In fr, this message translates to:
  /// **'Demarrer l appairage'**
  String get pairingIntroStart;

  /// No description provided for @pairingBeforeStart.
  ///
  /// In fr, this message translates to:
  /// **'Avant de commencer'**
  String get pairingBeforeStart;

  /// No description provided for @pairingContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get pairingContinue;

  /// No description provided for @pairingBluetoothTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activer le Bluetooth'**
  String get pairingBluetoothTitle;

  /// No description provided for @pairingBtDialogContent.
  ///
  /// In fr, this message translates to:
  /// **'Activez le Bluetooth dans les parametres de votre appareil.'**
  String get pairingBtDialogContent;

  /// No description provided for @commonOk.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @pairingOpenBtSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les parametres Bluetooth'**
  String get pairingOpenBtSettings;

  /// No description provided for @pairingPcHintSnackbar.
  ///
  /// In fr, this message translates to:
  /// **'Associez votre PC dans l ecran Bluetooth systeme, puis revenez ici.'**
  String get pairingPcHintSnackbar;

  /// No description provided for @pairingOpenBtSettingsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d ouvrir les parametres Bluetooth'**
  String get pairingOpenBtSettingsError;

  /// No description provided for @pairingScanWait.
  ///
  /// In fr, this message translates to:
  /// **'Patientez avant de relancer le scan'**
  String get pairingScanWait;

  /// No description provided for @pairingScanError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de scan'**
  String get pairingScanError;

  /// No description provided for @pairingScanFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec du scan'**
  String get pairingScanFailed;

  /// No description provided for @pairingIntroSubtitleSignup.
  ///
  /// In fr, this message translates to:
  /// **'Compte cree. Associez maintenant votre appareil et connectez le Wi-Fi pour terminer.'**
  String get pairingIntroSubtitleSignup;

  /// No description provided for @pairingIntroSubtitleDefault.
  ///
  /// In fr, this message translates to:
  /// **'Suivez ces etapes pour connecter votre appareil.'**
  String get pairingIntroSubtitleDefault;

  /// No description provided for @pairingStepsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Etapes de creation et d appairage'**
  String get pairingStepsTitle;

  /// No description provided for @pairingChecklistTitle.
  ///
  /// In fr, this message translates to:
  /// **'Checklist'**
  String get pairingChecklistTitle;

  /// No description provided for @pairingBtPermission.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser la permission Bluetooth'**
  String get pairingBtPermission;

  /// No description provided for @pairingBtEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth active'**
  String get pairingBtEnabled;

  /// No description provided for @pairingBtDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth desactive'**
  String get pairingBtDisabled;

  /// No description provided for @pairingBtEnabledHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez continuer la recherche d appareils.'**
  String get pairingBtEnabledHint;

  /// No description provided for @pairingBtDisabledHint.
  ///
  /// In fr, this message translates to:
  /// **'Activez le Bluetooth dans les parametres pour continuer.'**
  String get pairingBtDisabledHint;

  /// No description provided for @pairingSearchDevices.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher des appareils'**
  String get pairingSearchDevices;

  /// No description provided for @pairingSelectDevice.
  ///
  /// In fr, this message translates to:
  /// **'Selectionner un appareil'**
  String get pairingSelectDevice;

  /// No description provided for @pairingScanningDevices.
  ///
  /// In fr, this message translates to:
  /// **'Recherche des appareils…'**
  String get pairingScanningDevices;

  /// No description provided for @pairingDevicesDetected.
  ///
  /// In fr, this message translates to:
  /// **'Appareils detectes'**
  String get pairingDevicesDetected;

  /// No description provided for @pairingScanAgain.
  ///
  /// In fr, this message translates to:
  /// **'Scanner a nouveau'**
  String get pairingScanAgain;

  /// No description provided for @pairingScanInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Scan en cours...'**
  String get pairingScanInProgress;

  /// No description provided for @pairingContinueSelectedDevice.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec l appareil selectionne'**
  String get pairingContinueSelectedDevice;

  /// No description provided for @pairingWifiConnectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au Wi-Fi'**
  String get pairingWifiConnectTitle;

  /// No description provided for @pairingNetworks.
  ///
  /// In fr, this message translates to:
  /// **'Reseaux'**
  String get pairingNetworks;

  /// No description provided for @pairingScan.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get pairingScan;

  /// No description provided for @pairingEnableLocationForWifi.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation pour voir les reseaux Wi-Fi'**
  String get pairingEnableLocationForWifi;

  /// No description provided for @pairingOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les parametres'**
  String get pairingOpenSettings;

  /// No description provided for @pairingPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get pairingPassword;

  /// No description provided for @pairingSelectNetworkFirst.
  ///
  /// In fr, this message translates to:
  /// **'Selectionnez d abord un reseau dans la liste.'**
  String get pairingSelectNetworkFirst;

  /// No description provided for @pairingConnectPlush.
  ///
  /// In fr, this message translates to:
  /// **'Connecter la peluche'**
  String get pairingConnectPlush;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @dashboardSyncing.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation du baby monitor...'**
  String get dashboardSyncing;

  /// No description provided for @commonView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get commonView;

  /// No description provided for @dashboardParentTip.
  ///
  /// In fr, this message translates to:
  /// **'Conseil parent'**
  String get dashboardParentTip;

  /// No description provided for @dashboardTeddyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Peluche'**
  String get dashboardTeddyLabel;

  /// No description provided for @dashboardTeddySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Son ambiant : Fort'**
  String get dashboardTeddySubtitle;

  /// No description provided for @dashboardTeddyConnectionStatus.
  ///
  /// In fr, this message translates to:
  /// **'Son ambiant : {signal}'**
  String dashboardTeddyConnectionStatus(String signal);

  /// No description provided for @commonOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get commonOnline;

  /// No description provided for @commonOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get commonOffline;

  /// No description provided for @dashboardSnapshotFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de la demande de capture.'**
  String get dashboardSnapshotFailed;

  /// No description provided for @dashboardTakeSnapshot.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une capture'**
  String get dashboardTakeSnapshot;

  /// No description provided for @alertsSnapshotSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande de capture envoyee a l appareil.'**
  String get alertsSnapshotSent;

  /// No description provided for @alertsSnapshotFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de la demande de capture.'**
  String get alertsSnapshotFailed;

  /// No description provided for @alertsRequestSnapshot.
  ///
  /// In fr, this message translates to:
  /// **'Demander une capture'**
  String get alertsRequestSnapshot;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @alertsLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des alertes...'**
  String get alertsLoading;

  /// No description provided for @alertsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get alertsTitle;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte pour le moment'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevrez des alertes instantanees quand votre bebe a besoin de vous.'**
  String get alertsEmptySubtitle;

  /// No description provided for @alertsFilterEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte pour ce filtre.'**
  String get alertsFilterEmpty;

  /// No description provided for @alertsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get alertsMarkAllRead;

  /// No description provided for @alertsNeedsAttention.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune alerte non lue} =1{1 alerte attend votre attention} other{{count} alertes attendent votre attention}}'**
  String alertsNeedsAttention(int count);

  /// No description provided for @alertsParentTip.
  ///
  /// In fr, this message translates to:
  /// **'Conseil parent'**
  String get alertsParentTip;

  /// No description provided for @alertsRecommendedActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions recommandees'**
  String get alertsRecommendedActions;

  /// No description provided for @alertsHide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get alertsHide;

  /// No description provided for @historyLoadingProfile.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du profil famille...'**
  String get historyLoadingProfile;

  /// No description provided for @historyLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de l historique bebe...'**
  String get historyLoading;

  /// No description provided for @historyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique de votre bebe'**
  String get historyTitle;

  /// No description provided for @historySubtitlePrefix.
  ///
  /// In fr, this message translates to:
  /// **'Activite et confort de'**
  String get historySubtitlePrefix;

  /// No description provided for @historyLoadMorePrefix.
  ///
  /// In fr, this message translates to:
  /// **'Charger'**
  String get historyLoadMorePrefix;

  /// No description provided for @historyLoadMoreSuffix.
  ///
  /// In fr, this message translates to:
  /// **'de plus'**
  String get historyLoadMoreSuffix;

  /// No description provided for @historyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activite enregistree'**
  String get historyEmpty;

  /// No description provided for @cameraRequestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande de capture envoyee a la peluche.'**
  String get cameraRequestSent;

  /// No description provided for @cameraRequestFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de la demande de capture.'**
  String get cameraRequestFailed;

  /// No description provided for @cameraLoading.
  ///
  /// In fr, this message translates to:
  /// **'Connexion aux snapshots camera...'**
  String get cameraLoading;

  /// No description provided for @cameraTitle.
  ///
  /// In fr, this message translates to:
  /// **'Camera de la peluche'**
  String get cameraTitle;

  /// No description provided for @cameraSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Flux de captures de la peluche'**
  String get cameraSubtitle;

  /// No description provided for @cameraLastSnapshot.
  ///
  /// In fr, this message translates to:
  /// **'Derniere capture'**
  String get cameraLastSnapshot;

  /// No description provided for @cameraTodayPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd hui'**
  String get cameraTodayPrefix;

  /// No description provided for @cameraRequestInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Demande en cours...'**
  String get cameraRequestInProgress;

  /// No description provided for @cameraRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Rafraichir la capture'**
  String get cameraRefresh;

  /// No description provided for @cameraRecent.
  ///
  /// In fr, this message translates to:
  /// **'Captures recentes'**
  String get cameraRecent;

  /// No description provided for @cameraEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune capture pour le moment. Demandez-en une pour commencer.'**
  String get cameraEmpty;

  /// No description provided for @cameraPrivacyBold.
  ///
  /// In fr, this message translates to:
  /// **'La camera s active uniquement a la demande'**
  String get cameraPrivacyBold;

  /// No description provided for @cameraPrivacySuffix.
  ///
  /// In fr, this message translates to:
  /// **' pour preserver la batterie et la vie privee.'**
  String get cameraPrivacySuffix;

  /// No description provided for @alertsFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get alertsFilterAll;

  /// No description provided for @alertsFilterCrying.
  ///
  /// In fr, this message translates to:
  /// **'Pleurs'**
  String get alertsFilterCrying;

  /// No description provided for @alertsFilterDanger.
  ///
  /// In fr, this message translates to:
  /// **'Danger'**
  String get alertsFilterDanger;

  /// No description provided for @alertsFilterConnection.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get alertsFilterConnection;

  /// No description provided for @alertsFilterSystem.
  ///
  /// In fr, this message translates to:
  /// **'Systeme'**
  String get alertsFilterSystem;

  /// No description provided for @alertsSectionUnread.
  ///
  /// In fr, this message translates to:
  /// **'NON LUES'**
  String get alertsSectionUnread;

  /// No description provided for @alertsSectionOlder.
  ///
  /// In fr, this message translates to:
  /// **'PLUS ANCIENNES'**
  String get alertsSectionOlder;

  /// No description provided for @alertsDetailWhen.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get alertsDetailWhen;

  /// No description provided for @alertsDetailCategory.
  ///
  /// In fr, this message translates to:
  /// **'Categorie'**
  String get alertsDetailCategory;

  /// No description provided for @alertsDetailDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get alertsDetailDescription;

  /// No description provided for @alertsDetailCode.
  ///
  /// In fr, this message translates to:
  /// **'Code alerte'**
  String get alertsDetailCode;

  /// No description provided for @alertsRiskHigh.
  ///
  /// In fr, this message translates to:
  /// **'Priorite elevee'**
  String get alertsRiskHigh;

  /// No description provided for @alertsRiskAttention.
  ///
  /// In fr, this message translates to:
  /// **'Attention requise'**
  String get alertsRiskAttention;

  /// No description provided for @alertsRiskInfo.
  ///
  /// In fr, this message translates to:
  /// **'Information'**
  String get alertsRiskInfo;

  /// No description provided for @historyFilterToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd hui'**
  String get historyFilterToday;

  /// No description provided for @historyFilterYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get historyFilterYesterday;

  /// No description provided for @historyFilterWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get historyFilterWeek;

  /// No description provided for @historyFilterMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get historyFilterMonth;

  /// No description provided for @historyParentInsights.
  ///
  /// In fr, this message translates to:
  /// **'Apercus parent'**
  String get historyParentInsights;

  /// No description provided for @historyVisualStats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques visuelles de l activite bebe'**
  String get historyVisualStats;

  /// No description provided for @historyStatusCalm.
  ///
  /// In fr, this message translates to:
  /// **'Calme'**
  String get historyStatusCalm;

  /// No description provided for @historyStatusCrying.
  ///
  /// In fr, this message translates to:
  /// **'Pleurs'**
  String get historyStatusCrying;

  /// No description provided for @historyStatusHighAlert.
  ///
  /// In fr, this message translates to:
  /// **'Alerte haute'**
  String get historyStatusHighAlert;

  /// No description provided for @historyRecentTrend.
  ///
  /// In fr, this message translates to:
  /// **'Tendance recente'**
  String get historyRecentTrend;

  /// No description provided for @historyDetailWhen.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get historyDetailWhen;

  /// No description provided for @historyDetailDetails.
  ///
  /// In fr, this message translates to:
  /// **'Details'**
  String get historyDetailDetails;

  /// No description provided for @historyDetailType.
  ///
  /// In fr, this message translates to:
  /// **'Type detection'**
  String get historyDetailType;

  /// No description provided for @historyRoomComfort.
  ///
  /// In fr, this message translates to:
  /// **'Confort de la chambre'**
  String get historyRoomComfort;

  /// No description provided for @historyLabelHighPriority.
  ///
  /// In fr, this message translates to:
  /// **'Priorite elevee'**
  String get historyLabelHighPriority;

  /// No description provided for @historyLabelAttention.
  ///
  /// In fr, this message translates to:
  /// **'Attention requise'**
  String get historyLabelAttention;

  /// No description provided for @historyLabelStable.
  ///
  /// In fr, this message translates to:
  /// **'Stable'**
  String get historyLabelStable;

  /// No description provided for @historyView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get historyView;

  /// No description provided for @pairingStepScan.
  ///
  /// In fr, this message translates to:
  /// **'Scan'**
  String get pairingStepScan;

  /// No description provided for @pairingStepDevice.
  ///
  /// In fr, this message translates to:
  /// **'Appareil'**
  String get pairingStepDevice;

  /// No description provided for @pairingStepWifi.
  ///
  /// In fr, this message translates to:
  /// **'WiFi'**
  String get pairingStepWifi;

  /// No description provided for @dashboardStatusCalm.
  ///
  /// In fr, this message translates to:
  /// **'Calme'**
  String get dashboardStatusCalm;

  /// No description provided for @dashboardStatusCryingDetected.
  ///
  /// In fr, this message translates to:
  /// **'Pleurs detectes'**
  String get dashboardStatusCryingDetected;

  /// No description provided for @dashboardLevelModerate.
  ///
  /// In fr, this message translates to:
  /// **'Modere'**
  String get dashboardLevelModerate;

  /// No description provided for @dashboardLevelHigh.
  ///
  /// In fr, this message translates to:
  /// **'Eleve'**
  String get dashboardLevelHigh;

  /// No description provided for @alertsGuidanceCryHigh.
  ///
  /// In fr, this message translates to:
  /// **'Votre bebe peut etre en detresse. Verifiez immediatement et apaisez-le.'**
  String get alertsGuidanceCryHigh;

  /// No description provided for @alertsGuidanceCryMild.
  ///
  /// In fr, this message translates to:
  /// **'Un episode de pleurs a ete detecte. Observez votre bebe et surveillez l evolution.'**
  String get alertsGuidanceCryMild;

  /// No description provided for @alertsGuidanceTempHot.
  ///
  /// In fr, this message translates to:
  /// **'La temperature de la chambre est elevee. Rafraichissez la piece et verifiez le confort.'**
  String get alertsGuidanceTempHot;

  /// No description provided for @alertsGuidanceTempCold.
  ///
  /// In fr, this message translates to:
  /// **'La temperature de la chambre est basse. Rechauffez la piece et couvrez votre bebe.'**
  String get alertsGuidanceTempCold;

  /// No description provided for @alertsGuidanceHumidity.
  ///
  /// In fr, this message translates to:
  /// **'L humidite est hors plage de confort. Ajustez la ventilation ou l humidification.'**
  String get alertsGuidanceHumidity;

  /// No description provided for @alertsGuidanceGas.
  ///
  /// In fr, this message translates to:
  /// **'Risque sur la qualite de l air detecte. Aerez immediatement et verifiez la securite.'**
  String get alertsGuidanceGas;

  /// No description provided for @alertsGuidanceDefault.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez verifier cette alerte et confirmer que votre bebe et la chambre sont en securite.'**
  String get alertsGuidanceDefault;

  /// No description provided for @alertsActionCry1.
  ///
  /// In fr, this message translates to:
  /// **'Allez verifier votre bebe physiquement.'**
  String get alertsActionCry1;

  /// No description provided for @alertsActionCry2.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez le mode apaisement (berceuse/vibration) si besoin.'**
  String get alertsActionCry2;

  /// No description provided for @alertsActionCry3.
  ///
  /// In fr, this message translates to:
  /// **'Demandez une capture pour verifier l etat actuel.'**
  String get alertsActionCry3;

  /// No description provided for @alertsActionEnv1.
  ///
  /// In fr, this message translates to:
  /// **'Ajustez l environnement de la chambre (clim/chauffage/humidificateur).'**
  String get alertsActionEnv1;

  /// No description provided for @alertsActionEnv2.
  ///
  /// In fr, this message translates to:
  /// **'Verifiez a nouveau les vetements et le confort du bebe.'**
  String get alertsActionEnv2;

  /// No description provided for @alertsActionEnv3.
  ///
  /// In fr, this message translates to:
  /// **'Surveillez les prochaines mesures dans Historique.'**
  String get alertsActionEnv3;

  /// No description provided for @alertsActionGas1.
  ///
  /// In fr, this message translates to:
  /// **'Aerez la chambre immediatement.'**
  String get alertsActionGas1;

  /// No description provided for @alertsActionGas2.
  ///
  /// In fr, this message translates to:
  /// **'Deplacez le bebe vers un endroit plus sur si necessaire.'**
  String get alertsActionGas2;

  /// No description provided for @alertsActionGas3.
  ///
  /// In fr, this message translates to:
  /// **'Inspectez une eventuelle source de gaz/fumee.'**
  String get alertsActionGas3;

  /// No description provided for @alertsActionDefault1.
  ///
  /// In fr, this message translates to:
  /// **'Consultez attentivement les details de l alerte.'**
  String get alertsActionDefault1;

  /// No description provided for @alertsActionDefault2.
  ///
  /// In fr, this message translates to:
  /// **'Verifiez les dernieres mesures du dashboard.'**
  String get alertsActionDefault2;

  /// No description provided for @alertsActionDefault3.
  ///
  /// In fr, this message translates to:
  /// **'Continuez la surveillance pour detecter une recurrence.'**
  String get alertsActionDefault3;

  /// No description provided for @historyGuidanceHigh.
  ///
  /// In fr, this message translates to:
  /// **'Verifiez votre bebe maintenant et le confort de la chambre.'**
  String get historyGuidanceHigh;

  /// No description provided for @historyGuidanceAttention.
  ///
  /// In fr, this message translates to:
  /// **'Observez votre bebe et surveillez si les pleurs continuent.'**
  String get historyGuidanceAttention;

  /// No description provided for @historyGuidanceStable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune action urgente. Continuez la surveillance normale.'**
  String get historyGuidanceStable;

  /// No description provided for @historyTempUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Temperature indisponible'**
  String get historyTempUnavailable;

  /// No description provided for @historyTempCold.
  ///
  /// In fr, this message translates to:
  /// **'La chambre peut etre trop froide'**
  String get historyTempCold;

  /// No description provided for @historyTempHot.
  ///
  /// In fr, this message translates to:
  /// **'La chambre peut etre trop chaude'**
  String get historyTempHot;

  /// No description provided for @historyTempOk.
  ///
  /// In fr, this message translates to:
  /// **'La temperature de la chambre est confortable'**
  String get historyTempOk;

  /// No description provided for @historyHumidityUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Humidite indisponible'**
  String get historyHumidityUnavailable;

  /// No description provided for @historyHumidityDry.
  ///
  /// In fr, this message translates to:
  /// **'L air peut etre trop sec'**
  String get historyHumidityDry;

  /// No description provided for @historyHumidityHumid.
  ///
  /// In fr, this message translates to:
  /// **'L air peut etre trop humide'**
  String get historyHumidityHumid;

  /// No description provided for @historyHumidityOk.
  ///
  /// In fr, this message translates to:
  /// **'L humidite est dans une plage saine'**
  String get historyHumidityOk;

  /// Brand name first half — do not translate.
  ///
  /// In fr, this message translates to:
  /// **'Safe'**
  String get splashBrandSafe;

  /// Brand name second half — do not translate.
  ///
  /// In fr, this message translates to:
  /// **'Child'**
  String get splashBrandChild;

  /// No description provided for @splashTagline.
  ///
  /// In fr, this message translates to:
  /// **'Surveillance intelligente et rassurante'**
  String get splashTagline;

  /// No description provided for @commonOff.
  ///
  /// In fr, this message translates to:
  /// **'Desactive'**
  String get commonOff;

  /// No description provided for @commonSaveFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de l enregistrement.'**
  String get commonSaveFailed;

  /// No description provided for @teddyReactionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Reactions de la peluche'**
  String get teddyReactionsTitle;

  /// No description provided for @teddyLullabyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Berceuse'**
  String get teddyLullabyLabel;

  /// Lullaby title — kept original (cultural reference).
  ///
  /// In fr, this message translates to:
  /// **'Twinkle Twinkle'**
  String get lullabyTwinkle;

  /// No description provided for @lullabyBrahms.
  ///
  /// In fr, this message translates to:
  /// **'Berceuse de Brahms'**
  String get lullabyBrahms;

  /// Lullaby title — kept original (cultural reference).
  ///
  /// In fr, this message translates to:
  /// **'Hush Little Baby'**
  String get lullabyHushLittle;

  /// Lullaby title — kept original (cultural reference).
  ///
  /// In fr, this message translates to:
  /// **'Rock-a-bye Baby'**
  String get lullabyRockABye;

  /// No description provided for @teddyVibrationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mode de vibration'**
  String get teddyVibrationLabel;

  /// No description provided for @teddyVibrationGentle.
  ///
  /// In fr, this message translates to:
  /// **'Doux'**
  String get teddyVibrationGentle;

  /// No description provided for @teddyVibrationStrong.
  ///
  /// In fr, this message translates to:
  /// **'Fort'**
  String get teddyVibrationStrong;

  /// No description provided for @teddyLedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Lumiere (LED)'**
  String get teddyLedLabel;

  /// No description provided for @teddyLedSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Actionneur lumineux de la peluche'**
  String get teddyLedSubtitle;

  /// No description provided for @teddyLedAuto.
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get teddyLedAuto;

  /// No description provided for @teddyLedAlways.
  ///
  /// In fr, this message translates to:
  /// **'Toujours'**
  String get teddyLedAlways;

  /// No description provided for @dashboardGreetingMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get dashboardGreetingMorning;

  /// No description provided for @dashboardGreetingAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'Bon apres-midi'**
  String get dashboardGreetingAfternoon;

  /// No description provided for @dashboardGreetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir'**
  String get dashboardGreetingEvening;

  /// No description provided for @commonFallbackParent.
  ///
  /// In fr, this message translates to:
  /// **'Parent'**
  String get commonFallbackParent;

  /// No description provided for @commonFallbackBaby.
  ///
  /// In fr, this message translates to:
  /// **'Bebe'**
  String get commonFallbackBaby;

  /// No description provided for @dashboardWatchingChild.
  ///
  /// In fr, this message translates to:
  /// **'Surveillance de {childName}'**
  String dashboardWatchingChild(String childName);

  /// No description provided for @dashboardAlertBannerCrying.
  ///
  /// In fr, this message translates to:
  /// **'{childName} — pleurs detectes'**
  String dashboardAlertBannerCrying(String childName);

  /// No description provided for @dashboardAllWell.
  ///
  /// In fr, this message translates to:
  /// **'TOUT VA BIEN'**
  String get dashboardAllWell;

  /// No description provided for @dashboardCalmDescription.
  ///
  /// In fr, this message translates to:
  /// **'Votre bebe semble confortable. Aucune alerte critique recente.'**
  String get dashboardCalmDescription;

  /// No description provided for @dashboardAlertDescription.
  ///
  /// In fr, this message translates to:
  /// **'Verifiez votre bebe ou ouvrez les details.'**
  String get dashboardAlertDescription;

  /// No description provided for @dashboardSoundLabel.
  ///
  /// In fr, this message translates to:
  /// **'SON'**
  String get dashboardSoundLabel;

  /// No description provided for @dashboardLastCryLabel.
  ///
  /// In fr, this message translates to:
  /// **'DERNIERS PLEURS'**
  String get dashboardLastCryLabel;

  /// No description provided for @dashboardDurationPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Duree : {value}'**
  String dashboardDurationPrefix(String value);

  /// No description provided for @commonJustNow.
  ///
  /// In fr, this message translates to:
  /// **'A l instant'**
  String get commonJustNow;

  /// No description provided for @commonAgoMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Il y a 1 min} other{Il y a {n} min}}'**
  String commonAgoMinutes(int n);

  /// No description provided for @commonAgoHours.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Il y a 1 h} other{Il y a {n} h}}'**
  String commonAgoHours(int n);

  /// No description provided for @commonAgoDays.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Il y a 1 j} other{Il y a {n} j}}'**
  String commonAgoDays(int n);

  /// No description provided for @dashboardEnvTemp.
  ///
  /// In fr, this message translates to:
  /// **'Temp'**
  String get dashboardEnvTemp;

  /// No description provided for @dashboardEnvHumidity.
  ///
  /// In fr, this message translates to:
  /// **'Humidite'**
  String get dashboardEnvHumidity;

  /// No description provided for @dashboardEnvAir.
  ///
  /// In fr, this message translates to:
  /// **'Air'**
  String get dashboardEnvAir;

  /// No description provided for @dashboardEnvLight.
  ///
  /// In fr, this message translates to:
  /// **'Lumiere'**
  String get dashboardEnvLight;

  /// No description provided for @dashboardLightLow.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get dashboardLightLow;

  /// No description provided for @dashboardLightHigh.
  ///
  /// In fr, this message translates to:
  /// **'Forte'**
  String get dashboardLightHigh;

  /// No description provided for @dashboardTipTooHot.
  ///
  /// In fr, this message translates to:
  /// **'La chambre semble chaude. Visez 20-24 °C.'**
  String get dashboardTipTooHot;

  /// No description provided for @dashboardTipTooCold.
  ///
  /// In fr, this message translates to:
  /// **'La chambre semble froide. Ajoutez une couche legere.'**
  String get dashboardTipTooCold;

  /// No description provided for @dashboardTipHumidHigh.
  ///
  /// In fr, this message translates to:
  /// **'Humidite elevee. Aerez la chambre si possible.'**
  String get dashboardTipHumidHigh;

  /// No description provided for @dashboardTipHumidLow.
  ///
  /// In fr, this message translates to:
  /// **'Humidite basse. Pensez a un humidificateur.'**
  String get dashboardTipHumidLow;

  /// No description provided for @dashboardTipAirPoor.
  ///
  /// In fr, this message translates to:
  /// **'Qualite de l air reduite. Verifiez la ventilation.'**
  String get dashboardTipAirPoor;

  /// No description provided for @dashboardTipAllGood.
  ///
  /// In fr, this message translates to:
  /// **'L environnement semble confortable pour votre bebe.'**
  String get dashboardTipAllGood;

  /// No description provided for @signalStrong.
  ///
  /// In fr, this message translates to:
  /// **'Fort'**
  String get signalStrong;

  /// No description provided for @signalMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get signalMedium;

  /// No description provided for @signalWeak.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get signalWeak;

  /// No description provided for @liveNow.
  ///
  /// In fr, this message translates to:
  /// **'A l\'instant'**
  String get liveNow;

  /// No description provided for @liveSecondsAgo.
  ///
  /// In fr, this message translates to:
  /// **'Mis a jour il y a {n}s'**
  String liveSecondsAgo(int n);

  /// No description provided for @liveMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {n} min'**
  String liveMinutesAgo(int n);

  /// No description provided for @liveRefreshing.
  ///
  /// In fr, this message translates to:
  /// **'Actualisation...'**
  String get liveRefreshing;

  /// No description provided for @dashboardLiveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Direct · {timeAgo}'**
  String dashboardLiveLabel(String timeAgo);

  /// No description provided for @dashboardLiveJustNow.
  ///
  /// In fr, this message translates to:
  /// **'Direct · Mis a jour a l instant'**
  String get dashboardLiveJustNow;

  /// No description provided for @dashboardLiveUpdatedAgo.
  ///
  /// In fr, this message translates to:
  /// **'Direct · Mis a jour {timeAgo}'**
  String dashboardLiveUpdatedAgo(String timeAgo);

  /// No description provided for @alertModalTitle.
  ///
  /// In fr, this message translates to:
  /// **'{childName} pleure !'**
  String alertModalTitle(String childName);

  /// No description provided for @alertModalSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{minutes, plural, =1{Pleurs intenses detectes depuis 1 minute} other{Pleurs intenses detectes depuis {minutes} minutes}}'**
  String alertModalSubtitle(int minutes);

  /// No description provided for @alertModalOpenCamera.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la camera'**
  String get alertModalOpenCamera;

  /// No description provided for @alertModalPlayLullaby.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la berceuse'**
  String get alertModalPlayLullaby;

  /// No description provided for @alertModalImComing.
  ///
  /// In fr, this message translates to:
  /// **'J arrive'**
  String get alertModalImComing;

  /// No description provided for @commonDismiss.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get commonDismiss;

  /// No description provided for @historySummaryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activite enregistree'**
  String get historySummaryEmpty;

  /// No description provided for @historySummaryStats.
  ///
  /// In fr, this message translates to:
  /// **'{episodes, plural, =0{Aucun episode de pleurs · Plus long : {longest} · {ratio}% calme} =1{1 episode de pleurs · Plus long : {longest} · {ratio}% calme} other{{episodes} episodes de pleurs · Plus long : {longest} · {ratio}% calme}}'**
  String historySummaryStats(int episodes, String longest, int ratio);

  /// No description provided for @historyEmptyCta.
  ///
  /// In fr, this message translates to:
  /// **'Voir le tableau de bord'**
  String get historyEmptyCta;

  /// No description provided for @alertsAiConfidence.
  ///
  /// In fr, this message translates to:
  /// **'Confiance IA : {confidence}%'**
  String alertsAiConfidence(int confidence);

  /// No description provided for @alertsPlushReaction.
  ///
  /// In fr, this message translates to:
  /// **'Reaction peluche : {reaction}'**
  String alertsPlushReaction(String reaction);

  /// No description provided for @alertsViewSnapshot.
  ///
  /// In fr, this message translates to:
  /// **'Voir la capture'**
  String get alertsViewSnapshot;

  /// No description provided for @alertsEmptyCta.
  ///
  /// In fr, this message translates to:
  /// **'Voir le tableau de bord'**
  String get alertsEmptyCta;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @settingsSectionPlushReactions.
  ///
  /// In fr, this message translates to:
  /// **'REACTIONS DE LA PELUCHE'**
  String get settingsSectionPlushReactions;

  /// No description provided for @settingsSectionAlertThresholds.
  ///
  /// In fr, this message translates to:
  /// **'SEUILS D ALERTE'**
  String get settingsSectionAlertThresholds;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In fr, this message translates to:
  /// **'NOTIFICATIONS'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionParentRoutine.
  ///
  /// In fr, this message translates to:
  /// **'ROUTINE PARENT'**
  String get settingsSectionParentRoutine;

  /// No description provided for @settingsSectionDevice.
  ///
  /// In fr, this message translates to:
  /// **'APPAREIL'**
  String get settingsSectionDevice;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In fr, this message translates to:
  /// **'COMPTE'**
  String get settingsSectionAccount;

  /// No description provided for @settingsLullabyOnCrying.
  ///
  /// In fr, this message translates to:
  /// **'Berceuse sur pleurs'**
  String get settingsLullabyOnCrying;

  /// No description provided for @settingsVibrationOnCrying.
  ///
  /// In fr, this message translates to:
  /// **'Vibration sur pleurs'**
  String get settingsVibrationOnCrying;

  /// No description provided for @settingsLedBreathing.
  ///
  /// In fr, this message translates to:
  /// **'Lumiere LED respirante'**
  String get settingsLedBreathing;

  /// No description provided for @settingsChooseLullaby.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la berceuse'**
  String get settingsChooseLullaby;

  /// No description provided for @settingsLullabySoon.
  ///
  /// In fr, this message translates to:
  /// **'La selection personnalisee de berceuse arrive bientot.'**
  String get settingsLullabySoon;

  /// No description provided for @settingsCrySensitivity.
  ///
  /// In fr, this message translates to:
  /// **'Sensibilite pleurs'**
  String get settingsCrySensitivity;

  /// No description provided for @settingsSensitivityLow.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get settingsSensitivityLow;

  /// No description provided for @settingsSensitivityMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get settingsSensitivityMedium;

  /// No description provided for @settingsSensitivityHigh.
  ///
  /// In fr, this message translates to:
  /// **'Elevee'**
  String get settingsSensitivityHigh;

  /// No description provided for @settingsAlertAfter.
  ///
  /// In fr, this message translates to:
  /// **'Alerter apres'**
  String get settingsAlertAfter;

  /// No description provided for @settingsMinutesShort.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String settingsMinutesShort(int minutes);

  /// No description provided for @settingsPushNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications push'**
  String get settingsPushNotifications;

  /// No description provided for @settingsSoundAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes sonores'**
  String get settingsSoundAlerts;

  /// No description provided for @settingsVibrationAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes vibration'**
  String get settingsVibrationAlerts;

  /// No description provided for @settingsActivateNightMode.
  ///
  /// In fr, this message translates to:
  /// **'Activer mode nuit'**
  String get settingsActivateNightMode;

  /// No description provided for @settingsActivateDayMode.
  ///
  /// In fr, this message translates to:
  /// **'Activer mode jour'**
  String get settingsActivateDayMode;

  /// No description provided for @settingsNightModeApplied.
  ///
  /// In fr, this message translates to:
  /// **'Mode nuit active'**
  String get settingsNightModeApplied;

  /// No description provided for @settingsDayModeApplied.
  ///
  /// In fr, this message translates to:
  /// **'Mode jour active'**
  String get settingsDayModeApplied;

  /// No description provided for @settingsPlushConnection.
  ///
  /// In fr, this message translates to:
  /// **'Connexion peluche'**
  String get settingsPlushConnection;

  /// No description provided for @settingsConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecte'**
  String get settingsConnected;

  /// No description provided for @settingsDiagSoon.
  ///
  /// In fr, this message translates to:
  /// **'Le panneau de diagnostic arrive bientot.'**
  String get settingsDiagSoon;

  /// No description provided for @settingsWifiNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Reseau Wi-Fi'**
  String get settingsWifiNetwork;

  /// No description provided for @settingsFirmwareVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version firmware'**
  String get settingsFirmwareVersion;

  /// No description provided for @settingsBleRePair.
  ///
  /// In fr, this message translates to:
  /// **'Re-appairer la peluche via BLE'**
  String get settingsBleRePair;

  /// No description provided for @settingsChangePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get settingsChangePassword;

  /// No description provided for @settingsPrivacyData.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialite et donnees'**
  String get settingsPrivacyData;

  /// No description provided for @settingsLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se deconnecter'**
  String get settingsLogout;

  /// No description provided for @settingsWatching.
  ///
  /// In fr, this message translates to:
  /// **'Surveillance : {babyName}'**
  String settingsWatching(String babyName);

  /// No description provided for @settingsEditProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier profil'**
  String get settingsEditProfile;

  /// No description provided for @settingsPasswordUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe mis a jour avec succes.'**
  String get settingsPasswordUpdated;

  /// No description provided for @settingsPasswordChangeFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec du changement du mot de passe. Reessayez.'**
  String get settingsPasswordChangeFailed;

  /// No description provided for @settingsCurrentPasswordIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe actuel est incorrect.'**
  String get settingsCurrentPasswordIncorrect;

  /// No description provided for @settingsPasswordDifferentRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau mot de passe doit etre different.'**
  String get settingsPasswordDifferentRequired;

  /// No description provided for @settingsGenericErrorRetry.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Reessayez.'**
  String get settingsGenericErrorRetry;

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get settingsNewPassword;

  /// No description provided for @settingsConfirmNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le nouveau mot de passe'**
  String get settingsConfirmNewPassword;

  /// No description provided for @settingsEnterCurrentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe actuel'**
  String get settingsEnterCurrentPassword;

  /// No description provided for @settingsEnterNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un nouveau mot de passe'**
  String get settingsEnterNewPassword;

  /// No description provided for @settingsRepeatNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Repetez le nouveau mot de passe'**
  String get settingsRepeatNewPassword;

  /// No description provided for @settingsPasswordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get settingsPasswordsMismatch;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialite et donnees'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'SafeChild stocke les donnees de surveillance dans votre projet Firebase. Les captures sont demandees a la demande pour preserver la vie privee.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsLogoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se deconnecter'**
  String get settingsLogoutConfirmTitle;

  /// No description provided for @settingsLogoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vraiment vous deconnecter ?'**
  String get settingsLogoutConfirmBody;

  /// No description provided for @settingsLogoutFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de la deconnexion'**
  String get settingsLogoutFailed;

  /// No description provided for @settingsEditProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get settingsEditProfileTitle;

  /// No description provided for @settingsFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get settingsFullName;

  /// No description provided for @settingsChildName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l enfant'**
  String get settingsChildName;

  /// No description provided for @settingsProfileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis a jour'**
  String get settingsProfileUpdated;

  /// No description provided for @settingsProfileUpdateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec de mise a jour du profil'**
  String get settingsProfileUpdateFailed;

  /// No description provided for @settingsWifiTitle.
  ///
  /// In fr, this message translates to:
  /// **'Reseau Wi-Fi'**
  String get settingsWifiTitle;

  /// No description provided for @settingsWifiOnlyBody.
  ///
  /// In fr, this message translates to:
  /// **'L application fonctionne uniquement lorsque vous etes connecte a ce reseau.'**
  String get settingsWifiOnlyBody;

  /// No description provided for @settingsWifiSsidLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du reseau (SSID)'**
  String get settingsWifiSsidLabel;

  /// No description provided for @settingsWifiSaved.
  ///
  /// In fr, this message translates to:
  /// **'Wi-Fi defini sur \"{ssid}\". Connectez-vous pour utiliser l application.'**
  String settingsWifiSaved(String ssid);

  /// No description provided for @settingsWifiSaveFailed.
  ///
  /// In fr, this message translates to:
  /// **'Echec d enregistrement du reseau Wi-Fi'**
  String get settingsWifiSaveFailed;

  /// No description provided for @settingsAppVersion.
  ///
  /// In fr, this message translates to:
  /// **'SafeChild v1.0.0 · Made with love'**
  String get settingsAppVersion;

  /// No description provided for @pairingBeforeStartSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Assurez-vous que tout est pret. Ensuite, nous activerons le Bluetooth et trouverons votre appareil.'**
  String get pairingBeforeStartSubtitle;

  /// No description provided for @pairingChecklistPowerOn.
  ///
  /// In fr, this message translates to:
  /// **'Allumez votre peluche SafeChild (bouton power).'**
  String get pairingChecklistPowerOn;

  /// No description provided for @pairingChecklistBtNext.
  ///
  /// In fr, this message translates to:
  /// **'Nous activerons le Bluetooth au prochain ecran.'**
  String get pairingChecklistBtNext;

  /// No description provided for @pairingChecklistStayClose.
  ///
  /// In fr, this message translates to:
  /// **'Restez proche de votre appareil pour une connexion fiable.'**
  String get pairingChecklistStayClose;

  /// No description provided for @pairingDevice.
  ///
  /// In fr, this message translates to:
  /// **'Appareil'**
  String get pairingDevice;

  /// No description provided for @pairingIntroStep1.
  ///
  /// In fr, this message translates to:
  /// **'Creez votre compte (email, nom parent, nom enfant).'**
  String get pairingIntroStep1;

  /// No description provided for @pairingIntroStep2.
  ///
  /// In fr, this message translates to:
  /// **'Allumez votre peluche SafeChild (bouton power).'**
  String get pairingIntroStep2;

  /// No description provided for @pairingIntroStep2Hint.
  ///
  /// In fr, this message translates to:
  /// **'Assurez-vous que la peluche est chargee et visible.'**
  String get pairingIntroStep2Hint;

  /// No description provided for @pairingIntroStep3.
  ///
  /// In fr, this message translates to:
  /// **'Activez le Bluetooth sur votre telephone.'**
  String get pairingIntroStep3;

  /// No description provided for @pairingIntroStep3Hint.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous guidons a l ecran suivant.'**
  String get pairingIntroStep3Hint;

  /// No description provided for @pairingIntroStep4.
  ///
  /// In fr, this message translates to:
  /// **'Selectionnez votre appareil dans la liste.'**
  String get pairingIntroStep4;

  /// No description provided for @pairingIntroStep4Hint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre peluche ou votre PC pour un test.'**
  String get pairingIntroStep4Hint;

  /// No description provided for @pairingIntroStep5.
  ///
  /// In fr, this message translates to:
  /// **'Connectez la peluche a votre reseau Wi-Fi.'**
  String get pairingIntroStep5;

  /// No description provided for @pairingIntroStep5Hint.
  ///
  /// In fr, this message translates to:
  /// **'Selectionnez votre reseau domicile et entrez le mot de passe.'**
  String get pairingIntroStep5Hint;

  /// No description provided for @pairingIntroStep6.
  ///
  /// In fr, this message translates to:
  /// **'Termine ! Votre peluche est prete.'**
  String get pairingIntroStep6;

  /// No description provided for @pairingIntroStep6Hint.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez commencer la surveillance depuis l application.'**
  String get pairingIntroStep6Hint;

  /// No description provided for @pairingStepOfTotal.
  ///
  /// In fr, this message translates to:
  /// **'Etape {step} sur {total}'**
  String pairingStepOfTotal(int step, int total);

  /// No description provided for @pairingBluetoothNeededSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le Bluetooth est necessaire pour trouver votre appareil SafeChild ou tester avec votre PC.'**
  String get pairingBluetoothNeededSubtitle;

  /// No description provided for @pairingBleWrongPlaceBanner.
  ///
  /// In fr, this message translates to:
  /// **'IMPORTANT — Si vous cherchez SafeChild dans Parametres du telephone puis Bluetooth puis Appareils disponibles : vous ne le verrez JAMAIS (ce n est pas du Bluetooth classique). Restez dans l app SafeChild sur CETTE page et touchez Scanner a nouveau (Bluetooth + localisation actives).'**
  String get pairingBleWrongPlaceBanner;

  /// No description provided for @pairingPcPairHint.
  ///
  /// In fr, this message translates to:
  /// **'Le SafeChild utilise le Bluetooth basse consommation (BLE) : il n apparait en general pas dans les reglages Android sous Appareils disponibles. Utilisez uniquement Scanner a nouveau ici (Bluetooth + localisation actives).'**
  String get pairingPcPairHint;

  /// No description provided for @pairingAllDetectedHint.
  ///
  /// In fr, this message translates to:
  /// **'Appareils BLE vus par cette etape (pas la liste des reglages systeme).'**
  String get pairingAllDetectedHint;

  /// No description provided for @pairingNoDeviceDetectedHint.
  ///
  /// In fr, this message translates to:
  /// **'Activez Bluetooth et localisation puis Scanner. La carte doit clignoter (1er demarrage). Si deja appairée, elle n emet plus le BLE : moniteur serie 115200, tapez clear pairing puis Entree — ou Arduino : Effacer la flash a la compilation.'**
  String get pairingNoDeviceDetectedHint;

  /// No description provided for @pairingSignalStrong.
  ///
  /// In fr, this message translates to:
  /// **'Signal fort'**
  String get pairingSignalStrong;

  /// No description provided for @pairingSignalGood.
  ///
  /// In fr, this message translates to:
  /// **'Signal moyen'**
  String get pairingSignalGood;

  /// No description provided for @pairingSignalWeak.
  ///
  /// In fr, this message translates to:
  /// **'Signal faible'**
  String get pairingSignalWeak;

  /// No description provided for @pairingForTestLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pour test (sans appareil reel)'**
  String get pairingForTestLabel;

  /// No description provided for @pairingDemoHint.
  ///
  /// In fr, this message translates to:
  /// **'Demo — continuer le test du flux'**
  String get pairingDemoHint;

  /// No description provided for @pairingWifiSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre peluche a besoin d acces internet. Selectionnez un reseau dans la liste.'**
  String get pairingWifiSubtitle;

  /// No description provided for @pairingWifiGpsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Sur Android, le scan Wi-Fi exige la localisation (GPS). Activez-la puis relancez le scan.'**
  String get pairingWifiGpsRequired;

  /// No description provided for @pairingWifiScanHint.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur Scanner pour trouver les reseaux Wi-Fi proches. Si rien n apparait, activez le GPS et rescanez.'**
  String get pairingWifiScanHint;

  /// No description provided for @pairingWifiSignalDbm.
  ///
  /// In fr, this message translates to:
  /// **'Signal : {level} dBm'**
  String pairingWifiSignalDbm(int level);

  /// No description provided for @pairingHiddenNetwork.
  ///
  /// In fr, this message translates to:
  /// **'(masque)'**
  String get pairingHiddenNetwork;

  /// No description provided for @successStep6Of6.
  ///
  /// In fr, this message translates to:
  /// **'Etape 6 sur 6'**
  String get successStep6Of6;

  /// No description provided for @successLaunchingApp.
  ///
  /// In fr, this message translates to:
  /// **'Lancement de l application'**
  String get successLaunchingApp;

  /// No description provided for @successReadyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre peluche est prete ! 🧸🎉'**
  String get successReadyTitle;

  /// No description provided for @successReadySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'SafeChild est connecte et pret a vous aider'**
  String get successReadySubtitle;

  /// No description provided for @successConfigDoneSnack.
  ///
  /// In fr, this message translates to:
  /// **'Configuration terminee. Bienvenue !'**
  String get successConfigDoneSnack;

  /// No description provided for @successLetsGo.
  ///
  /// In fr, this message translates to:
  /// **'Allons-y !'**
  String get successLetsGo;

  /// No description provided for @wifiGateChecking.
  ///
  /// In fr, this message translates to:
  /// **'Verification du reseau...'**
  String get wifiGateChecking;

  /// No description provided for @wifiGateConnectWifiTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous a un reseau Wi-Fi'**
  String get wifiGateConnectWifiTitle;

  /// No description provided for @wifiGateConnectWifiBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette application fonctionne uniquement en Wi-Fi. Connectez-vous dans les parametres de votre appareil.'**
  String get wifiGateConnectWifiBody;

  /// No description provided for @wifiGateWrongWifiTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mauvais reseau Wi-Fi'**
  String get wifiGateWrongWifiTitle;

  /// No description provided for @wifiGateWrongWifiBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette application fonctionne uniquement sur le Wi-Fi selectionne dans Parametres.'**
  String get wifiGateWrongWifiBody;

  /// No description provided for @wifiGateAllowedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Autorise (depuis Parametres) :'**
  String get wifiGateAllowedLabel;

  /// No description provided for @wifiGateCurrentLabel.
  ///
  /// In fr, this message translates to:
  /// **'Actuel :'**
  String get wifiGateCurrentLabel;

  /// No description provided for @wifiGateRecheck.
  ///
  /// In fr, this message translates to:
  /// **'Verifier a nouveau'**
  String get wifiGateRecheck;

  /// No description provided for @wifiGateOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les parametres'**
  String get wifiGateOpenSettings;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

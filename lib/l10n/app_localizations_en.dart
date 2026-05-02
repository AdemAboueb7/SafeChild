// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SafeChild';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHistory => 'History';

  @override
  String get tabAlerts => 'Alerts';

  @override
  String get tabSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint => 'Choose application language';

  @override
  String get langFr => 'French';

  @override
  String get langEn => 'English';

  @override
  String get langAr => 'Arabic';

  @override
  String get splashStart => 'Start';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to monitor your baby';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginSignIn => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginNewUser => 'New to SafeChild?';

  @override
  String get loginCreateSetup => 'Create account and set up device';

  @override
  String get loginCreateSetupHint =>
      'Create your account, then pair your plush toy and connect Wi-Fi in a single flow.';

  @override
  String get loginEmailHint => 'sarah@example.com';

  @override
  String get loginPasswordHint => '••••••••';

  @override
  String get loginOr => 'or';

  @override
  String get loginWelcomeBackSnack => 'Welcome back!';

  @override
  String get loginForgotDialogTitle => 'Forgot your password?';

  @override
  String get loginForgotDialogSend => 'Send link';

  @override
  String get loginForgotDialogSuccess => 'Reset link sent. Check your inbox.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get errorRequired => 'Required field';

  @override
  String get errorInvalidEmail => 'Invalid email address';

  @override
  String get errorPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get errorAuthWrongCredentials => 'Invalid email or password.';

  @override
  String get errorAuthUserDisabled => 'This account has been disabled.';

  @override
  String get errorAuthOpNotAllowed =>
      'Email/password sign-in is disabled in Firebase Authentication.';

  @override
  String get errorNetwork => 'Network error. Check your internet connection.';

  @override
  String get errorFirebaseNotConfigured =>
      'Firebase is not configured. Add a valid google-services.json and restart the app.';

  @override
  String get errorSignInGeneric => 'Sign-in failed. Please try again.';

  @override
  String get errorResetUserNotFound => 'No account found for this email.';

  @override
  String get errorResetOpNotAllowed =>
      'Password reset is not enabled in Firebase Authentication.';

  @override
  String get errorResetGeneric =>
      'Failed to send reset email. Please try again.';

  @override
  String get signupTitle => 'Create account';

  @override
  String get signupStep => 'Step 1 of 6';

  @override
  String get signupSectionAccount => 'Your account';

  @override
  String get signupFullName => 'Full name';

  @override
  String get signupConfirmPassword => 'Confirm password';

  @override
  String get signupBabyName => 'Baby name';

  @override
  String get signupPhone => 'Phone';

  @override
  String get signupCreate => 'Create account';

  @override
  String get signupHaveAccount => 'Already have an account?';

  @override
  String get signupAccountCreated =>
      'Account created! Set up your plush toy now.';

  @override
  String get signupHintFullName => 'e.g. Sarah Martin';

  @override
  String get signupHintEmail => 'sarah@example.com';

  @override
  String get signupHintPassword => 'At least 8 characters';

  @override
  String get signupHintConfirmPassword => 'Repeat your password';

  @override
  String get signupHintBabyName => 'e.g. Emma';

  @override
  String get signupHintPhone => 'e.g. +33 6 12 34 56 78';

  @override
  String get signupValidationEnterFullName => 'Please enter your full name';

  @override
  String get signupValidationEnterEmail => 'Please enter your email';

  @override
  String get signupValidationEmailInvalid => 'Please enter a valid email';

  @override
  String get signupValidationEnterPassword => 'Please enter a password';

  @override
  String get signupValidationConfirmPassword => 'Please confirm your password';

  @override
  String get signupValidationPasswordsMismatch => 'Passwords do not match';

  @override
  String get signupValidationEnterBabyName => 'Please enter your baby\'s name';

  @override
  String get signupValidationEnterPhone => 'Please enter your phone number';

  @override
  String get signupValidationPhoneInvalid =>
      'Please enter a valid phone number';

  @override
  String get signupErrorEmailAlreadyInUse =>
      'This email is already in use. Sign in or use another email.';

  @override
  String get signupErrorFailed => 'Sign-up failed. Please try again.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onbTitle1 => 'Peace of mind for parents';

  @override
  String get onbBody1 =>
      'SafeChild detects crying and helps you react quickly, even from another room.';

  @override
  String get onbTitle2 => 'Your plush toy keeps you connected';

  @override
  String get onbBody2 =>
      'The plush toy detects crying, sends alerts through Wi-Fi, and can soothe your baby.';

  @override
  String get onbTitle3 => 'Track comfort in real time';

  @override
  String get onbBody3 =>
      'Dashboard, History, Alerts, and Settings keep you informed about crying episodes and calm periods.';

  @override
  String get onbTitle4 => 'You stay in control';

  @override
  String get onbBody4 =>
      'You choose notifications, Wi-Fi network, and what SafeChild can do.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingFinish => 'Set up SafeChild';

  @override
  String get pairingIntroTitle => 'Pair your SafeChild';

  @override
  String get pairingIntroStart => 'Start pairing';

  @override
  String get pairingBeforeStart => 'Before you start';

  @override
  String get pairingContinue => 'Continue';

  @override
  String get pairingBluetoothTitle => 'Enable Bluetooth';

  @override
  String get pairingBtDialogContent =>
      'Enable Bluetooth in your device settings.';

  @override
  String get commonOk => 'OK';

  @override
  String get pairingOpenBtSettings => 'Open Bluetooth settings';

  @override
  String get pairingPcHintSnackbar =>
      'Pair your PC in system Bluetooth settings, then return here.';

  @override
  String get pairingOpenBtSettingsError => 'Unable to open Bluetooth settings';

  @override
  String get pairingScanWait => 'Please wait before scanning again';

  @override
  String get pairingScanError => 'Scan error';

  @override
  String get pairingScanFailed => 'Scan failed';

  @override
  String get pairingIntroSubtitleSignup =>
      'Account created. Pair your device and connect Wi-Fi to finish.';

  @override
  String get pairingIntroSubtitleDefault =>
      'Follow these steps to connect your device.';

  @override
  String get pairingStepsTitle => 'Account creation and pairing steps';

  @override
  String get pairingChecklistTitle => 'Checklist';

  @override
  String get pairingBtPermission => 'Allow Bluetooth permission';

  @override
  String get pairingBtEnabled => 'Bluetooth enabled';

  @override
  String get pairingBtDisabled => 'Bluetooth disabled';

  @override
  String get pairingBtEnabledHint => 'You can continue and search for devices.';

  @override
  String get pairingBtDisabledHint =>
      'Enable Bluetooth in settings to continue.';

  @override
  String get pairingSearchDevices => 'Search devices';

  @override
  String get pairingSelectDevice => 'Select a device';

  @override
  String get pairingScanningDevices => 'Scanning devices…';

  @override
  String get pairingDevicesDetected => 'Detected devices';

  @override
  String get pairingScanAgain => 'Scan again';

  @override
  String get pairingScanInProgress => 'Scanning...';

  @override
  String get pairingContinueSelectedDevice => 'Continue with selected device';

  @override
  String get pairingWifiConnectTitle => 'Wi-Fi connection';

  @override
  String get pairingNetworks => 'Networks';

  @override
  String get pairingScan => 'Scan';

  @override
  String get pairingEnableLocationForWifi =>
      'Enable location to see Wi-Fi networks';

  @override
  String get pairingOpenSettings => 'Open settings';

  @override
  String get pairingPassword => 'Password';

  @override
  String get pairingSelectNetworkFirst =>
      'Select a network from the list first.';

  @override
  String get pairingConnectPlush => 'Connect plush toy';

  @override
  String get commonBack => 'Back';

  @override
  String get dashboardSyncing => 'Syncing your baby monitor...';

  @override
  String get commonView => 'View';

  @override
  String get dashboardParentTip => 'Parent tip';

  @override
  String get dashboardTeddyLabel => 'Plush toy';

  @override
  String get dashboardTeddySubtitle => 'Ambient sound: Strong';

  @override
  String dashboardTeddyConnectionStatus(String signal) {
    return 'Ambient sound: $signal';
  }

  @override
  String get commonOnline => 'Online';

  @override
  String get commonOffline => 'Offline';

  @override
  String get dashboardSnapshotFailed => 'Snapshot request failed.';

  @override
  String get dashboardTakeSnapshot => 'Take a snapshot';

  @override
  String get alertsSnapshotSent => 'Snapshot request sent to device.';

  @override
  String get alertsSnapshotFailed => 'Snapshot request failed.';

  @override
  String get alertsRequestSnapshot => 'Request a snapshot';

  @override
  String get commonClose => 'Close';

  @override
  String get alertsLoading => 'Loading alerts...';

  @override
  String get alertsTitle => 'Notifications';

  @override
  String get alertsEmptyTitle => 'No alerts for now';

  @override
  String get alertsEmptySubtitle =>
      'You will get instant alerts when your baby needs you.';

  @override
  String get alertsFilterEmpty => 'No alerts for this filter.';

  @override
  String get alertsMarkAllRead => 'Mark all as read';

  @override
  String alertsNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts need your attention',
      one: '1 alert needs your attention',
      zero: 'No unread alerts',
    );
    return '$_temp0';
  }

  @override
  String get alertsParentTip => 'Parent tip';

  @override
  String get alertsRecommendedActions => 'Recommended actions';

  @override
  String get alertsHide => 'Hide';

  @override
  String get historyLoadingProfile => 'Loading family profile...';

  @override
  String get historyLoading => 'Loading baby history...';

  @override
  String get historyTitle => 'Your baby history';

  @override
  String get historySubtitlePrefix => 'Activity and comfort of';

  @override
  String get historyLoadMorePrefix => 'Load';

  @override
  String get historyLoadMoreSuffix => 'more';

  @override
  String get historyEmpty => 'No activity recorded';

  @override
  String get cameraRequestSent => 'Snapshot request sent to plush toy.';

  @override
  String get cameraRequestFailed => 'Snapshot request failed.';

  @override
  String get cameraLoading => 'Connecting to camera snapshots...';

  @override
  String get cameraTitle => 'Plush toy camera';

  @override
  String get cameraSubtitle => 'Snapshot feed from your plush toy';

  @override
  String get cameraLastSnapshot => 'Last snapshot';

  @override
  String get cameraTodayPrefix => 'Today';

  @override
  String get cameraRequestInProgress => 'Request in progress...';

  @override
  String get cameraRefresh => 'Refresh snapshot';

  @override
  String get cameraRecent => 'Recent snapshots';

  @override
  String get cameraEmpty => 'No snapshots yet. Request one to start.';

  @override
  String get cameraPrivacyBold => 'The camera activates only on demand';

  @override
  String get cameraPrivacySuffix => ' to preserve battery life and privacy.';

  @override
  String get alertsFilterAll => 'All';

  @override
  String get alertsFilterCrying => 'Crying';

  @override
  String get alertsFilterDanger => 'Danger';

  @override
  String get alertsFilterConnection => 'Connection';

  @override
  String get alertsFilterSystem => 'System';

  @override
  String get alertsSectionUnread => 'UNREAD';

  @override
  String get alertsSectionOlder => 'OLDER';

  @override
  String get alertsDetailWhen => 'When';

  @override
  String get alertsDetailCategory => 'Category';

  @override
  String get alertsDetailDescription => 'Description';

  @override
  String get alertsDetailCode => 'Alert code';

  @override
  String get alertsRiskHigh => 'High priority';

  @override
  String get alertsRiskAttention => 'Attention needed';

  @override
  String get alertsRiskInfo => 'Information';

  @override
  String get historyFilterToday => 'Today';

  @override
  String get historyFilterYesterday => 'Yesterday';

  @override
  String get historyFilterWeek => 'This week';

  @override
  String get historyFilterMonth => 'This month';

  @override
  String get historyParentInsights => 'Parent insights';

  @override
  String get historyVisualStats => 'Visual stats of baby activity';

  @override
  String get historyStatusCalm => 'Calm';

  @override
  String get historyStatusCrying => 'Crying';

  @override
  String get historyStatusHighAlert => 'High alert';

  @override
  String get historyRecentTrend => 'Recent trend';

  @override
  String get historyDetailWhen => 'When';

  @override
  String get historyDetailDetails => 'Details';

  @override
  String get historyDetailType => 'Detection type';

  @override
  String get historyRoomComfort => 'Room comfort';

  @override
  String get historyLabelHighPriority => 'High priority';

  @override
  String get historyLabelAttention => 'Attention needed';

  @override
  String get historyLabelStable => 'Stable';

  @override
  String get historyView => 'View';

  @override
  String get pairingStepScan => 'Scan';

  @override
  String get pairingStepDevice => 'Device';

  @override
  String get pairingStepWifi => 'WiFi';

  @override
  String get dashboardStatusCalm => 'Calm';

  @override
  String get dashboardStatusCryingDetected => 'Crying detected';

  @override
  String get dashboardLevelModerate => 'Moderate';

  @override
  String get dashboardLevelHigh => 'High';

  @override
  String get alertsGuidanceCryHigh =>
      'Your baby may be in distress. Check immediately and soothe them.';

  @override
  String get alertsGuidanceCryMild =>
      'A crying episode was detected. Observe your baby and monitor changes.';

  @override
  String get alertsGuidanceTempHot =>
      'Room temperature is high. Cool the room and check comfort.';

  @override
  String get alertsGuidanceTempCold =>
      'Room temperature is low. Warm the room and cover your baby.';

  @override
  String get alertsGuidanceHumidity =>
      'Humidity is outside comfort range. Adjust ventilation or humidification.';

  @override
  String get alertsGuidanceGas =>
      'Air quality risk detected. Ventilate immediately and verify safety.';

  @override
  String get alertsGuidanceDefault =>
      'Please check this alert and confirm your baby and room are safe.';

  @override
  String get alertsActionCry1 => 'Go check your baby physically.';

  @override
  String get alertsActionCry2 =>
      'Use soothing mode (lullaby/vibration) if needed.';

  @override
  String get alertsActionCry3 =>
      'Request a snapshot to check the current state.';

  @override
  String get alertsActionEnv1 =>
      'Adjust the room environment (AC/heating/humidifier).';

  @override
  String get alertsActionEnv2 => 'Check clothing and baby comfort again.';

  @override
  String get alertsActionEnv3 => 'Monitor upcoming measurements in History.';

  @override
  String get alertsActionGas1 => 'Ventilate the room immediately.';

  @override
  String get alertsActionGas2 => 'Move the baby to a safer place if needed.';

  @override
  String get alertsActionGas3 => 'Inspect possible gas/smoke source.';

  @override
  String get alertsActionDefault1 => 'Review alert details carefully.';

  @override
  String get alertsActionDefault2 => 'Check latest dashboard measurements.';

  @override
  String get alertsActionDefault3 => 'Keep monitoring for recurrence.';

  @override
  String get historyGuidanceHigh => 'Check your baby now and room comfort.';

  @override
  String get historyGuidanceAttention =>
      'Observe your baby and monitor if crying continues.';

  @override
  String get historyGuidanceStable =>
      'No urgent action needed. Continue normal monitoring.';

  @override
  String get historyTempUnavailable => 'Temperature unavailable';

  @override
  String get historyTempCold => 'Room may be too cold';

  @override
  String get historyTempHot => 'Room may be too hot';

  @override
  String get historyTempOk => 'Room temperature is comfortable';

  @override
  String get historyHumidityUnavailable => 'Humidity unavailable';

  @override
  String get historyHumidityDry => 'Air may be too dry';

  @override
  String get historyHumidityHumid => 'Air may be too humid';

  @override
  String get historyHumidityOk => 'Humidity is in a healthy range';

  @override
  String get splashBrandSafe => 'Safe';

  @override
  String get splashBrandChild => 'Child';

  @override
  String get splashTagline => 'Smart, reassuring monitoring';

  @override
  String get commonOff => 'Off';

  @override
  String get commonSaveFailed => 'Failed to save.';

  @override
  String get teddyReactionsTitle => 'Teddy Reactions';

  @override
  String get teddyLullabyLabel => 'Lullaby';

  @override
  String get lullabyTwinkle => 'Twinkle Twinkle';

  @override
  String get lullabyBrahms => 'Brahms Lullaby';

  @override
  String get lullabyHushLittle => 'Hush Little Baby';

  @override
  String get lullabyRockABye => 'Rock-a-bye Baby';

  @override
  String get teddyVibrationLabel => 'Vibration mode';

  @override
  String get teddyVibrationGentle => 'Gentle';

  @override
  String get teddyVibrationStrong => 'Strong';

  @override
  String get teddyLedLabel => 'Light (LED)';

  @override
  String get teddyLedSubtitle => 'Plush light actuator';

  @override
  String get teddyLedAuto => 'Auto';

  @override
  String get teddyLedAlways => 'Always';

  @override
  String get dashboardGreetingMorning => 'Good morning';

  @override
  String get dashboardGreetingAfternoon => 'Good afternoon';

  @override
  String get dashboardGreetingEvening => 'Good evening';

  @override
  String get commonFallbackParent => 'Parent';

  @override
  String get commonFallbackBaby => 'Baby';

  @override
  String dashboardWatchingChild(String childName) {
    return 'Watching $childName';
  }

  @override
  String dashboardAlertBannerCrying(String childName) {
    return '$childName — crying detected';
  }

  @override
  String get dashboardAllWell => 'ALL WELL';

  @override
  String get dashboardCalmDescription =>
      'Your baby seems comfortable. No recent critical alert.';

  @override
  String get dashboardAlertDescription =>
      'Check your baby or open the details.';

  @override
  String get dashboardSoundLabel => 'SOUND';

  @override
  String get dashboardLastCryLabel => 'LAST CRY';

  @override
  String dashboardDurationPrefix(String value) {
    return 'Duration: $value';
  }

  @override
  String get commonJustNow => 'Just now';

  @override
  String commonAgoMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String commonAgoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String commonAgoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get dashboardEnvTemp => 'Temp';

  @override
  String get dashboardEnvHumidity => 'Humidity';

  @override
  String get dashboardEnvAir => 'Air';

  @override
  String get dashboardEnvLight => 'Light';

  @override
  String get dashboardLightLow => 'Low';

  @override
  String get dashboardLightHigh => 'High';

  @override
  String get dashboardTipTooHot => 'The room feels warm. Aim for 20-24 °C.';

  @override
  String get dashboardTipTooCold => 'The room feels cool. Add a light layer.';

  @override
  String get dashboardTipHumidHigh =>
      'High humidity. Air the room if possible.';

  @override
  String get dashboardTipHumidLow => 'Low humidity. Consider a humidifier.';

  @override
  String get dashboardTipAirPoor => 'Poor air quality. Check the ventilation.';

  @override
  String get dashboardTipAllGood =>
      'The environment looks comfortable for your baby.';

  @override
  String get signalStrong => 'Strong';

  @override
  String get signalMedium => 'Medium';

  @override
  String get signalWeak => 'Weak';

  @override
  String get liveNow => 'Just now';

  @override
  String liveSecondsAgo(int n) {
    return 'Updated ${n}s ago';
  }

  @override
  String liveMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String get liveRefreshing => 'Refreshing...';

  @override
  String dashboardLiveLabel(String timeAgo) {
    return 'Live · $timeAgo';
  }

  @override
  String get dashboardLiveJustNow => 'Live · Updated just now';

  @override
  String dashboardLiveUpdatedAgo(String timeAgo) {
    return 'Live · Updated $timeAgo';
  }

  @override
  String alertModalTitle(String childName) {
    return '$childName is crying!';
  }

  @override
  String alertModalSubtitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Intense crying detected for $minutes minutes',
      one: 'Intense crying detected for 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get alertModalOpenCamera => 'Open the camera';

  @override
  String get alertModalPlayLullaby => 'Play a lullaby';

  @override
  String get alertModalImComing => 'On my way';

  @override
  String get commonDismiss => 'Dismiss';

  @override
  String get historySummaryEmpty => 'No activity recorded yet';

  @override
  String historySummaryStats(int episodes, String longest, int ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes crying episodes · Longest: $longest · $ratio% calm',
      one: '1 crying episode · Longest: $longest · $ratio% calm',
      zero: 'No crying episodes · Longest: $longest · $ratio% calm',
    );
    return '$_temp0';
  }

  @override
  String get historyEmptyCta => 'Open the dashboard';

  @override
  String alertsAiConfidence(int confidence) {
    return 'AI confidence: $confidence%';
  }

  @override
  String alertsPlushReaction(String reaction) {
    return 'Plush reaction: $reaction';
  }

  @override
  String get alertsViewSnapshot => 'View the snapshot';

  @override
  String get alertsEmptyCta => 'Open the dashboard';

  @override
  String get commonSave => 'Save';

  @override
  String get settingsSectionPlushReactions => 'PLUSH REACTIONS';

  @override
  String get settingsSectionAlertThresholds => 'ALERT THRESHOLDS';

  @override
  String get settingsSectionNotifications => 'NOTIFICATIONS';

  @override
  String get settingsSectionParentRoutine => 'PARENT ROUTINE';

  @override
  String get settingsSectionDevice => 'DEVICE';

  @override
  String get settingsSectionAccount => 'ACCOUNT';

  @override
  String get settingsLullabyOnCrying => 'Lullaby on crying';

  @override
  String get settingsVibrationOnCrying => 'Vibration on crying';

  @override
  String get settingsLedBreathing => 'Breathing LED light';

  @override
  String get settingsChooseLullaby => 'Choose lullaby';

  @override
  String get settingsLullabySoon =>
      'Custom lullaby selection will be available soon.';

  @override
  String get settingsCrySensitivity => 'Cry sensitivity';

  @override
  String get settingsSensitivityLow => 'Low';

  @override
  String get settingsSensitivityMedium => 'Medium';

  @override
  String get settingsSensitivityHigh => 'High';

  @override
  String get settingsAlertAfter => 'Alert after';

  @override
  String settingsMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsPushNotifications => 'Push notifications';

  @override
  String get settingsSoundAlerts => 'Sound alerts';

  @override
  String get settingsVibrationAlerts => 'Vibration alerts';

  @override
  String get settingsActivateNightMode => 'Activate night mode';

  @override
  String get settingsActivateDayMode => 'Activate day mode';

  @override
  String get settingsNightModeApplied => 'Night mode enabled';

  @override
  String get settingsDayModeApplied => 'Day mode enabled';

  @override
  String get settingsPlushConnection => 'Plush connection';

  @override
  String get settingsConnected => 'Connected';

  @override
  String get settingsDiagSoon => 'Diagnostics panel coming soon.';

  @override
  String get settingsWifiNetwork => 'Wi-Fi network';

  @override
  String get settingsFirmwareVersion => 'Firmware version';

  @override
  String get settingsBleRePair => 'Re-pair plush via BLE';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsPrivacyData => 'Privacy and data';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String settingsWatching(String babyName) {
    return 'Monitoring: $babyName';
  }

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsPasswordUpdated => 'Password updated successfully.';

  @override
  String get settingsPasswordChangeFailed =>
      'Password change failed. Try again.';

  @override
  String get settingsCurrentPasswordIncorrect =>
      'Current password is incorrect.';

  @override
  String get settingsPasswordDifferentRequired =>
      'New password must be different.';

  @override
  String get settingsGenericErrorRetry =>
      'Something went wrong. Please try again.';

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsConfirmNewPassword => 'Confirm new password';

  @override
  String get settingsEnterCurrentPassword => 'Enter your current password';

  @override
  String get settingsEnterNewPassword => 'Enter a new password';

  @override
  String get settingsRepeatNewPassword => 'Repeat new password';

  @override
  String get settingsPasswordsMismatch => 'Passwords do not match';

  @override
  String get settingsPrivacyTitle => 'Privacy and data';

  @override
  String get settingsPrivacyBody =>
      'SafeChild stores monitoring data in your Firebase project. Snapshots are requested on demand to preserve privacy.';

  @override
  String get settingsLogoutConfirmTitle => 'Sign out';

  @override
  String get settingsLogoutConfirmBody => 'Do you really want to sign out?';

  @override
  String get settingsLogoutFailed => 'Sign out failed';

  @override
  String get settingsEditProfileTitle => 'Edit profile';

  @override
  String get settingsFullName => 'Full name';

  @override
  String get settingsChildName => 'Child name';

  @override
  String get settingsProfileUpdated => 'Profile updated';

  @override
  String get settingsProfileUpdateFailed => 'Failed to update profile';

  @override
  String get settingsWifiTitle => 'Wi-Fi network';

  @override
  String get settingsWifiOnlyBody =>
      'The app works only when you are connected to this network.';

  @override
  String get settingsWifiSsidLabel => 'Network name (SSID)';

  @override
  String settingsWifiSaved(String ssid) {
    return 'Wi-Fi set to \"$ssid\". Connect to it to use the app.';
  }

  @override
  String get settingsWifiSaveFailed => 'Failed to save Wi-Fi network';

  @override
  String get settingsAppVersion => 'SafeChild v1.0.0 · Made with love';

  @override
  String get pairingBeforeStartSubtitle =>
      'Make sure everything is ready. Then we will enable Bluetooth and find your device.';

  @override
  String get pairingChecklistPowerOn =>
      'Turn on your SafeChild plush toy (power button).';

  @override
  String get pairingChecklistBtNext =>
      'We will enable Bluetooth on the next screen.';

  @override
  String get pairingChecklistStayClose =>
      'Stay close to your device for a reliable connection.';

  @override
  String get pairingDevice => 'Device';

  @override
  String get pairingIntroStep1 =>
      'Create your account (email, parent name, child name).';

  @override
  String get pairingIntroStep2 =>
      'Turn on your SafeChild plush toy (power button).';

  @override
  String get pairingIntroStep2Hint =>
      'Make sure the plush is charged and visible.';

  @override
  String get pairingIntroStep3 => 'Enable Bluetooth on your phone.';

  @override
  String get pairingIntroStep3Hint => 'We will guide you on the next screen.';

  @override
  String get pairingIntroStep4 => 'Select your device from the list.';

  @override
  String get pairingIntroStep4Hint =>
      'Choose your plush or your PC for testing.';

  @override
  String get pairingIntroStep5 => 'Connect the plush to your Wi-Fi network.';

  @override
  String get pairingIntroStep5Hint =>
      'Select your home network and enter the password.';

  @override
  String get pairingIntroStep6 => 'Done! Your plush is ready.';

  @override
  String get pairingIntroStep6Hint => 'You can start monitoring from the app.';

  @override
  String pairingStepOfTotal(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get pairingBluetoothNeededSubtitle =>
      'Bluetooth is required to find your SafeChild device or test with your PC.';

  @override
  String get pairingBleWrongPlaceBanner =>
      'IMPORTANT — If you are looking for SafeChild under Phone Settings → Bluetooth → Available devices: you will NEVER see it there (it is not classic Bluetooth). Stay in the SafeChild app on THIS screen and tap Scan again (Bluetooth + location on).';

  @override
  String get pairingPcPairHint =>
      'SafeChild uses Bluetooth Low Energy (BLE): it usually does not show under Android \"Available devices\" in system settings. Use only Scan again here (Bluetooth + location on).';

  @override
  String get pairingAllDetectedHint =>
      'BLE devices seen in this step (not the system settings list).';

  @override
  String get pairingNoDeviceDetectedHint =>
      'Enable Bluetooth and location, then Scan again. The board LED should blink (first boot). If it was paired before, it stops advertising: serial monitor 115200, type clear pairing then Enter — or Arduino: erase flash when uploading.';

  @override
  String get pairingSignalStrong => 'Strong signal';

  @override
  String get pairingSignalGood => 'Good signal';

  @override
  String get pairingSignalWeak => 'Weak signal';

  @override
  String get pairingForTestLabel => 'For testing (without real device)';

  @override
  String get pairingDemoHint => 'Demo — continue testing the flow';

  @override
  String get pairingWifiSubtitle =>
      'Your plush needs internet access. Select a network from the list.';

  @override
  String get pairingWifiGpsRequired =>
      'On Android, Wi-Fi scan requires location (GPS). Enable it and scan again.';

  @override
  String get pairingWifiScanHint =>
      'Tap Scan to find nearby Wi-Fi networks. If nothing appears, enable GPS and rescan.';

  @override
  String pairingWifiSignalDbm(int level) {
    return 'Signal: $level dBm';
  }

  @override
  String get pairingHiddenNetwork => '(hidden)';

  @override
  String get successStep6Of6 => 'Step 6 of 6';

  @override
  String get successLaunchingApp => 'Launching app';

  @override
  String get successReadyTitle => 'Your plush is ready! 🧸🎉';

  @override
  String get successReadySubtitle =>
      'SafeChild is connected and ready to help you';

  @override
  String get successConfigDoneSnack => 'Setup completed. Welcome!';

  @override
  String get successLetsGo => 'Let\'s go!';

  @override
  String get wifiGateChecking => 'Checking network...';

  @override
  String get wifiGateConnectWifiTitle => 'Connect to a Wi-Fi network';

  @override
  String get wifiGateConnectWifiBody =>
      'This app works only on Wi-Fi. Connect from your device settings.';

  @override
  String get wifiGateWrongWifiTitle => 'Wrong Wi-Fi network';

  @override
  String get wifiGateWrongWifiBody =>
      'This app works only on the Wi-Fi selected in Settings.';

  @override
  String get wifiGateAllowedLabel => 'Allowed (from Settings):';

  @override
  String get wifiGateCurrentLabel => 'Current:';

  @override
  String get wifiGateRecheck => 'Check again';

  @override
  String get wifiGateOpenSettings => 'Open settings';
}

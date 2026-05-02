// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'SafeChild';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabAlerts => 'التنبيهات';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageHint => 'اختر لغة التطبيق';

  @override
  String get langFr => 'الفرنسية';

  @override
  String get langEn => 'الإنجليزية';

  @override
  String get langAr => 'العربية';

  @override
  String get splashStart => 'ابدأ';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لمراقبة طفلك';

  @override
  String get loginEmail => 'البريد الإلكتروني';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get loginSignIn => 'تسجيل الدخول';

  @override
  String get loginForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get loginNewUser => 'جديد في SafeChild؟';

  @override
  String get loginCreateSetup => 'إنشاء حساب وإعداد الجهاز';

  @override
  String get loginCreateSetupHint =>
      'أنشئ حسابك ثم اقرن دبدوبك ووصّل Wi-Fi في خطوة واحدة.';

  @override
  String get loginEmailHint => 'sarah@example.com';

  @override
  String get loginPasswordHint => '••••••••';

  @override
  String get loginOr => 'أو';

  @override
  String get loginWelcomeBackSnack => 'مرحبًا بعودتك!';

  @override
  String get loginForgotDialogTitle => 'هل نسيت كلمة المرور؟';

  @override
  String get loginForgotDialogSend => 'إرسال الرابط';

  @override
  String get loginForgotDialogSuccess =>
      'تم إرسال رابط إعادة التعيين. تحقّق من بريدك.';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get errorRequired => 'حقل مطلوب';

  @override
  String get errorInvalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get errorPasswordTooShort =>
      'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل';

  @override
  String get errorAuthWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorAuthUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get errorAuthOpNotAllowed =>
      'تم تعطيل تسجيل الدخول بالبريد/كلمة المرور في Firebase Authentication.';

  @override
  String get errorNetwork => 'خطأ في الشبكة. تحقّق من اتصالك بالإنترنت.';

  @override
  String get errorFirebaseNotConfigured =>
      'لم يتم إعداد Firebase. أضف ملف google-services.json صالحًا وأعد تشغيل التطبيق.';

  @override
  String get errorSignInGeneric => 'فشل تسجيل الدخول. يرجى المحاولة مرة أخرى.';

  @override
  String get errorResetUserNotFound => 'لا يوجد حساب لهذا البريد الإلكتروني.';

  @override
  String get errorResetOpNotAllowed =>
      'إعادة تعيين كلمة المرور غير مفعّلة في Firebase Authentication.';

  @override
  String get errorResetGeneric =>
      'فشل إرسال رسالة إعادة التعيين. يرجى المحاولة مرة أخرى.';

  @override
  String get signupTitle => 'إنشاء حساب';

  @override
  String get signupStep => 'الخطوة 1 من 6';

  @override
  String get signupSectionAccount => 'حسابك';

  @override
  String get signupFullName => 'الاسم الكامل';

  @override
  String get signupConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get signupBabyName => 'اسم الطفل';

  @override
  String get signupPhone => 'الهاتف';

  @override
  String get signupCreate => 'إنشاء حساب';

  @override
  String get signupHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signupAccountCreated =>
      'تم إنشاء الحساب! أكمل إعداد الدبدوب الآن.';

  @override
  String get signupHintFullName => 'مثال: سارة مارتن';

  @override
  String get signupHintEmail => 'sarah@example.com';

  @override
  String get signupHintPassword => '8 أحرف على الأقل';

  @override
  String get signupHintConfirmPassword => 'أعد كتابة كلمة المرور';

  @override
  String get signupHintBabyName => 'مثال: إيما';

  @override
  String get signupHintPhone => 'مثال: +33 6 12 34 56 78';

  @override
  String get signupValidationEnterFullName => 'يرجى إدخال الاسم الكامل';

  @override
  String get signupValidationEnterEmail => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get signupValidationEmailInvalid => 'يرجى إدخال بريد إلكتروني صالح';

  @override
  String get signupValidationEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get signupValidationConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get signupValidationPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get signupValidationEnterBabyName => 'يرجى إدخال اسم الطفل';

  @override
  String get signupValidationEnterPhone => 'يرجى إدخال رقم الهاتف';

  @override
  String get signupValidationPhoneInvalid => 'يرجى إدخال رقم هاتف صالح';

  @override
  String get signupErrorEmailAlreadyInUse =>
      'هذا البريد الإلكتروني مستخدم بالفعل. سجّل الدخول أو استخدم بريدًا آخر.';

  @override
  String get signupErrorFailed => 'فشل إنشاء الحساب. يرجى المحاولة مرة أخرى.';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onbTitle1 => 'راحة بال للوالدين';

  @override
  String get onbBody1 =>
      'يكتشف SafeChild البكاء ويساعدك على الاستجابة بسرعة حتى من غرفة أخرى.';

  @override
  String get onbTitle2 => 'الدبدوب يبقيك على اتصال';

  @override
  String get onbBody2 =>
      'يكتشف الدبدوب البكاء ويرسل التنبيهات عبر Wi-Fi ويمكنه تهدئة طفلك.';

  @override
  String get onbTitle3 => 'تابع الراحة في الوقت الحقيقي';

  @override
  String get onbBody3 =>
      'لوحة التحكم والسجل والتنبيهات والإعدادات تبقيك على اطلاع دائم.';

  @override
  String get onbTitle4 => 'أنت المتحكم';

  @override
  String get onbBody4 =>
      'أنت من يختار الإشعارات وشبكة Wi-Fi وما يمكن لـ SafeChild القيام به.';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingFinish => 'إعداد SafeChild';

  @override
  String get pairingIntroTitle => 'إقران SafeChild';

  @override
  String get pairingIntroStart => 'ابدأ الإقران';

  @override
  String get pairingBeforeStart => 'قبل أن تبدأ';

  @override
  String get pairingContinue => 'متابعة';

  @override
  String get pairingBluetoothTitle => 'تفعيل البلوتوث';

  @override
  String get pairingBtDialogContent => 'فعّل البلوتوث من إعدادات جهازك.';

  @override
  String get commonOk => 'موافق';

  @override
  String get pairingOpenBtSettings => 'فتح إعدادات البلوتوث';

  @override
  String get pairingPcHintSnackbar =>
      'قم بإقران جهازك من إعدادات البلوتوث ثم ارجع إلى هنا.';

  @override
  String get pairingOpenBtSettingsError => 'تعذّر فتح إعدادات البلوتوث';

  @override
  String get pairingScanWait => 'يرجى الانتظار قبل إعادة الفحص';

  @override
  String get pairingScanError => 'خطأ في الفحص';

  @override
  String get pairingScanFailed => 'فشل الفحص';

  @override
  String get pairingIntroSubtitleSignup =>
      'تم إنشاء الحساب. قم بإقران الجهاز ثم وصّل Wi-Fi للإنهاء.';

  @override
  String get pairingIntroSubtitleDefault => 'اتبع هذه الخطوات لتوصيل جهازك.';

  @override
  String get pairingStepsTitle => 'خطوات إنشاء الحساب والإقران';

  @override
  String get pairingChecklistTitle => 'قائمة التحقق';

  @override
  String get pairingBtPermission => 'السماح بإذن البلوتوث';

  @override
  String get pairingBtEnabled => 'البلوتوث مفعّل';

  @override
  String get pairingBtDisabled => 'البلوتوث غير مفعّل';

  @override
  String get pairingBtEnabledHint => 'يمكنك المتابعة والبحث عن الأجهزة.';

  @override
  String get pairingBtDisabledHint => 'فعّل البلوتوث من الإعدادات للمتابعة.';

  @override
  String get pairingSearchDevices => 'البحث عن الأجهزة';

  @override
  String get pairingSelectDevice => 'اختر جهازًا';

  @override
  String get pairingScanningDevices => 'جارٍ البحث عن الأجهزة…';

  @override
  String get pairingDevicesDetected => 'الأجهزة المكتشفة';

  @override
  String get pairingScanAgain => 'إعادة الفحص';

  @override
  String get pairingScanInProgress => 'جارٍ الفحص...';

  @override
  String get pairingContinueSelectedDevice => 'المتابعة بالجهاز المحدد';

  @override
  String get pairingWifiConnectTitle => 'الاتصال بـ Wi-Fi';

  @override
  String get pairingNetworks => 'الشبكات';

  @override
  String get pairingScan => 'فحص';

  @override
  String get pairingEnableLocationForWifi => 'فعّل الموقع لرؤية شبكات Wi-Fi';

  @override
  String get pairingOpenSettings => 'فتح الإعدادات';

  @override
  String get pairingPassword => 'كلمة المرور';

  @override
  String get pairingSelectNetworkFirst => 'اختر شبكة من القائمة أولاً.';

  @override
  String get pairingConnectPlush => 'توصيل الدبدوب';

  @override
  String get commonBack => 'رجوع';

  @override
  String get dashboardSyncing => 'جارٍ مزامنة جهاز المراقبة...';

  @override
  String get commonView => 'عرض';

  @override
  String get dashboardParentTip => 'نصيحة للوالدين';

  @override
  String get dashboardTeddyLabel => 'الدبدوب';

  @override
  String get dashboardTeddySubtitle => 'مستوى الصوت المحيط: قوي';

  @override
  String dashboardTeddyConnectionStatus(String signal) {
    return 'مستوى الصوت المحيط: $signal';
  }

  @override
  String get commonOnline => 'متصل';

  @override
  String get commonOffline => 'غير متصل';

  @override
  String get dashboardSnapshotFailed => 'فشل طلب الالتقاط.';

  @override
  String get dashboardTakeSnapshot => 'التقاط صورة';

  @override
  String get alertsSnapshotSent => 'تم إرسال طلب الالتقاط إلى الجهاز.';

  @override
  String get alertsSnapshotFailed => 'فشل طلب الالتقاط.';

  @override
  String get alertsRequestSnapshot => 'طلب التقاط';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get alertsLoading => 'جارٍ تحميل التنبيهات...';

  @override
  String get alertsTitle => 'التنبيهات';

  @override
  String get alertsEmptyTitle => 'لا توجد تنبيهات الآن';

  @override
  String get alertsEmptySubtitle => 'ستتلقى تنبيهات فورية عندما يحتاجك طفلك.';

  @override
  String get alertsFilterEmpty => 'لا توجد تنبيهات لهذا الفلتر.';

  @override
  String get alertsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String alertsNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تنبيه يحتاج انتباهك',
      many: '$count تنبيهًا يحتاج انتباهك',
      few: '$count تنبيهات تحتاج انتباهك',
      two: 'تنبيهان يحتاجان انتباهك',
      one: 'تنبيه واحد يحتاج انتباهك',
      zero: 'لا توجد تنبيهات جديدة',
    );
    return '$_temp0';
  }

  @override
  String get alertsParentTip => 'نصيحة للوالدين';

  @override
  String get alertsRecommendedActions => 'إجراءات مقترحة';

  @override
  String get alertsHide => 'إخفاء';

  @override
  String get historyLoadingProfile => 'جارٍ تحميل ملف العائلة...';

  @override
  String get historyLoading => 'جارٍ تحميل سجل الطفل...';

  @override
  String get historyTitle => 'سجل طفلك';

  @override
  String get historySubtitlePrefix => 'نشاط وراحة';

  @override
  String get historyLoadMorePrefix => 'تحميل';

  @override
  String get historyLoadMoreSuffix => 'إضافية';

  @override
  String get historyEmpty => 'لا يوجد نشاط مسجل';

  @override
  String get cameraRequestSent => 'تم إرسال طلب الالتقاط إلى الدبدوب.';

  @override
  String get cameraRequestFailed => 'فشل طلب الالتقاط.';

  @override
  String get cameraLoading => 'جارٍ الاتصال بلقطات الكاميرا...';

  @override
  String get cameraTitle => 'كاميرا الدبدوب';

  @override
  String get cameraSubtitle => 'بث اللقطات من الدبدوب';

  @override
  String get cameraLastSnapshot => 'آخر لقطة';

  @override
  String get cameraTodayPrefix => 'اليوم';

  @override
  String get cameraRequestInProgress => 'الطلب قيد التنفيذ...';

  @override
  String get cameraRefresh => 'تحديث اللقطة';

  @override
  String get cameraRecent => 'اللقطات الأخيرة';

  @override
  String get cameraEmpty => 'لا توجد لقطات بعد. اطلب لقطة للبدء.';

  @override
  String get cameraPrivacyBold => 'تعمل الكاميرا فقط عند الطلب';

  @override
  String get cameraPrivacySuffix => ' للحفاظ على البطارية والخصوصية.';

  @override
  String get alertsFilterAll => 'الكل';

  @override
  String get alertsFilterCrying => 'بكاء';

  @override
  String get alertsFilterDanger => 'خطر';

  @override
  String get alertsFilterConnection => 'اتصال';

  @override
  String get alertsFilterSystem => 'النظام';

  @override
  String get alertsSectionUnread => 'غير المقروءة';

  @override
  String get alertsSectionOlder => 'الأقدم';

  @override
  String get alertsDetailWhen => 'متى';

  @override
  String get alertsDetailCategory => 'الفئة';

  @override
  String get alertsDetailDescription => 'الوصف';

  @override
  String get alertsDetailCode => 'رمز التنبيه';

  @override
  String get alertsRiskHigh => 'أولوية عالية';

  @override
  String get alertsRiskAttention => 'يتطلب الانتباه';

  @override
  String get alertsRiskInfo => 'معلومة';

  @override
  String get historyFilterToday => 'اليوم';

  @override
  String get historyFilterYesterday => 'أمس';

  @override
  String get historyFilterWeek => 'هذا الأسبوع';

  @override
  String get historyFilterMonth => 'هذا الشهر';

  @override
  String get historyParentInsights => 'رؤى الوالدين';

  @override
  String get historyVisualStats => 'إحصاءات مرئية لنشاط الطفل';

  @override
  String get historyStatusCalm => 'هادئ';

  @override
  String get historyStatusCrying => 'بكاء';

  @override
  String get historyStatusHighAlert => 'تنبيه مرتفع';

  @override
  String get historyRecentTrend => 'الاتجاه الأخير';

  @override
  String get historyDetailWhen => 'متى';

  @override
  String get historyDetailDetails => 'التفاصيل';

  @override
  String get historyDetailType => 'نوع الكشف';

  @override
  String get historyRoomComfort => 'راحة الغرفة';

  @override
  String get historyLabelHighPriority => 'أولوية عالية';

  @override
  String get historyLabelAttention => 'يتطلب الانتباه';

  @override
  String get historyLabelStable => 'مستقر';

  @override
  String get historyView => 'عرض';

  @override
  String get pairingStepScan => 'فحص';

  @override
  String get pairingStepDevice => 'الجهاز';

  @override
  String get pairingStepWifi => 'واي فاي';

  @override
  String get dashboardStatusCalm => 'هادئ';

  @override
  String get dashboardStatusCryingDetected => 'تم اكتشاف بكاء';

  @override
  String get dashboardLevelModerate => 'متوسط';

  @override
  String get dashboardLevelHigh => 'مرتفع';

  @override
  String get alertsGuidanceCryHigh =>
      'قد يكون طفلك في ضيق. تحقّق فورًا وقم بتهدئته.';

  @override
  String get alertsGuidanceCryMild =>
      'تم اكتشاف نوبة بكاء. راقب طفلك وتابع التطور.';

  @override
  String get alertsGuidanceTempHot =>
      'درجة حرارة الغرفة مرتفعة. برّد الغرفة وتحقق من الراحة.';

  @override
  String get alertsGuidanceTempCold =>
      'درجة حرارة الغرفة منخفضة. دفّئ الغرفة وغطّ طفلك.';

  @override
  String get alertsGuidanceHumidity =>
      'الرطوبة خارج نطاق الراحة. اضبط التهوية أو الترطيب.';

  @override
  String get alertsGuidanceGas =>
      'تم اكتشاف خطر في جودة الهواء. هوِّ الغرفة فورًا وتحقق من السلامة.';

  @override
  String get alertsGuidanceDefault =>
      'يرجى التحقق من هذا التنبيه والتأكد من سلامة طفلك والغرفة.';

  @override
  String get alertsActionCry1 => 'اذهب للتحقق من طفلك مباشرة.';

  @override
  String get alertsActionCry2 =>
      'استخدم وضع التهدئة (تهويدة/اهتزاز) عند الحاجة.';

  @override
  String get alertsActionCry3 => 'اطلب لقطة للتحقق من الحالة الحالية.';

  @override
  String get alertsActionEnv1 => 'اضبط بيئة الغرفة (مكيف/تدفئة/مرطب).';

  @override
  String get alertsActionEnv2 => 'تحقق مجددًا من ملابس الطفل وراحته.';

  @override
  String get alertsActionEnv3 => 'راقب القياسات القادمة في السجل.';

  @override
  String get alertsActionGas1 => 'هوِّ الغرفة فورًا.';

  @override
  String get alertsActionGas2 => 'انقل الطفل إلى مكان أكثر أمانًا عند الحاجة.';

  @override
  String get alertsActionGas3 => 'افحص أي مصدر محتمل للغاز/الدخان.';

  @override
  String get alertsActionDefault1 => 'راجع تفاصيل التنبيه بعناية.';

  @override
  String get alertsActionDefault2 => 'تحقق من آخر قياسات لوحة التحكم.';

  @override
  String get alertsActionDefault3 => 'استمر في المراقبة لاكتشاف التكرار.';

  @override
  String get historyGuidanceHigh => 'تحقق من طفلك الآن ومن راحة الغرفة.';

  @override
  String get historyGuidanceAttention => 'راقب طفلك وتابع استمرار البكاء.';

  @override
  String get historyGuidanceStable =>
      'لا توجد حاجة لإجراء عاجل. واصل المراقبة المعتادة.';

  @override
  String get historyTempUnavailable => 'درجة الحرارة غير متاحة';

  @override
  String get historyTempCold => 'قد تكون الغرفة باردة جدًا';

  @override
  String get historyTempHot => 'قد تكون الغرفة حارة جدًا';

  @override
  String get historyTempOk => 'درجة حرارة الغرفة مريحة';

  @override
  String get historyHumidityUnavailable => 'الرطوبة غير متاحة';

  @override
  String get historyHumidityDry => 'قد يكون الهواء جافًا جدًا';

  @override
  String get historyHumidityHumid => 'قد يكون الهواء رطبًا جدًا';

  @override
  String get historyHumidityOk => 'الرطوبة ضمن نطاق صحي';

  @override
  String get splashBrandSafe => 'Safe';

  @override
  String get splashBrandChild => 'Child';

  @override
  String get splashTagline => 'مراقبة ذكية ومطمئنة';

  @override
  String get commonOff => 'متوقف';

  @override
  String get commonSaveFailed => 'فشل الحفظ.';

  @override
  String get teddyReactionsTitle => 'ردود فعل الدمية';

  @override
  String get teddyLullabyLabel => 'تهويدة';

  @override
  String get lullabyTwinkle => 'Twinkle Twinkle';

  @override
  String get lullabyBrahms => 'تهويدة برامز';

  @override
  String get lullabyHushLittle => 'Hush Little Baby';

  @override
  String get lullabyRockABye => 'Rock-a-bye Baby';

  @override
  String get teddyVibrationLabel => 'وضع الاهتزاز';

  @override
  String get teddyVibrationGentle => 'خفيف';

  @override
  String get teddyVibrationStrong => 'قوي';

  @override
  String get teddyLedLabel => 'الإضاءة (LED)';

  @override
  String get teddyLedSubtitle => 'محرّك إضاءة الدمية';

  @override
  String get teddyLedAuto => 'تلقائي';

  @override
  String get teddyLedAlways => 'دائمًا';

  @override
  String get dashboardGreetingMorning => 'صباح الخير';

  @override
  String get dashboardGreetingAfternoon => 'مساء الخير';

  @override
  String get dashboardGreetingEvening => 'مساء الخير';

  @override
  String get commonFallbackParent => 'ولي الأمر';

  @override
  String get commonFallbackBaby => 'الطفل';

  @override
  String dashboardWatchingChild(String childName) {
    return 'مراقبة $childName';
  }

  @override
  String dashboardAlertBannerCrying(String childName) {
    return '$childName — تم اكتشاف بكاء';
  }

  @override
  String get dashboardAllWell => 'كل شيء بخير';

  @override
  String get dashboardCalmDescription =>
      'يبدو طفلك مرتاحًا. لا توجد تنبيهات حرجة حديثة.';

  @override
  String get dashboardAlertDescription => 'تحقق من طفلك أو افتح التفاصيل.';

  @override
  String get dashboardSoundLabel => 'الصوت';

  @override
  String get dashboardLastCryLabel => 'آخر بكاء';

  @override
  String dashboardDurationPrefix(String value) {
    return 'المدة: $value';
  }

  @override
  String get commonJustNow => 'الآن';

  @override
  String commonAgoMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n دقيقة',
      many: 'منذ $n دقيقة',
      few: 'منذ $n دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
      zero: 'منذ لحظة',
    );
    return '$_temp0';
  }

  @override
  String commonAgoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n ساعة',
      many: 'منذ $n ساعة',
      few: 'منذ $n ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
      zero: 'منذ لحظة',
    );
    return '$_temp0';
  }

  @override
  String commonAgoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n يوم',
      many: 'منذ $n يومًا',
      few: 'منذ $n أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get dashboardEnvTemp => 'الحرارة';

  @override
  String get dashboardEnvHumidity => 'الرطوبة';

  @override
  String get dashboardEnvAir => 'الهواء';

  @override
  String get dashboardEnvLight => 'الإضاءة';

  @override
  String get dashboardLightLow => 'خافتة';

  @override
  String get dashboardLightHigh => 'قوية';

  @override
  String get dashboardTipTooHot => 'الغرفة تبدو دافئة. اضبطها بين 20 و24 °س.';

  @override
  String get dashboardTipTooCold => 'الغرفة تبدو باردة. أضف طبقة خفيفة.';

  @override
  String get dashboardTipHumidHigh => 'الرطوبة مرتفعة. تهوية الغرفة إن أمكن.';

  @override
  String get dashboardTipHumidLow => 'الرطوبة منخفضة. فكر في استخدام مرطّب.';

  @override
  String get dashboardTipAirPoor => 'جودة الهواء منخفضة. تحقق من التهوية.';

  @override
  String get dashboardTipAllGood => 'تبدو البيئة مريحة لطفلك.';

  @override
  String get signalStrong => 'قوي';

  @override
  String get signalMedium => 'متوسط';

  @override
  String get signalWeak => 'ضعيف';

  @override
  String get liveNow => 'الآن';

  @override
  String liveSecondsAgo(int n) {
    return 'تم التحديث منذ $nث';
  }

  @override
  String liveMinutesAgo(int n) {
    return 'منذ $n د';
  }

  @override
  String get liveRefreshing => 'جارٍ التحديث...';

  @override
  String dashboardLiveLabel(String timeAgo) {
    return 'مباشر · $timeAgo';
  }

  @override
  String get dashboardLiveJustNow => 'مباشر · آخر تحديث الآن';

  @override
  String dashboardLiveUpdatedAgo(String timeAgo) {
    return 'مباشر · آخر تحديث $timeAgo';
  }

  @override
  String alertModalTitle(String childName) {
    return '$childName يبكي!';
  }

  @override
  String alertModalSubtitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'تم رصد بكاء شديد منذ $minutes دقيقة',
      many: 'تم رصد بكاء شديد منذ $minutes دقيقة',
      few: 'تم رصد بكاء شديد منذ $minutes دقائق',
      two: 'تم رصد بكاء شديد منذ دقيقتين',
      one: 'تم رصد بكاء شديد منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get alertModalOpenCamera => 'فتح الكاميرا';

  @override
  String get alertModalPlayLullaby => 'تشغيل تهويدة';

  @override
  String get alertModalImComing => 'أنا قادم';

  @override
  String get commonDismiss => 'تجاهل';

  @override
  String get historySummaryEmpty => 'لا يوجد نشاط مسجّل بعد';

  @override
  String historySummaryStats(int episodes, String longest, int ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes نوبة بكاء · أطول مدة: $longest · $ratio% هدوء',
      many: '$episodes نوبة بكاء · أطول مدة: $longest · $ratio% هدوء',
      few: '$episodes نوبات بكاء · أطول مدة: $longest · $ratio% هدوء',
      two: 'نوبتا بكاء · أطول مدة: $longest · $ratio% هدوء',
      one: 'نوبة بكاء واحدة · أطول مدة: $longest · $ratio% هدوء',
      zero: 'لا توجد نوبات بكاء · أطول مدة: $longest · $ratio% هدوء',
    );
    return '$_temp0';
  }

  @override
  String get historyEmptyCta => 'فتح لوحة المتابعة';

  @override
  String alertsAiConfidence(int confidence) {
    return 'ثقة الذكاء الاصطناعي: $confidence%';
  }

  @override
  String alertsPlushReaction(String reaction) {
    return 'ردّ فعل الدمية: $reaction';
  }

  @override
  String get alertsViewSnapshot => 'عرض اللقطة';

  @override
  String get alertsEmptyCta => 'فتح لوحة المتابعة';

  @override
  String get commonSave => 'حفظ';

  @override
  String get settingsSectionPlushReactions => 'تفاعلات الدمية';

  @override
  String get settingsSectionAlertThresholds => 'حدود التنبيه';

  @override
  String get settingsSectionNotifications => 'الإشعارات';

  @override
  String get settingsSectionParentRoutine => 'روتين الوالدين';

  @override
  String get settingsSectionDevice => 'الجهاز';

  @override
  String get settingsSectionAccount => 'الحساب';

  @override
  String get settingsLullabyOnCrying => 'تشغيل تهويدة عند البكاء';

  @override
  String get settingsVibrationOnCrying => 'اهتزاز عند البكاء';

  @override
  String get settingsLedBreathing => 'إضاءة LED تنفسية';

  @override
  String get settingsChooseLullaby => 'اختيار التهويدة';

  @override
  String get settingsLullabySoon =>
      'سيصبح اختيار التهويدة المخصص متاحًا قريبًا.';

  @override
  String get settingsCrySensitivity => 'حساسية البكاء';

  @override
  String get settingsSensitivityLow => 'منخفضة';

  @override
  String get settingsSensitivityMedium => 'متوسطة';

  @override
  String get settingsSensitivityHigh => 'مرتفعة';

  @override
  String get settingsAlertAfter => 'التنبيه بعد';

  @override
  String settingsMinutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String get settingsPushNotifications => 'إشعارات فورية';

  @override
  String get settingsSoundAlerts => 'تنبيهات صوتية';

  @override
  String get settingsVibrationAlerts => 'تنبيهات اهتزاز';

  @override
  String get settingsActivateNightMode => 'تفعيل الوضع الليلي';

  @override
  String get settingsActivateDayMode => 'تفعيل الوضع النهاري';

  @override
  String get settingsNightModeApplied => 'تم تفعيل الوضع الليلي';

  @override
  String get settingsDayModeApplied => 'تم تفعيل الوضع النهاري';

  @override
  String get settingsPlushConnection => 'اتصال الدمية';

  @override
  String get settingsConnected => 'متصل';

  @override
  String get settingsDiagSoon => 'لوحة التشخيص ستتوفر قريبًا.';

  @override
  String get settingsWifiNetwork => 'شبكة Wi-Fi';

  @override
  String get settingsFirmwareVersion => 'إصدار البرنامج الثابت';

  @override
  String get settingsBleRePair => 'إعادة إقران الدمية عبر BLE';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsPrivacyData => 'الخصوصية والبيانات';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String settingsWatching(String babyName) {
    return 'المراقبة: $babyName';
  }

  @override
  String get settingsEditProfile => 'تعديل الملف الشخصي';

  @override
  String get settingsPasswordUpdated => 'تم تحديث كلمة المرور بنجاح.';

  @override
  String get settingsPasswordChangeFailed =>
      'فشل تغيير كلمة المرور. حاول مرة أخرى.';

  @override
  String get settingsCurrentPasswordIncorrect =>
      'كلمة المرور الحالية غير صحيحة.';

  @override
  String get settingsPasswordDifferentRequired =>
      'يجب أن تكون كلمة المرور الجديدة مختلفة.';

  @override
  String get settingsGenericErrorRetry => 'حدث خطأ. يرجى المحاولة مرة أخرى.';

  @override
  String get settingsCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get settingsNewPassword => 'كلمة المرور الجديدة';

  @override
  String get settingsConfirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get settingsEnterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get settingsEnterNewPassword => 'أدخل كلمة مرور جديدة';

  @override
  String get settingsRepeatNewPassword => 'أعد كتابة كلمة المرور الجديدة';

  @override
  String get settingsPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get settingsPrivacyTitle => 'الخصوصية والبيانات';

  @override
  String get settingsPrivacyBody =>
      'يخزن SafeChild بيانات المراقبة داخل مشروع Firebase الخاص بك. ويتم طلب اللقطات عند الحاجة فقط للحفاظ على الخصوصية.';

  @override
  String get settingsLogoutConfirmTitle => 'تسجيل الخروج';

  @override
  String get settingsLogoutConfirmBody => 'هل تريد حقًا تسجيل الخروج؟';

  @override
  String get settingsLogoutFailed => 'فشل تسجيل الخروج';

  @override
  String get settingsEditProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get settingsFullName => 'الاسم الكامل';

  @override
  String get settingsChildName => 'اسم الطفل';

  @override
  String get settingsProfileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String get settingsProfileUpdateFailed => 'فشل تحديث الملف الشخصي';

  @override
  String get settingsWifiTitle => 'شبكة Wi-Fi';

  @override
  String get settingsWifiOnlyBody =>
      'يعمل التطبيق فقط عند الاتصال بهذه الشبكة.';

  @override
  String get settingsWifiSsidLabel => 'اسم الشبكة (SSID)';

  @override
  String settingsWifiSaved(String ssid) {
    return 'تم ضبط Wi-Fi على \"$ssid\". اتصل بها لاستخدام التطبيق.';
  }

  @override
  String get settingsWifiSaveFailed => 'فشل حفظ شبكة Wi-Fi';

  @override
  String get settingsAppVersion => 'SafeChild v1.0.0 · صنع بحب';

  @override
  String get pairingBeforeStartSubtitle =>
      'تأكد أن كل شيء جاهز. بعد ذلك سنفعّل البلوتوث ونبحث عن جهازك.';

  @override
  String get pairingChecklistPowerOn => 'شغّل دمية SafeChild (زر التشغيل).';

  @override
  String get pairingChecklistBtNext => 'سنفعّل البلوتوث في الشاشة التالية.';

  @override
  String get pairingChecklistStayClose =>
      'ابق قريبًا من جهازك لاتصال أكثر استقرارًا.';

  @override
  String get pairingDevice => 'جهاز';

  @override
  String get pairingIntroStep1 =>
      'أنشئ حسابك (البريد الإلكتروني، اسم الوالد، اسم الطفل).';

  @override
  String get pairingIntroStep2 => 'شغّل دمية SafeChild (زر التشغيل).';

  @override
  String get pairingIntroStep2Hint => 'تأكد أن الدمية مشحونة ومرئية.';

  @override
  String get pairingIntroStep3 => 'فعّل البلوتوث على هاتفك.';

  @override
  String get pairingIntroStep3Hint => 'سنرشدك في الشاشة التالية.';

  @override
  String get pairingIntroStep4 => 'اختر جهازك من القائمة.';

  @override
  String get pairingIntroStep4Hint => 'اختر الدمية أو الكمبيوتر للاختبار.';

  @override
  String get pairingIntroStep5 => 'وصّل الدمية بشبكة Wi-Fi.';

  @override
  String get pairingIntroStep5Hint => 'اختر شبكة المنزل وأدخل كلمة المرور.';

  @override
  String get pairingIntroStep6 => 'تم! الدمية جاهزة.';

  @override
  String get pairingIntroStep6Hint => 'يمكنك بدء المراقبة من التطبيق.';

  @override
  String pairingStepOfTotal(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get pairingBluetoothNeededSubtitle =>
      'البلوتوث مطلوب للعثور على جهاز SafeChild أو للاختبار عبر الكمبيوتر.';

  @override
  String get pairingBleWrongPlaceBanner =>
      'مهم — إن كنت تبحث عن SafeChild من إعدادات الهاتف ثم البلوتوث ثم الأجهزة المتاحة: لن يظهر أبداً (ليس بلوتوثاً تقليدياً). ابقَ داخل تطبيق SafeChild في هذه الشاشة واضغط إعادة المسح (بلوتوث + الموقع).';

  @override
  String get pairingPcPairHint =>
      'SafeChild يستخدم BLE ولا يظهر عادةً في قائمة \"الأجهزة المتاحة\" في إعدادات أندرويد. استخدم فقط \"إعادة المسح\" هنا (بلوتوث + الموقع مفعّلان).';

  @override
  String get pairingAllDetectedHint =>
      'أجهزة BLE التي يراها التطبيق هنا (وليس قائمة إعدادات النظام).';

  @override
  String get pairingNoDeviceDetectedHint =>
      'فعّل البلوتوث والموقع ثم أعد المسح. تأكد من وميض LED (أول تشغيل). إن كان الجهاز مُقرَناً سابقاً: Serial 115200 ثم clear pairing ثم Enter — أو مسح الفلاش من Arduino.';

  @override
  String get pairingSignalStrong => 'إشارة قوية';

  @override
  String get pairingSignalGood => 'إشارة جيدة';

  @override
  String get pairingSignalWeak => 'إشارة ضعيفة';

  @override
  String get pairingForTestLabel => 'للاختبار (بدون جهاز فعلي)';

  @override
  String get pairingDemoHint => 'تجريبي — متابعة اختبار التدفق';

  @override
  String get pairingWifiSubtitle =>
      'تحتاج الدمية إلى اتصال إنترنت. اختر شبكة من القائمة.';

  @override
  String get pairingWifiGpsRequired =>
      'في Android يتطلب مسح Wi-Fi تشغيل الموقع (GPS). فعّله ثم أعد المسح.';

  @override
  String get pairingWifiScanHint =>
      'اضغط مسح للعثور على شبكات Wi-Fi القريبة. إذا لم يظهر شيء، فعّل GPS وأعد المسح.';

  @override
  String pairingWifiSignalDbm(int level) {
    return 'الإشارة: $level dBm';
  }

  @override
  String get pairingHiddenNetwork => '(مخفي)';

  @override
  String get successStep6Of6 => 'الخطوة 6 من 6';

  @override
  String get successLaunchingApp => 'تشغيل التطبيق';

  @override
  String get successReadyTitle => 'دمّيتك جاهزة! 🧸🎉';

  @override
  String get successReadySubtitle => 'تم توصيل SafeChild وهو جاهز لمساعدتك';

  @override
  String get successConfigDoneSnack => 'اكتمل الإعداد. أهلاً بك!';

  @override
  String get successLetsGo => 'لنبدأ!';

  @override
  String get wifiGateChecking => 'جارٍ التحقق من الشبكة...';

  @override
  String get wifiGateConnectWifiTitle => 'اتصل بشبكة Wi-Fi';

  @override
  String get wifiGateConnectWifiBody =>
      'يعمل التطبيق فقط عبر Wi-Fi. اتصل من إعدادات جهازك.';

  @override
  String get wifiGateWrongWifiTitle => 'شبكة Wi-Fi غير صحيحة';

  @override
  String get wifiGateWrongWifiBody =>
      'يعمل التطبيق فقط على شبكة Wi-Fi المحددة في الإعدادات.';

  @override
  String get wifiGateAllowedLabel => 'المسموح (من الإعدادات):';

  @override
  String get wifiGateCurrentLabel => 'الحالي:';

  @override
  String get wifiGateRecheck => 'تحقق مرة أخرى';

  @override
  String get wifiGateOpenSettings => 'فتح الإعدادات';
}

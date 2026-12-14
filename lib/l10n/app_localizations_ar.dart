// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'OBDrix';

  @override
  String get navConnect => 'الاتصال';

  @override
  String get navDashboard => 'لوحة القيادة';

  @override
  String get navDiagnostics => 'الأعطال';

  @override
  String get navTerminal => 'الطرفية';

  @override
  String get statusDemoActive => 'المحاكاة نشطة';

  @override
  String get statusOffline => 'غير متصل';

  @override
  String get statusConnected => 'متصل';

  @override
  String get languageTooltip => 'اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get demoSimulatorMode => 'وضع المحاكي التجريبي';

  @override
  String get demoSimulatorSubtitle =>
      'محاكاة محوّل ELM327 v1.5 مع سرعة الدوران والسرعة والجهد وأكواد الأعطال';

  @override
  String get simulatedVehicleState => 'حالة المركبة المحاكاة';

  @override
  String get koeoVoltage => 'إشعال فقط 12.8V';

  @override
  String get runningVoltage => 'المحرك يعمل 14.2V';

  @override
  String get obdBusProtocol => 'بروتوكول ناقل OBD-II';

  @override
  String get protocolAutoShort => 'تلقائي';

  @override
  String get protocolAutoLabel => 'تلقائي';

  @override
  String get protocolAutoDescription => 'اكتشاف البروتوكول تلقائيًا (ATSP0)';

  @override
  String get protocolCanShort => 'CAN 500k';

  @override
  String get protocolCanLabel => 'CAN 11-bit 500k';

  @override
  String get protocolCanDescription =>
      'ISO 15765-4 CAN 11-bit 500 kbaud (ATSP6)';

  @override
  String get protocolKwpShort => 'KWP سريع';

  @override
  String get protocolKwpLabel => 'تهيئة KWP سريعة';

  @override
  String get protocolKwpDescription => 'ISO 14230-4 KWP تهيئة سريعة (ATSP4)';

  @override
  String get btPermissionsRequired => 'أذونات البلوتوث مطلوبة';

  @override
  String get btPermissionsFallback =>
      'امنح أذونات البلوتوث الكلاسيكي للبحث عن محوّل OBDII والاتصال به.';

  @override
  String get grantPermissions => 'منح الأذونات';

  @override
  String get openAppSettings => 'فتح إعدادات التطبيق';

  @override
  String get simulatedPairedAdapters => 'المحوّلات المقترنة المحاكاة';

  @override
  String get pairedBtDevices => 'أجهزة البلوتوث الكلاسيكية المقترنة';

  @override
  String get refreshPairedDevicesTooltip => 'تحديث الأجهزة المقترنة';

  @override
  String get noPairedDevicesMessage =>
      'لم يتم العثور على أجهزة بلوتوث كلاسيكية مقترنة.\nقم بإقران محوّل \"OBDII\" من إعدادات بلوتوث أندرويد أولاً، أو فعّل وضع المحاكي التجريبي.';

  @override
  String get unknownDevice => 'جهاز غير معروف';

  @override
  String get elm327ObdiiBadge => 'ELM327 OBDII';

  @override
  String get connectButton => 'اتصال';

  @override
  String get disconnectButton => 'قطع الاتصال';

  @override
  String get rawAtConsole => 'وحدة أوامر AT المباشرة';

  @override
  String get rawAtConsoleSubtitle => 'إرسال أوامر ELM327 يدويًا (منتهية بـ CR)';

  @override
  String get terminalConnectPrompt =>
      'اتصل بمحوّل ELM327 أو فعّل وضع المحاكي التجريبي لإرسال أوامر AT وOBD-II يدويًا.';

  @override
  String get consoleHint => 'مثال: ATI, ATRV, 010C';

  @override
  String get sendButton => 'إرسال';

  @override
  String get clearConsoleTooltip => 'مسح السجل';

  @override
  String get consoleReadyConnected =>
      'جاهز. اضغط على أمر سريع أو اكتب أمر AT/OBD.';

  @override
  String get consoleConnectPrompt => 'اتصل بمحوّل لإرسال أوامر AT مباشرة.';

  @override
  String bannerConnected(String deviceName) {
    return 'متصل: $deviceName';
  }

  @override
  String get bannerOpeningSpp => 'جارٍ فتح اتصال بلوتوث SPP الكلاسيكي...';

  @override
  String get bannerInitializing => 'جارٍ تهيئة محوّل ELM327...';

  @override
  String get pleaseWait => 'يرجى الانتظار';

  @override
  String get bannerConnectionFailed => 'فشل الاتصال';

  @override
  String get bannerUnableToReach => 'تعذر الوصول إلى محوّل ELM327';

  @override
  String get bannerDisconnected => 'المحوّل غير متصل';

  @override
  String get bannerDisconnectedSubtitle =>
      'اختر جهاز OBDII مقترنًا أدناه أو فعّل وضع المحاكي التجريبي';

  @override
  String get dashboardNoAdapterTitle => 'لا يوجد محوّل OBD-II متصل';

  @override
  String get dashboardNoAdapterBody =>
      'اتصل بمحوّل ELM327 v1.5 عبر البلوتوث أو شغّل وضع المحاكي التجريبي لعرض بيانات المحرك الحية.';

  @override
  String get goToConnect => 'الانتقال للاتصال';

  @override
  String get tryDemoSimulator => 'تجربة المحاكي التجريبي';

  @override
  String pollingActive(String protocol) {
    return 'الاستعلام المتسلسل نشط • $protocol';
  }

  @override
  String get pollingPaused => 'الاستعلام متوقف مؤقتًا';

  @override
  String get engineOnButton => 'المحرك يعمل';

  @override
  String get koeoButton => 'إشعال فقط';

  @override
  String get pidEngineRpm => 'دوران المحرك';

  @override
  String get unitRpm => 'د/د';

  @override
  String get pidVehicleSpeed => 'سرعة المركبة';

  @override
  String get unitKmh => 'كم/س';

  @override
  String get pidCoolantTemp => 'حرارة التبريد';

  @override
  String get unitCelsius => '°م';

  @override
  String get pidBatteryVoltage => 'جهد البطارية';

  @override
  String get unitVolts => 'فولت';

  @override
  String get pidEngineLoad => 'حمل المحرك';

  @override
  String get unitPercent => '%';

  @override
  String get pidThrottlePosition => 'وضع الخانق';

  @override
  String get intakeAndFuelTrimTitle => 'بيانات هواء السحب ومعاملات الوقود';

  @override
  String get pidIntakeAirLabel => 'هواء السحب (010F)';

  @override
  String get pidStftLabel => 'تعديل الوقود القصير (0106)';

  @override
  String get pidLtftLabel => 'تعديل الوقود الطويل (0107)';

  @override
  String get waitingForEcu => 'بانتظار وحدة التحكم';

  @override
  String get coolantOverheating => 'حرارة مرتفعة';

  @override
  String get coolantNormal => 'تشغيل طبيعي';

  @override
  String get coolantWarmingUp => 'قيد التسخين';

  @override
  String get readingAtrv => 'قراءة ATRV';

  @override
  String get voltageLow => 'بطارية منخفضة';

  @override
  String get voltageCharging => 'الدينامو يشحن';

  @override
  String get voltageKoeo => 'الإشعال مفتوح';

  @override
  String get diagnosticsConnectTitle => 'اتصل لفحص أكواد الأعطال';

  @override
  String get diagnosticsConnectBody =>
      'اتصل بمحوّل ELM327 أو فعّل وضع المحاكي التجريبي لقراءة الأعطال المخزنة (03) والمعلّقة (07).';

  @override
  String get scanFaultCodes => 'فحص أكواد الأعطال';

  @override
  String get scanning => 'جارٍ الفحص...';

  @override
  String get clearFaultCodes => 'مسح أكواد الأعطال';

  @override
  String storedCountBadge(int count) {
    return 'المخزنة (03): $count';
  }

  @override
  String pendingCountBadge(int count) {
    return 'المعلّقة (07): $count';
  }

  @override
  String get clearDtcsDialogTitle => 'هل تريد مسح أكواد الأعطال؟';

  @override
  String get clearDtcsDialogBody =>
      'سيؤدي إرسال الأمر Mode 04 إلى مسح جميع الأكواد المخزنة والمعلّقة، وإطفاء لمبة فحص المحرك (MIL)، وإعادة ضبط جاهزية الانبعاثات.\n\nامسح الأكواد فقط بعد تسجيلها أو إتمام الإصلاحات.';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get clearCodesConfirmButton => 'مسح الأكواد (04)';

  @override
  String get dtcsClearedSnackbar => 'تم مسح أكواد الأعطال وإطفاء لمبة المحرك.';

  @override
  String get dtcsClearFailedSnackbar => 'تعذر مسح أكواد الأعطال.';

  @override
  String get readyToScanTitle => 'جاهز لفحص وحدة التحكم';

  @override
  String get readyToScanBody =>
      'اضغط على \"فحص أكواد الأعطال\" للاستعلام عن أكواد Mode 03 المخزنة وMode 07 المعلّقة.';

  @override
  String get noFaultCodesTitle => 'لم يتم العثور على أكواد أعطال';

  @override
  String get noFaultCodesBody =>
      'لم يُرجع كل من Mode 03 (المخزنة) وMode 07 (المعلّقة) أي أعطال نشطة.';

  @override
  String get storedFaultCodesHeader => 'أكواد الأعطال المخزنة (Mode 03)';

  @override
  String get pendingFaultCodesHeader => 'أكواد الأعطال المعلّقة (Mode 07)';

  @override
  String get dtcCategoryPowertrain => 'مجموعة الحركة';

  @override
  String get dtcCategoryPowertrainSub => 'المحرك، ناقل الحركة والانبعاثات';

  @override
  String get dtcCategoryChassis => 'الهيكل والشاصيه';

  @override
  String get dtcCategoryChassisSub => 'نظام ABS، التوجيه والتعليق';

  @override
  String get dtcCategoryBody => 'جسم المركبة';

  @override
  String get dtcCategoryBodySub =>
      'الوسائد الهوائية، التكييف وإلكترونيات المقصورة';

  @override
  String get dtcCategoryNetwork => 'الشبكة والاتصالات';

  @override
  String get dtcCategoryNetworkSub => 'اتصالات ناقل CAN والشبكة';

  @override
  String get tutorialTooltip => 'دليل المبتدئين';

  @override
  String get tutorialTitle => 'دليل البدء السريع للمبتدئين';

  @override
  String get tutorialIntro =>
      'جديد في فحص السيارات؟ اتبع هذه الخطوات البسيطة للاتصال بأمان، وقراءة عدادات المحرك الحية، وفحص أكواد الأعطال.';

  @override
  String get tutorialStep1Title => '١. توصيل وإقران المحوّل';

  @override
  String get tutorialStep1Body =>
      'ابحث عن منفذ OBD-II ذي 16 دبوسًا أسفل عجلة القيادة، وصّل محوّل ELM327 v1.5، ثم أدر مفتاح الإشعال إلى وضع ON. قم بإقران \"OBDII\" من إعدادات بلوتوث أندرويد (الرمز السري عادةً 1234 أو 0000).';

  @override
  String get tutorialStep2Title => '٢. الاتصال واختيار البروتوكول';

  @override
  String get tutorialStep2Body =>
      'اترك بروتوكول ناقل OBD-II على الوضع التلقائي (ATSP0) لمعظم السيارات، ثم اضغط اتصال بجانب OBDII. إذا تعذر الاتصال جرب CAN 500k (سيارات 2008+) أو KWP سريع.';

  @override
  String get tutorialStep3Title => '٣. قراءة لوحة القيادة الحية';

  @override
  String get tutorialStep3Body =>
      'حرارة التبريد الطبيعية بعد التسخين هي 85–98 °م (أكثر من 105 °م تعني ارتفاع الحرارة). جهد البطارية يكون ~12.8V عند الإشعال و13.5–14.5V أثناء عمل المحرك.';

  @override
  String get tutorialStep4Title => '٤. فحص وفهم أكواد الأعطال';

  @override
  String get tutorialStep4Body =>
      'في تبويب الأعطال، اضغط فحص أكواد الأعطال. تبدأ الأكواد بحرف P (مجموعة الحركة)، C (الهيكل)، B (جسم المركبة)، أو U (الشبكة). احفظ الأكواد دائمًا قبل مسحها.';

  @override
  String get tutorialStep5Title => '٥. التجربة دون سيارة في أي وقت';

  @override
  String get tutorialStep5Body =>
      'لست داخل سيارتك الآن؟ فعّل وضع المحاكي التجريبي من تبويب الاتصال (أو اضغط الزر أدناه) لتجربة قراءة دوران المحرك والسرعة والجهد والأعطال الافتراضية بأمان.';

  @override
  String get tutorialTryDemoButton => 'تشغيل المحاكي التجريبي';

  @override
  String get tutorialGotItButton => 'حسنًا، فهمت';
}

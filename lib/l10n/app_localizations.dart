import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'OBDrix'**
  String get appTitle;

  /// No description provided for @navConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get navConnect;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get navDiagnostics;

  /// No description provided for @navTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get navTerminal;

  /// No description provided for @statusDemoActive.
  ///
  /// In en, this message translates to:
  /// **'Demo Active'**
  String get statusDemoActive;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @demoSimulatorMode.
  ///
  /// In en, this message translates to:
  /// **'Demo Simulator Mode'**
  String get demoSimulatorMode;

  /// No description provided for @demoSimulatorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simulate an ELM327 v1.5 adapter with live RPM, speed, voltage & DTCs'**
  String get demoSimulatorSubtitle;

  /// No description provided for @simulatedVehicleState.
  ///
  /// In en, this message translates to:
  /// **'Simulated Vehicle State'**
  String get simulatedVehicleState;

  /// No description provided for @koeoVoltage.
  ///
  /// In en, this message translates to:
  /// **'KOEO 12.8V'**
  String get koeoVoltage;

  /// No description provided for @runningVoltage.
  ///
  /// In en, this message translates to:
  /// **'Running 14.2V'**
  String get runningVoltage;

  /// No description provided for @obdBusProtocol.
  ///
  /// In en, this message translates to:
  /// **'OBD-II Bus Protocol'**
  String get obdBusProtocol;

  /// No description provided for @protocolAutoShort.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get protocolAutoShort;

  /// No description provided for @protocolAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get protocolAutoLabel;

  /// No description provided for @protocolAutoDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatic protocol detection (ATSP0)'**
  String get protocolAutoDescription;

  /// No description provided for @protocolCanShort.
  ///
  /// In en, this message translates to:
  /// **'CAN 500k'**
  String get protocolCanShort;

  /// No description provided for @protocolCanLabel.
  ///
  /// In en, this message translates to:
  /// **'CAN 11-bit 500k'**
  String get protocolCanLabel;

  /// No description provided for @protocolCanDescription.
  ///
  /// In en, this message translates to:
  /// **'ISO 15765-4 CAN 11-bit 500 kbaud (ATSP6)'**
  String get protocolCanDescription;

  /// No description provided for @protocolKwpShort.
  ///
  /// In en, this message translates to:
  /// **'KWP Fast'**
  String get protocolKwpShort;

  /// No description provided for @protocolKwpLabel.
  ///
  /// In en, this message translates to:
  /// **'KWP Fast Init'**
  String get protocolKwpLabel;

  /// No description provided for @protocolKwpDescription.
  ///
  /// In en, this message translates to:
  /// **'ISO 14230-4 KWP fast init (ATSP4)'**
  String get protocolKwpDescription;

  /// No description provided for @btPermissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Permissions Required'**
  String get btPermissionsRequired;

  /// No description provided for @btPermissionsFallback.
  ///
  /// In en, this message translates to:
  /// **'Grant Classic Bluetooth permissions to discover and connect to your OBDII adapter.'**
  String get btPermissionsFallback;

  /// No description provided for @grantPermissions.
  ///
  /// In en, this message translates to:
  /// **'Grant Permissions'**
  String get grantPermissions;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open App Settings'**
  String get openAppSettings;

  /// No description provided for @simulatedPairedAdapters.
  ///
  /// In en, this message translates to:
  /// **'Simulated Paired Adapters'**
  String get simulatedPairedAdapters;

  /// No description provided for @pairedBtDevices.
  ///
  /// In en, this message translates to:
  /// **'Paired Classic Bluetooth Devices'**
  String get pairedBtDevices;

  /// No description provided for @refreshPairedDevicesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh paired devices'**
  String get refreshPairedDevicesTooltip;

  /// No description provided for @noPairedDevicesMessage.
  ///
  /// In en, this message translates to:
  /// **'No paired Classic Bluetooth devices found.\nPair your \"OBDII\" adapter in Android Bluetooth settings first, or enable Demo Simulator Mode.'**
  String get noPairedDevicesMessage;

  /// No description provided for @unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown Device'**
  String get unknownDevice;

  /// No description provided for @elm327ObdiiBadge.
  ///
  /// In en, this message translates to:
  /// **'ELM327 OBDII'**
  String get elm327ObdiiBadge;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @disconnectButton.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectButton;

  /// No description provided for @rawAtConsole.
  ///
  /// In en, this message translates to:
  /// **'Raw AT Console'**
  String get rawAtConsole;

  /// No description provided for @rawAtConsoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send manual ELM327 commands (CR-terminated)'**
  String get rawAtConsoleSubtitle;

  /// No description provided for @terminalConnectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Connect to an ELM327 adapter or enable Demo Simulator Mode to send manual AT and OBD-II commands.'**
  String get terminalConnectPrompt;

  /// No description provided for @consoleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ATI, ATRV, 010C'**
  String get consoleHint;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendButton;

  /// No description provided for @clearConsoleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear console'**
  String get clearConsoleTooltip;

  /// No description provided for @consoleReadyConnected.
  ///
  /// In en, this message translates to:
  /// **'Ready. Tap a chip or type an AT/OBD command.'**
  String get consoleReadyConnected;

  /// No description provided for @consoleConnectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Connect to an adapter to send raw AT commands.'**
  String get consoleConnectPrompt;

  /// No description provided for @bannerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected: {deviceName}'**
  String bannerConnected(String deviceName);

  /// No description provided for @bannerOpeningSpp.
  ///
  /// In en, this message translates to:
  /// **'Opening Classic Bluetooth SPP...'**
  String get bannerOpeningSpp;

  /// No description provided for @bannerInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing ELM327 Adapter...'**
  String get bannerInitializing;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get pleaseWait;

  /// No description provided for @bannerConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection Failed'**
  String get bannerConnectionFailed;

  /// No description provided for @bannerUnableToReach.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach ELM327 adapter'**
  String get bannerUnableToReach;

  /// No description provided for @bannerDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Adapter Disconnected'**
  String get bannerDisconnected;

  /// No description provided for @bannerDisconnectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a paired OBDII device below or enable Demo Simulator Mode'**
  String get bannerDisconnectedSubtitle;

  /// No description provided for @dashboardNoAdapterTitle.
  ///
  /// In en, this message translates to:
  /// **'No OBD-II Adapter Connected'**
  String get dashboardNoAdapterTitle;

  /// No description provided for @dashboardNoAdapterBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to your ELM327 v1.5 Bluetooth adapter or launch Demo Simulator Mode to stream live engine telemetry.'**
  String get dashboardNoAdapterBody;

  /// No description provided for @goToConnect.
  ///
  /// In en, this message translates to:
  /// **'Go to Connect'**
  String get goToConnect;

  /// No description provided for @tryDemoSimulator.
  ///
  /// In en, this message translates to:
  /// **'Try Demo Simulator'**
  String get tryDemoSimulator;

  /// No description provided for @pollingActive.
  ///
  /// In en, this message translates to:
  /// **'Sequential Polling Active • {protocol}'**
  String pollingActive(String protocol);

  /// No description provided for @pollingPaused.
  ///
  /// In en, this message translates to:
  /// **'Polling Paused'**
  String get pollingPaused;

  /// No description provided for @engineOnButton.
  ///
  /// In en, this message translates to:
  /// **'Engine On'**
  String get engineOnButton;

  /// No description provided for @koeoButton.
  ///
  /// In en, this message translates to:
  /// **'KOEO'**
  String get koeoButton;

  /// No description provided for @pidEngineRpm.
  ///
  /// In en, this message translates to:
  /// **'Engine RPM'**
  String get pidEngineRpm;

  /// No description provided for @unitRpm.
  ///
  /// In en, this message translates to:
  /// **'rpm'**
  String get unitRpm;

  /// No description provided for @pidVehicleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Speed'**
  String get pidVehicleSpeed;

  /// No description provided for @unitKmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get unitKmh;

  /// No description provided for @pidCoolantTemp.
  ///
  /// In en, this message translates to:
  /// **'Coolant Temp'**
  String get pidCoolantTemp;

  /// No description provided for @unitCelsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get unitCelsius;

  /// No description provided for @pidBatteryVoltage.
  ///
  /// In en, this message translates to:
  /// **'Battery Voltage'**
  String get pidBatteryVoltage;

  /// No description provided for @unitVolts.
  ///
  /// In en, this message translates to:
  /// **'V'**
  String get unitVolts;

  /// No description provided for @pidEngineLoad.
  ///
  /// In en, this message translates to:
  /// **'Engine Load'**
  String get pidEngineLoad;

  /// No description provided for @unitPercent.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get unitPercent;

  /// No description provided for @pidThrottlePosition.
  ///
  /// In en, this message translates to:
  /// **'Throttle Pos'**
  String get pidThrottlePosition;

  /// No description provided for @intakeAndFuelTrimTitle.
  ///
  /// In en, this message translates to:
  /// **'Intake & Fuel Trim Telemetry'**
  String get intakeAndFuelTrimTitle;

  /// No description provided for @pidIntakeAirLabel.
  ///
  /// In en, this message translates to:
  /// **'Intake Air (010F)'**
  String get pidIntakeAirLabel;

  /// No description provided for @pidStftLabel.
  ///
  /// In en, this message translates to:
  /// **'STFT B1 (0106)'**
  String get pidStftLabel;

  /// No description provided for @pidLtftLabel.
  ///
  /// In en, this message translates to:
  /// **'LTFT B1 (0107)'**
  String get pidLtftLabel;

  /// No description provided for @waitingForEcu.
  ///
  /// In en, this message translates to:
  /// **'Waiting for ECU'**
  String get waitingForEcu;

  /// No description provided for @coolantOverheating.
  ///
  /// In en, this message translates to:
  /// **'Overheating'**
  String get coolantOverheating;

  /// No description provided for @coolantNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal operating'**
  String get coolantNormal;

  /// No description provided for @coolantWarmingUp.
  ///
  /// In en, this message translates to:
  /// **'Warming up'**
  String get coolantWarmingUp;

  /// No description provided for @readingAtrv.
  ///
  /// In en, this message translates to:
  /// **'Reading ATRV'**
  String get readingAtrv;

  /// No description provided for @voltageLow.
  ///
  /// In en, this message translates to:
  /// **'Low battery'**
  String get voltageLow;

  /// No description provided for @voltageCharging.
  ///
  /// In en, this message translates to:
  /// **'Alternator charging'**
  String get voltageCharging;

  /// No description provided for @voltageKoeo.
  ///
  /// In en, this message translates to:
  /// **'Ignition on (KOEO)'**
  String get voltageKoeo;

  /// No description provided for @diagnosticsConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to Scan Fault Codes'**
  String get diagnosticsConnectTitle;

  /// No description provided for @diagnosticsConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to your ELM327 adapter or enable Demo Simulator Mode to read stored (03) and pending (07) DTCs.'**
  String get diagnosticsConnectBody;

  /// No description provided for @scanFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Scan Fault Codes'**
  String get scanFaultCodes;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @clearFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Clear Fault Codes'**
  String get clearFaultCodes;

  /// No description provided for @storedCountBadge.
  ///
  /// In en, this message translates to:
  /// **'Stored (03): {count}'**
  String storedCountBadge(int count);

  /// No description provided for @pendingCountBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending (07): {count}'**
  String pendingCountBadge(int count);

  /// No description provided for @clearDtcsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Fault Codes?'**
  String get clearDtcsDialogTitle;

  /// No description provided for @clearDtcsDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Sending Mode 04 will clear all stored and pending DTCs, turn off the Check Engine Light (MIL), and reset emission readiness monitors.\n\nOnly clear codes after recording them or completing repairs.'**
  String get clearDtcsDialogBody;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @clearCodesConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Codes (04)'**
  String get clearCodesConfirmButton;

  /// No description provided for @dtcsClearedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Fault codes cleared and MIL reset.'**
  String get dtcsClearedSnackbar;

  /// No description provided for @dtcsClearFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear fault codes.'**
  String get dtcsClearFailedSnackbar;

  /// No description provided for @readyToScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Scan ECU'**
  String get readyToScanTitle;

  /// No description provided for @readyToScanBody.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Scan Fault Codes\" to query Mode 03 stored and Mode 07 pending DTCs.'**
  String get readyToScanBody;

  /// No description provided for @noFaultCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'No Fault Codes Detected'**
  String get noFaultCodesTitle;

  /// No description provided for @noFaultCodesBody.
  ///
  /// In en, this message translates to:
  /// **'Both Mode 03 (stored) and Mode 07 (pending) returned zero active DTCs.'**
  String get noFaultCodesBody;

  /// No description provided for @storedFaultCodesHeader.
  ///
  /// In en, this message translates to:
  /// **'Stored Fault Codes (Mode 03)'**
  String get storedFaultCodesHeader;

  /// No description provided for @pendingFaultCodesHeader.
  ///
  /// In en, this message translates to:
  /// **'Pending Fault Codes (Mode 07)'**
  String get pendingFaultCodesHeader;

  /// No description provided for @dtcCategoryPowertrain.
  ///
  /// In en, this message translates to:
  /// **'Powertrain'**
  String get dtcCategoryPowertrain;

  /// No description provided for @dtcCategoryPowertrainSub.
  ///
  /// In en, this message translates to:
  /// **'Engine, transmission & emissions'**
  String get dtcCategoryPowertrainSub;

  /// No description provided for @dtcCategoryChassis.
  ///
  /// In en, this message translates to:
  /// **'Chassis'**
  String get dtcCategoryChassis;

  /// No description provided for @dtcCategoryChassisSub.
  ///
  /// In en, this message translates to:
  /// **'ABS, steering & suspension'**
  String get dtcCategoryChassisSub;

  /// No description provided for @dtcCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get dtcCategoryBody;

  /// No description provided for @dtcCategoryBodySub.
  ///
  /// In en, this message translates to:
  /// **'Airbags, climate & interior electronics'**
  String get dtcCategoryBodySub;

  /// No description provided for @dtcCategoryNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get dtcCategoryNetwork;

  /// No description provided for @dtcCategoryNetworkSub.
  ///
  /// In en, this message translates to:
  /// **'CAN / vehicle bus communication'**
  String get dtcCategoryNetworkSub;

  /// No description provided for @tutorialTooltip.
  ///
  /// In en, this message translates to:
  /// **'Beginner Guide'**
  String get tutorialTooltip;

  /// No description provided for @tutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner\'\'s Quick Guide'**
  String get tutorialTitle;

  /// No description provided for @tutorialIntro.
  ///
  /// In en, this message translates to:
  /// **'New to car diagnostics? Follow these simple steps to connect safely, read live engine gauges, and check fault codes.'**
  String get tutorialIntro;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Plug In & Pair Your Adapter'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Locate the 16-pin OBD-II port under the steering wheel, plug in your ELM327 v1.5 adapter, and turn the ignition key ON. Pair \"OBDII\" in Android Bluetooth settings (PIN is usually 1234 or 0000).'**
  String get tutorialStep1Body;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Connect & Choose Protocol'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Keep OBD-II Bus Protocol on Auto (ATSP0) for most cars, then tap Connect on OBDII. If Auto fails, try CAN 500k (2008+ cars) or KWP Fast (older vehicles).'**
  String get tutorialStep2Body;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Read Your Live Dashboard'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Normal warmed-up Coolant Temp is 85–98 °C (≥105 °C means overheating). Battery Voltage reads ~12.8V with ignition on and 13.5–14.5V while the engine is running.'**
  String get tutorialStep3Body;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Scan & Understand Fault Codes'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep4Body.
  ///
  /// In en, this message translates to:
  /// **'In Diagnostics, tap Scan Fault Codes. Codes start with P (Powertrain), C (Chassis), B (Body), or U (Network). Always save or screenshot your codes before tapping Clear Fault Codes.'**
  String get tutorialStep4Body;

  /// No description provided for @tutorialStep5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Practice Offline Anytime'**
  String get tutorialStep5Title;

  /// No description provided for @tutorialStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Not sitting in your car? Enable Demo Simulator Mode on the Connect tab (or tap below) to explore live RPM, speed, voltage, and sample fault codes safely.'**
  String get tutorialStep5Body;

  /// No description provided for @tutorialTryDemoButton.
  ///
  /// In en, this message translates to:
  /// **'Launch Demo Simulator'**
  String get tutorialTryDemoButton;

  /// No description provided for @tutorialGotItButton.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get tutorialGotItButton;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OBDrix';

  @override
  String get navConnect => 'Connect';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navDiagnostics => 'Diagnostics';

  @override
  String get navTerminal => 'Terminal';

  @override
  String get statusDemoActive => 'Demo Active';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusConnected => 'Connected';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get demoSimulatorMode => 'Demo Simulator Mode';

  @override
  String get demoSimulatorSubtitle =>
      'Simulate an ELM327 v1.5 adapter with live RPM, speed, voltage & DTCs';

  @override
  String get simulatedVehicleState => 'Simulated Vehicle State';

  @override
  String get koeoVoltage => 'KOEO 12.8V';

  @override
  String get runningVoltage => 'Running 14.2V';

  @override
  String get obdBusProtocol => 'OBD-II Bus Protocol';

  @override
  String get protocolAutoShort => 'Auto';

  @override
  String get protocolAutoLabel => 'Auto';

  @override
  String get protocolAutoDescription => 'Automatic protocol detection (ATSP0)';

  @override
  String get protocolCanShort => 'CAN 500k';

  @override
  String get protocolCanLabel => 'CAN 11-bit 500k';

  @override
  String get protocolCanDescription =>
      'ISO 15765-4 CAN 11-bit 500 kbaud (ATSP6)';

  @override
  String get protocolKwpShort => 'KWP Fast';

  @override
  String get protocolKwpLabel => 'KWP Fast Init';

  @override
  String get protocolKwpDescription => 'ISO 14230-4 KWP fast init (ATSP4)';

  @override
  String get btPermissionsRequired => 'Bluetooth Permissions Required';

  @override
  String get btPermissionsFallback =>
      'Grant Classic Bluetooth permissions to discover and connect to your OBDII adapter.';

  @override
  String get grantPermissions => 'Grant Permissions';

  @override
  String get openAppSettings => 'Open App Settings';

  @override
  String get simulatedPairedAdapters => 'Simulated Paired Adapters';

  @override
  String get pairedBtDevices => 'Paired Classic Bluetooth Devices';

  @override
  String get refreshPairedDevicesTooltip => 'Refresh paired devices';

  @override
  String get noPairedDevicesMessage =>
      'No paired Classic Bluetooth devices found.\nPair your \"OBDII\" adapter in Android Bluetooth settings first, or enable Demo Simulator Mode.';

  @override
  String get unknownDevice => 'Unknown Device';

  @override
  String get elm327ObdiiBadge => 'ELM327 OBDII';

  @override
  String get connectButton => 'Connect';

  @override
  String get disconnectButton => 'Disconnect';

  @override
  String get rawAtConsole => 'Raw AT Console';

  @override
  String get rawAtConsoleSubtitle =>
      'Send manual ELM327 commands (CR-terminated)';

  @override
  String get terminalConnectPrompt =>
      'Connect to an ELM327 adapter or enable Demo Simulator Mode to send manual AT and OBD-II commands.';

  @override
  String get consoleHint => 'e.g. ATI, ATRV, 010C';

  @override
  String get sendButton => 'Send';

  @override
  String get clearConsoleTooltip => 'Clear console';

  @override
  String get consoleReadyConnected =>
      'Ready. Tap a chip or type an AT/OBD command.';

  @override
  String get consoleConnectPrompt =>
      'Connect to an adapter to send raw AT commands.';

  @override
  String bannerConnected(String deviceName) {
    return 'Connected: $deviceName';
  }

  @override
  String get bannerOpeningSpp => 'Opening Classic Bluetooth SPP...';

  @override
  String get bannerInitializing => 'Initializing ELM327 Adapter...';

  @override
  String get pleaseWait => 'Please wait';

  @override
  String get bannerConnectionFailed => 'Connection Failed';

  @override
  String get bannerUnableToReach => 'Unable to reach ELM327 adapter';

  @override
  String get bannerDisconnected => 'Adapter Disconnected';

  @override
  String get bannerDisconnectedSubtitle =>
      'Select a paired OBDII device below or enable Demo Simulator Mode';

  @override
  String get dashboardNoAdapterTitle => 'No OBD-II Adapter Connected';

  @override
  String get dashboardNoAdapterBody =>
      'Connect to your ELM327 v1.5 Bluetooth adapter or launch Demo Simulator Mode to stream live engine telemetry.';

  @override
  String get goToConnect => 'Go to Connect';

  @override
  String get tryDemoSimulator => 'Try Demo Simulator';

  @override
  String pollingActive(String protocol) {
    return 'Sequential Polling Active • $protocol';
  }

  @override
  String get pollingPaused => 'Polling Paused';

  @override
  String get engineOnButton => 'Engine On';

  @override
  String get koeoButton => 'KOEO';

  @override
  String get pidEngineRpm => 'Engine RPM';

  @override
  String get unitRpm => 'rpm';

  @override
  String get pidVehicleSpeed => 'Vehicle Speed';

  @override
  String get unitKmh => 'km/h';

  @override
  String get pidCoolantTemp => 'Coolant Temp';

  @override
  String get unitCelsius => '°C';

  @override
  String get pidBatteryVoltage => 'Battery Voltage';

  @override
  String get unitVolts => 'V';

  @override
  String get pidEngineLoad => 'Engine Load';

  @override
  String get unitPercent => '%';

  @override
  String get pidThrottlePosition => 'Throttle Pos';

  @override
  String get intakeAndFuelTrimTitle => 'Intake & Fuel Trim Telemetry';

  @override
  String get pidIntakeAirLabel => 'Intake Air (010F)';

  @override
  String get pidStftLabel => 'STFT B1 (0106)';

  @override
  String get pidLtftLabel => 'LTFT B1 (0107)';

  @override
  String get waitingForEcu => 'Waiting for ECU';

  @override
  String get coolantOverheating => 'Overheating';

  @override
  String get coolantNormal => 'Normal operating';

  @override
  String get coolantWarmingUp => 'Warming up';

  @override
  String get readingAtrv => 'Reading ATRV';

  @override
  String get voltageLow => 'Low battery';

  @override
  String get voltageCharging => 'Alternator charging';

  @override
  String get voltageKoeo => 'Ignition on (KOEO)';

  @override
  String get diagnosticsConnectTitle => 'Connect to Scan Fault Codes';

  @override
  String get diagnosticsConnectBody =>
      'Connect to your ELM327 adapter or enable Demo Simulator Mode to read stored (03) and pending (07) DTCs.';

  @override
  String get scanFaultCodes => 'Scan Fault Codes';

  @override
  String get scanning => 'Scanning...';

  @override
  String get clearFaultCodes => 'Clear Fault Codes';

  @override
  String storedCountBadge(int count) {
    return 'Stored (03): $count';
  }

  @override
  String pendingCountBadge(int count) {
    return 'Pending (07): $count';
  }

  @override
  String get clearDtcsDialogTitle => 'Clear Fault Codes?';

  @override
  String get clearDtcsDialogBody =>
      'Sending Mode 04 will clear all stored and pending DTCs, turn off the Check Engine Light (MIL), and reset emission readiness monitors.\n\nOnly clear codes after recording them or completing repairs.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get clearCodesConfirmButton => 'Clear Codes (04)';

  @override
  String get dtcsClearedSnackbar => 'Fault codes cleared and MIL reset.';

  @override
  String get dtcsClearFailedSnackbar => 'Failed to clear fault codes.';

  @override
  String get readyToScanTitle => 'Ready to Scan ECU';

  @override
  String get readyToScanBody =>
      'Tap \"Scan Fault Codes\" to query Mode 03 stored and Mode 07 pending DTCs.';

  @override
  String get noFaultCodesTitle => 'No Fault Codes Detected';

  @override
  String get noFaultCodesBody =>
      'Both Mode 03 (stored) and Mode 07 (pending) returned zero active DTCs.';

  @override
  String get storedFaultCodesHeader => 'Stored Fault Codes (Mode 03)';

  @override
  String get pendingFaultCodesHeader => 'Pending Fault Codes (Mode 07)';

  @override
  String get dtcCategoryPowertrain => 'Powertrain';

  @override
  String get dtcCategoryPowertrainSub => 'Engine, transmission & emissions';

  @override
  String get dtcCategoryChassis => 'Chassis';

  @override
  String get dtcCategoryChassisSub => 'ABS, steering & suspension';

  @override
  String get dtcCategoryBody => 'Body';

  @override
  String get dtcCategoryBodySub => 'Airbags, climate & interior electronics';

  @override
  String get dtcCategoryNetwork => 'Network';

  @override
  String get dtcCategoryNetworkSub => 'CAN / vehicle bus communication';

  @override
  String get tutorialTooltip => 'Beginner Guide';

  @override
  String get tutorialTitle => 'Beginner\'s Quick Guide';

  @override
  String get tutorialIntro =>
      'New to car diagnostics? Follow these simple steps to connect safely, read live engine gauges, and check fault codes.';

  @override
  String get tutorialStep1Title => '1. Plug In & Pair Your Adapter';

  @override
  String get tutorialStep1Body =>
      'Locate the 16-pin OBD-II port under the steering wheel, plug in your ELM327 v1.5 adapter, and turn the ignition key ON. Pair \"OBDII\" in Android Bluetooth settings (PIN is usually 1234 or 0000).';

  @override
  String get tutorialStep2Title => '2. Connect & Choose Protocol';

  @override
  String get tutorialStep2Body =>
      'Keep OBD-II Bus Protocol on Auto (ATSP0) for most cars, then tap Connect on OBDII. If Auto fails, try CAN 500k (2008+ cars) or KWP Fast (older vehicles).';

  @override
  String get tutorialStep3Title => '3. Read Your Live Dashboard';

  @override
  String get tutorialStep3Body =>
      'Normal warmed-up Coolant Temp is 85–98 °C (≥105 °C means overheating). Battery Voltage reads ~12.8V with ignition on and 13.5–14.5V while the engine is running.';

  @override
  String get tutorialStep4Title => '4. Scan & Understand Fault Codes';

  @override
  String get tutorialStep4Body =>
      'In Diagnostics, tap Scan Fault Codes. Codes start with P (Powertrain), C (Chassis), B (Body), or U (Network). Always save or screenshot your codes before tapping Clear Fault Codes.';

  @override
  String get tutorialStep5Title => '5. Practice Offline Anytime';

  @override
  String get tutorialStep5Body =>
      'Not sitting in your car? Enable Demo Simulator Mode on the Connect tab (or tap below) to explore live RPM, speed, voltage, and sample fault codes safely.';

  @override
  String get tutorialTryDemoButton => 'Launch Demo Simulator';

  @override
  String get tutorialGotItButton => 'Got It';
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/bluetooth_device_info.dart';
import '../models/console_entry.dart';
import '../models/dtc_code.dart';
import '../models/obd_protocol.dart';
import '../models/obd_telemetry.dart';
import '../services/elm327_bluetooth_client.dart';
import '../services/mock_elm327_client.dart';
import '../services/obd_exceptions.dart';
import '../services/obd_protocol_service.dart';
import '../services/obd_transport.dart';
import '../services/permission_service.dart';

enum ObdConnectionStatus {
  disconnected,
  connecting,
  initializing,
  connected,
  error,
}

/// Application state controller coordinating Bluetooth transport, ELM327
/// initialization, sequential live PID polling, DTC scans, and raw AT console.
class ObdController extends ChangeNotifier {
  ObdController({
    ObdTransport Function()? realTransportFactory,
    MockElm327Client Function()? mockTransportFactory,
    PermissionService? permissionService,
  })  : _realTransportFactory =
            realTransportFactory ?? Elm327BluetoothClient.new,
        _mockTransportFactory = mockTransportFactory ?? MockElm327Client.new,
        _permissionService = permissionService ?? PermissionService() {
    _initTransport();
  }

  final ObdTransport Function() _realTransportFactory;
  final MockElm327Client Function() _mockTransportFactory;
  final PermissionService _permissionService;

  ObdTransport? _transport;
  ObdProtocolService? _protocolService;
  StreamSubscription<bool>? _connectionSub;

  bool _demoMode = false;
  bool _mockEngineRunning = true;
  Locale? _localeOverride;
  ObdProtocol _selectedProtocol = ObdProtocol.auto;
  ObdConnectionStatus _connectionStatus = ObdConnectionStatus.disconnected;
  String? _adapterVersion;
  String? _statusMessage;
  String? _errorMessage;
  bool _permissionsGranted = true;
  bool _permissionsPermanentlyDenied = false;

  List<BluetoothDeviceInfo> _pairedDevices = const [];
  bool _isLoadingDevices = false;
  BluetoothDeviceInfo? _connectedDevice;

  ObdLiveTelemetry _telemetry = const ObdLiveTelemetry();
  bool _pollingRequested = false;
  bool _isPollingLoopRunning = false;
  int _pollGeneration = 0;
  Timer? _interCycleTimer;
  Completer<void>? _interCycleCompleter;

  List<DtcCode> _storedDtcs = const [];
  List<DtcCode> _pendingDtcs = const [];
  bool _isScanningDtcs = false;
  bool _isClearingDtcs = false;
  String? _dtcError;
  DateTime? _lastDtcScanTime;

  final List<ConsoleEntry> _consoleHistory = [];
  bool _isSendingConsoleCommand = false;
  bool _disposed = false;

  // Getters
  bool get demoMode => _demoMode;
  bool get mockEngineRunning => _mockEngineRunning;
  Locale? get localeOverride => _localeOverride;
  ObdProtocol get selectedProtocol => _selectedProtocol;
  ObdConnectionStatus get connectionStatus => _connectionStatus;
  bool get isConnected =>
      _connectionStatus == ObdConnectionStatus.connected &&
      (_transport?.isConnected ?? false);
  bool get isBusyConnecting =>
      _connectionStatus == ObdConnectionStatus.connecting ||
      _connectionStatus == ObdConnectionStatus.initializing;
  String? get adapterVersion => _adapterVersion;
  String? get statusMessage => _statusMessage;
  String? get errorMessage => _errorMessage;
  bool get permissionsGranted => _permissionsGranted;
  bool get permissionsPermanentlyDenied => _permissionsPermanentlyDenied;
  List<BluetoothDeviceInfo> get pairedDevices => _pairedDevices;
  bool get isLoadingDevices => _isLoadingDevices;
  BluetoothDeviceInfo? get connectedDevice => _connectedDevice;

  ObdLiveTelemetry get telemetry => _telemetry;
  bool get isPolling => _pollingRequested && isConnected;

  List<DtcCode> get storedDtcs => _storedDtcs;
  List<DtcCode> get pendingDtcs => _pendingDtcs;
  int get totalDtcCount => _storedDtcs.length + _pendingDtcs.length;
  bool get isScanningDtcs => _isScanningDtcs;
  bool get isClearingDtcs => _isClearingDtcs;
  String? get dtcError => _dtcError;
  DateTime? get lastDtcScanTime => _lastDtcScanTime;

  List<ConsoleEntry> get consoleHistory => List.unmodifiable(_consoleHistory);
  bool get isSendingConsoleCommand => _isSendingConsoleCommand;

  void _initTransport() {
    _connectionSub?.cancel();
    final oldTransport = _transport;
    if (oldTransport != null) {
      unawaited(oldTransport.dispose());
    }

    final transport = _demoMode
        ? (_mockTransportFactory()..engineRunning = _mockEngineRunning)
        : _realTransportFactory();

    _transport = transport;
    _protocolService = ObdProtocolService(transport);
    _connectionSub = transport.connectionStateStream.listen((connected) {
      if (!connected &&
          _connectionStatus == ObdConnectionStatus.connected) {
        _handleUnexpectedDisconnect();
      }
    });
  }

  /// Toggles between Classic Bluetooth ELM327 and [MockElm327Client].
  Future<void> setDemoMode(bool enabled) async {
    if (_demoMode == enabled) return;
    await disconnect();
    _demoMode = enabled;
    _errorMessage = null;
    _statusMessage = enabled
        ? 'Demo Simulator Mode active — no hardware adapter needed'
        : null;
    _initTransport();
    await loadPairedDevices(requestPermissions: !enabled);
    _safeNotify();
  }

  /// Updates the active app locale (`null` follows the device system locale).
  void setLocale(Locale? locale) {
    if (_localeOverride == locale) return;
    _localeOverride = locale;
    _safeNotify();
  }

  /// Switches the mock vehicle between Engine Running (`14.2V`) and Ignition
  /// On (`12.8V`, 0 RPM).
  void setMockEngineRunning(bool running) {
    _mockEngineRunning = running;
    final transport = _transport;
    if (transport is MockElm327Client) {
      transport.engineRunning = running;
    }
    _safeNotify();
  }

  /// Selects the ELM327 protocol (`ATSP0`, `ATSP6`, `ATSP4`) and applies it
  /// immediately if already connected.
  Future<void> setProtocol(ObdProtocol protocol) async {
    _selectedProtocol = protocol;
    _safeNotify();

    if (isConnected && _protocolService != null) {
      try {
        await _protocolService!.setProtocol(protocol);
        _statusMessage = 'Protocol set to ${protocol.label}';
        _errorMessage = null;
      } catch (e) {
        _errorMessage = 'Failed to apply ${protocol.atCommand}: $e';
      }
      _safeNotify();
    }
  }

  /// Requests Android runtime Bluetooth permissions (when not in demo mode)
  /// and loads paired Classic Bluetooth devices sorted with `OBDII` first.
  Future<void> loadPairedDevices({bool requestPermissions = true}) async {
    if (_isLoadingDevices) return;
    _isLoadingDevices = true;
    _errorMessage = null;
    _safeNotify();

    try {
      if (!_demoMode && requestPermissions) {
        final permResult = await _permissionService.ensureBluetoothPermissions();
        _permissionsGranted = permResult.granted;
        _permissionsPermanentlyDenied = permResult.permanentlyDenied;
        if (!permResult.granted) {
          _errorMessage = permResult.message;
          _pairedDevices = const [];
          return;
        }
      } else if (_demoMode) {
        _permissionsGranted = true;
        _permissionsPermanentlyDenied = false;
      }

      final devices = await _transport!.getPairedDevices();
      final sorted = List<BluetoothDeviceInfo>.from(devices)
        ..sort((a, b) {
          if (a.isExactObdii != b.isExactObdii) {
            return a.isExactObdii ? -1 : 1;
          }
          if (a.isLikelyObdAdapter != b.isLikelyObdAdapter) {
            return a.isLikelyObdAdapter ? -1 : 1;
          }
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      _pairedDevices = sorted;
    } catch (e) {
      _errorMessage = _formatError(e);
    } finally {
      _isLoadingDevices = false;
      _safeNotify();
    }
  }

  Future<void> openPermissionSettings() async {
    await _permissionService.openSettings();
  }

  /// Connects via Classic Bluetooth SPP and runs the full ELM327
  /// initialization sequence (`ATZ` -> `ATE0` -> `ATL0` -> `ATS0` -> `ATSPx`).
  Future<void> connectToDevice(BluetoothDeviceInfo device) async {
    if (isBusyConnecting) return;

    stopPolling();
    _errorMessage = null;
    _adapterVersion = null;
    _connectionStatus = ObdConnectionStatus.connecting;
    _statusMessage = 'Connecting to ${device.name} (${device.address})...';
    _safeNotify();

    try {
      if (!_demoMode) {
        final permResult = await _permissionService.ensureBluetoothPermissions();
        _permissionsGranted = permResult.granted;
        _permissionsPermanentlyDenied = permResult.permanentlyDenied;
        if (!permResult.granted) {
          throw ObdConnectionException(
            permResult.message ?? 'Bluetooth permissions not granted',
          );
        }
      }

      await _transport!.connect(device.address, deviceName: device.name);

      _connectionStatus = ObdConnectionStatus.initializing;
      _statusMessage =
          'Initializing ELM327 (ATZ → ATE0 → ATL0 → ATS0 → ${_selectedProtocol.atCommand})...';
      _safeNotify();

      final version = await _protocolService!.initializeAdapter(
        protocol: _selectedProtocol,
      );

      _adapterVersion = version;
      _connectedDevice = device;
      _connectionStatus = ObdConnectionStatus.connected;
      _statusMessage = 'Connected to ${device.name} • $version';
      _telemetry = const ObdLiveTelemetry();
      _storedDtcs = const [];
      _pendingDtcs = const [];
      _dtcError = null;
      _safeNotify();

      if (_pollingRequested) {
        _startPollingLoop();
      }
    } catch (e) {
      await _transport?.disconnect();
      _connectedDevice = null;
      _adapterVersion = null;
      _connectionStatus = ObdConnectionStatus.error;
      _errorMessage = _formatError(e);
      _statusMessage = null;
      _safeNotify();
    }
  }

  /// Cleanly stops live polling and disconnects from the adapter.
  Future<void> disconnect() async {
    stopPolling();
    await _transport?.disconnect();
    _connectedDevice = null;
    _adapterVersion = null;
    _connectionStatus = ObdConnectionStatus.disconnected;
    _statusMessage = null;
    _safeNotify();
  }

  /// Sends an arbitrary AT or OBD-II command from the raw console.
  Future<void> sendRawConsoleCommand(String rawCommand) async {
    final trimmed = rawCommand.trim();
    if (trimmed.isEmpty) return;
    if (!isConnected && _connectionStatus != ObdConnectionStatus.initializing) {
      _consoleHistory.insert(
        0,
        ConsoleEntry(
          timestamp: DateTime.now(),
          command: trimmed,
          response: 'Not connected to an adapter',
          isError: true,
        ),
      );
      _safeNotify();
      return;
    }

    _isSendingConsoleCommand = true;
    _safeNotify();

    try {
      final response = await _transport!.sendCommand(
        trimmed,
        timeout: const Duration(seconds: 6),
      );
      _appendConsoleEntry(
        ConsoleEntry(
          timestamp: DateTime.now(),
          command: trimmed,
          response: response.isEmpty ? '(empty)' : response,
        ),
      );
    } catch (e) {
      _appendConsoleEntry(
        ConsoleEntry(
          timestamp: DateTime.now(),
          command: trimmed,
          response: _formatError(e),
          isError: true,
        ),
      );
    } finally {
      _isSendingConsoleCommand = false;
      _safeNotify();
    }
  }

  void clearConsole() {
    _consoleHistory.clear();
    _safeNotify();
  }

  void _appendConsoleEntry(ConsoleEntry entry) {
    _consoleHistory.insert(0, entry);
    if (_consoleHistory.length > 100) {
      _consoleHistory.removeRange(100, _consoleHistory.length);
    }
  }

  /// Starts the sequential dashboard PID polling loop.
  void startPolling() {
    _pollingRequested = true;
    if (isConnected && !_isPollingLoopRunning) {
      _startPollingLoop();
    }
    _safeNotify();
  }

  /// Cleanly cancels the sequential dashboard PID polling loop.
  void stopPolling() {
    _pollingRequested = false;
    _pollGeneration++;
    _interCycleTimer?.cancel();
    _interCycleTimer = null;
    if (_interCycleCompleter != null && !_interCycleCompleter!.isCompleted) {
      _interCycleCompleter!.complete();
    }
    _interCycleCompleter = null;
    _safeNotify();
  }

  void _startPollingLoop() {
    if (_isPollingLoopRunning || !isConnected || !_pollingRequested) return;
    final generation = ++_pollGeneration;
    _isPollingLoopRunning = true;
    unawaited(_runSequentialPollLoop(generation));
  }

  Future<void> _runSequentialPollLoop(int generation) async {
    const dashboardPids = [
      ObdPid.engineRpm,
      ObdPid.vehicleSpeed,
      ObdPid.coolantTemp,
      ObdPid.batteryVoltage,
      ObdPid.engineLoad,
      ObdPid.throttlePosition,
      ObdPid.intakeAirTemp,
      ObdPid.shortTermFuelTrim,
      ObdPid.longTermFuelTrim,
    ];

    try {
      while (_pollingRequested &&
          isConnected &&
          generation == _pollGeneration &&
          !_disposed) {
        for (final pid in dashboardPids) {
          if (!_pollingRequested ||
              !isConnected ||
              generation != _pollGeneration ||
              _disposed) {
            break;
          }

          try {
            final value = await _protocolService!.queryPid(pid);
            if (generation != _pollGeneration || _disposed) break;
            _telemetry = _applyPidValue(_telemetry, pid, value);
            _safeNotify();
          } on ObdNoDataException {
            // Some ECUs do not support every optional Mode 01 PID; skip and
            // continue polling remaining active PIDs.
          } on ObdCommandException {
            // Skip unsupported PID negative responses without stopping loop.
          } on ObdTimeoutException {
            // Skip single timed-out PID frame and continue.
          } on ObdConnectionException catch (e) {
            if (generation == _pollGeneration) {
              _errorMessage = e.message;
              _handleUnexpectedDisconnect();
            }
            return;
          }
        }

        if (!_pollingRequested ||
            !isConnected ||
            generation != _pollGeneration ||
            _disposed) {
          break;
        }

        // Yield briefly between full sweeps (especially in instantaneous mock
        // mode) using a cancellable timer rather than a blocking reply wait.
        await _cancellableSweepPause(
          _demoMode
              ? const Duration(milliseconds: 300)
              : const Duration(milliseconds: 50),
        );
      }
    } finally {
      if (generation == _pollGeneration) {
        _isPollingLoopRunning = false;
      } else {
        _isPollingLoopRunning = false;
        if (_pollingRequested && isConnected && !_disposed) {
          _startPollingLoop();
        }
      }
    }
  }

  Future<void> _cancellableSweepPause(Duration duration) {
    final completer = Completer<void>();
    _interCycleCompleter = completer;
    _interCycleTimer?.cancel();
    _interCycleTimer = Timer(duration, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  ObdLiveTelemetry _applyPidValue(
    ObdLiveTelemetry current,
    ObdPid pid,
    double value,
  ) {
    final now = DateTime.now();
    switch (pid) {
      case ObdPid.batteryVoltage:
        return current.copyWith(batteryVoltage: value, updatedAt: now);
      case ObdPid.engineRpm:
        return current.copyWith(rpm: value, updatedAt: now);
      case ObdPid.vehicleSpeed:
        return current.copyWith(speedKmh: value, updatedAt: now);
      case ObdPid.coolantTemp:
        return current.copyWith(coolantTempC: value, updatedAt: now);
      case ObdPid.engineLoad:
        return current.copyWith(engineLoadPercent: value, updatedAt: now);
      case ObdPid.throttlePosition:
        return current.copyWith(throttlePositionPercent: value, updatedAt: now);
      case ObdPid.intakeAirTemp:
        return current.copyWith(intakeAirTempC: value, updatedAt: now);
      case ObdPid.shortTermFuelTrim:
        return current.copyWith(shortTermFuelTrimPercent: value, updatedAt: now);
      case ObdPid.longTermFuelTrim:
        return current.copyWith(longTermFuelTrimPercent: value, updatedAt: now);
    }
  }

  /// Scans stored (Mode `03`) and pending (Mode `07`) fault codes sequentially.
  Future<void> scanDtcs() async {
    if (!isConnected || _isScanningDtcs) return;
    _isScanningDtcs = true;
    _dtcError = null;
    _safeNotify();

    try {
      final stored = await _protocolService!.readStoredDtcs();
      final pending = await _protocolService!.readPendingDtcs();
      _storedDtcs = stored;
      _pendingDtcs = pending;
      _lastDtcScanTime = DateTime.now();
    } catch (e) {
      _dtcError = _formatError(e);
    } finally {
      _isScanningDtcs = false;
      _safeNotify();
    }
  }

  /// Clears stored & pending fault codes via Mode `04` and re-scans.
  Future<bool> clearDtcs() async {
    if (!isConnected || _isClearingDtcs) return false;
    _isClearingDtcs = true;
    _dtcError = null;
    _safeNotify();

    try {
      await _protocolService!.clearDtcs();
      _storedDtcs = const [];
      _pendingDtcs = const [];
      _lastDtcScanTime = DateTime.now();
      return true;
    } catch (e) {
      _dtcError = _formatError(e);
      return false;
    } finally {
      _isClearingDtcs = false;
      _safeNotify();
    }
  }

  void _handleUnexpectedDisconnect() {
    stopPolling();
    _connectedDevice = null;
    _adapterVersion = null;
    _connectionStatus = ObdConnectionStatus.disconnected;
    _statusMessage = 'Adapter disconnected';
    _safeNotify();
  }

  String _formatError(Object error) {
    if (error is ObdException) return error.message;
    return error.toString();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    stopPolling();
    _connectionSub?.cancel();
    unawaited(_transport?.dispose());
    super.dispose();
  }
}

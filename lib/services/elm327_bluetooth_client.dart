import 'dart:async';

import 'package:flutter_bluetooth_classic_serial/flutter_bluetooth_classic.dart';

import '../models/bluetooth_device_info.dart';
import 'elm327_frame_parser.dart';
import 'obd_exceptions.dart';
import 'obd_transport.dart';

/// Backend adapter around [FlutterBluetoothClassic] so serial framing and
/// command queuing can be tested deterministically without hardware.
abstract class BluetoothClassicBackend {
  Stream<BluetoothConnectionState> get onConnectionChanged;
  Stream<BluetoothData> get onDataReceived;

  Future<bool> isBluetoothSupported();
  Future<bool> isBluetoothEnabled();
  Future<bool> enableBluetooth();
  Future<List<BluetoothDevice>> getPairedDevices();
  Future<bool> connect(String address);
  Future<bool> disconnect();
  Future<bool> sendData(List<int> data);
}

class _PluginBluetoothClassicBackend implements BluetoothClassicBackend {
  _PluginBluetoothClassicBackend([FlutterBluetoothClassic? plugin])
      : _plugin = plugin ?? FlutterBluetoothClassic();

  final FlutterBluetoothClassic _plugin;

  @override
  Stream<BluetoothConnectionState> get onConnectionChanged =>
      _plugin.onConnectionChanged;

  @override
  Stream<BluetoothData> get onDataReceived => _plugin.onDataReceived;

  @override
  Future<bool> isBluetoothSupported() => _plugin.isBluetoothSupported();

  @override
  Future<bool> isBluetoothEnabled() => _plugin.isBluetoothEnabled();

  @override
  Future<bool> enableBluetooth() => _plugin.enableBluetooth();

  @override
  Future<List<BluetoothDevice>> getPairedDevices() =>
      _plugin.getPairedDevices();

  @override
  Future<bool> connect(String address) => _plugin.connect(address);

  @override
  Future<bool> disconnect() => _plugin.disconnect();

  @override
  Future<bool> sendData(List<int> data) => _plugin.sendData(data);
}

/// ELM327 v1.5 Classic Bluetooth (SPP / RFCOMM UUID
/// `00001101-0000-1000-8000-00805F9B34FB`) transport client.
class Elm327BluetoothClient implements ObdTransport {
  Elm327BluetoothClient({
    BluetoothClassicBackend? backend,
    this.connectTimeout = const Duration(seconds: 15),
  }) : _backend = backend ?? _PluginBluetoothClassicBackend() {
    _connectionSub = _backend.onConnectionChanged.listen(_handleConnectionEvent);
    _dataSub = _backend.onDataReceived.listen(_handleIncomingData);
  }

  /// Standard Bluetooth Classic Serial Port Profile (SPP) UUID used by ELM327.
  static const String sppUuid = '00001101-0000-1000-8000-00805F9B34FB';

  final BluetoothClassicBackend _backend;
  final Duration connectTimeout;

  final SequentialCommandQueue _queue = SequentialCommandQueue();
  final Elm327FrameBuffer _frameBuffer = Elm327FrameBuffer();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  StreamSubscription<BluetoothConnectionState>? _connectionSub;
  StreamSubscription<BluetoothData>? _dataSub;

  Completer<void>? _pendingConnectCompleter;
  String? _connectingAddress;

  Completer<String>? _activeFrameCompleter;
  String? _activeCommand;

  bool _isConnected = false;
  String? _connectedDeviceName;
  String? _connectedDeviceAddress;
  bool _disposed = false;

  @override
  bool get isConnected => _isConnected;

  @override
  String? get connectedDeviceName => _connectedDeviceName;

  @override
  String? get connectedDeviceAddress => _connectedDeviceAddress;

  @override
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  @override
  Future<List<BluetoothDeviceInfo>> getPairedDevices() async {
    final supported = await _backend.isBluetoothSupported();
    if (!supported) {
      throw const ObdConnectionException(
        'Bluetooth Classic is not supported on this device',
      );
    }

    final enabled = await _backend.isBluetoothEnabled();
    if (!enabled) {
      final requested = await _backend.enableBluetooth();
      if (!requested) {
        throw const ObdConnectionException(
          'Bluetooth must be turned on to list paired OBD-II adapters',
        );
      }
      final nowEnabled = await _backend.isBluetoothEnabled();
      if (!nowEnabled) {
        throw const ObdConnectionException(
          'Please enable Bluetooth and refresh paired devices',
        );
      }
    }

    final devices = await _backend.getPairedDevices();
    return devices
        .map(
          (device) => BluetoothDeviceInfo(
            name: device.name,
            address: device.address,
            paired: device.paired,
          ),
        )
        .toList();
  }

  @override
  Future<void> connect(String address, {String? deviceName}) async {
    if (_disposed) {
      throw const ObdConnectionException('Transport client has been disposed');
    }

    final supported = await _backend.isBluetoothSupported();
    if (!supported) {
      throw const ObdConnectionException(
        'Bluetooth Classic is not supported on this device',
      );
    }

    final enabled = await _backend.isBluetoothEnabled();
    if (!enabled) {
      throw const ObdConnectionException(
        'Bluetooth is disabled. Enable Bluetooth before connecting.',
      );
    }

    if (_isConnected) {
      await disconnect();
    }

    _frameBuffer.clear();
    _connectingAddress = address;
    _connectedDeviceName = deviceName ?? address;
    _connectedDeviceAddress = address;

    final connectCompleter = Completer<void>();
    _pendingConnectCompleter = connectCompleter;

    try {
      final started = await _backend.connect(address);
      if (!started && !connectCompleter.isCompleted) {
        connectCompleter.completeError(
          ObdConnectionException(
            'Failed to initiate SPP connection to $address',
          ),
        );
      }

      await connectCompleter.future.timeout(
        connectTimeout,
        onTimeout: () {
          throw ObdTimeoutException(
            'Timed out connecting to $address via SPP ($sppUuid)',
          );
        },
      );
    } catch (error) {
      _isConnected = false;
      _connectedDeviceAddress = null;
      _connectedDeviceName = null;
      _pendingConnectCompleter = null;
      _connectingAddress = null;
      if (!_connectionStateController.isClosed) {
        _connectionStateController.add(false);
      }
      if (error is ObdException) rethrow;
      throw ObdConnectionException('Bluetooth connect failed: $error');
    } finally {
      _pendingConnectCompleter = null;
      _connectingAddress = null;
    }
  }

  @override
  Future<void> disconnect() async {
    _failActiveCommand(
      const ObdConnectionException('Disconnected from OBD-II adapter'),
    );
    _queue.cancelAll(
      const ObdConnectionException('Disconnected from OBD-II adapter'),
    );
    _frameBuffer.clear();

    final wasConnected = _isConnected;
    _isConnected = false;
    _connectedDeviceAddress = null;
    _connectedDeviceName = null;

    try {
      await _backend.disconnect();
    } catch (_) {
      // Ignore socket close errors during teardown.
    }

    if (wasConnected && !_connectionStateController.isClosed) {
      _connectionStateController.add(false);
    }
  }

  @override
  Future<String> sendCommand(
    String command, {
    Duration timeout = const Duration(seconds: 5),
  }) {
    if (!_isConnected) {
      return Future.error(
        const ObdConnectionException('Not connected to an ELM327 adapter'),
      );
    }

    return _queue.enqueue(
      command,
      timeout: timeout,
      executor: _executeCommand,
    );
  }

  Future<String> _executeCommand(String command, Duration timeout) async {
    if (!_isConnected) {
      throw const ObdConnectionException('Not connected to an ELM327 adapter');
    }

    final payload = encodeElm327Command(command);
    _frameBuffer.clear();

    final completer = Completer<String>();
    _activeFrameCompleter = completer;
    _activeCommand = command;

    Timer? timer;
    timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        _activeFrameCompleter = null;
        _activeCommand = null;
        _frameBuffer.clear();
        completer.completeError(
          ObdTimeoutException(
            'ELM327 command "${command.trim()}" timed out after '
            '${timeout.inMilliseconds}ms waiting for ">"',
          ),
        );
      }
    });

    try {
      final sent = await _backend.sendData(payload);
      if (!sent && !completer.isCompleted) {
        throw ObdConnectionException(
          'Bluetooth write failed for command "${command.trim()}"',
        );
      }
      final frame = await completer.future;
      validateElm327Response(frame);
      return frame;
    } finally {
      timer.cancel();
      if (identical(_activeFrameCompleter, completer)) {
        _activeFrameCompleter = null;
        _activeCommand = null;
      }
    }
  }

  void _handleConnectionEvent(BluetoothConnectionState event) {
    final pendingCompleter = _pendingConnectCompleter;
    final matchesPending = pendingCompleter != null &&
        !pendingCompleter.isCompleted &&
        (_connectingAddress == null ||
            event.deviceAddress.isEmpty ||
            event.deviceAddress.toUpperCase() ==
                _connectingAddress!.toUpperCase());

    if (matchesPending) {
      if (event.isConnected) {
        _isConnected = true;
        _connectedDeviceAddress =
            event.deviceAddress.isNotEmpty ? event.deviceAddress : _connectingAddress;
        if (!_connectionStateController.isClosed) {
          _connectionStateController.add(true);
        }
        pendingCompleter.complete();
      } else {
        _isConnected = false;
        pendingCompleter.completeError(
          ObdConnectionException(
            event.status.isNotEmpty
                ? event.status
                : 'Bluetooth SPP connection refused',
          ),
        );
      }
      return;
    }

    // Handle unexpected link drops after connection is established.
    if (!event.isConnected && _isConnected) {
      _isConnected = false;
      _connectedDeviceAddress = null;
      _connectedDeviceName = null;
      _frameBuffer.clear();
      const disconnectError =
          ObdConnectionException('Bluetooth link disconnected');
      _failActiveCommand(disconnectError);
      _queue.cancelAll(disconnectError);
      if (!_connectionStateController.isClosed) {
        _connectionStateController.add(false);
      }
    }
  }

  void _handleIncomingData(BluetoothData packet) {
    final frames = _frameBuffer.addBytes(packet.data);
    if (frames.isEmpty) return;

    final completer = _activeFrameCompleter;
    if (completer != null && !completer.isCompleted) {
      final command = _activeCommand;
      _activeFrameCompleter = null;
      _activeCommand = null;
      final normalized = Elm327FrameBuffer.normalizeFrame(
        frames.first,
        sentCommand: command,
      );
      completer.complete(normalized);
    }
  }

  void _failActiveCommand(ObdException error) {
    final completer = _activeFrameCompleter;
    if (completer != null && !completer.isCompleted) {
      _activeFrameCompleter = null;
      _activeCommand = null;
      completer.completeError(error);
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await disconnect();
    _queue.dispose();
    await _connectionSub?.cancel();
    await _dataSub?.cancel();
    await _connectionStateController.close();
  }
}

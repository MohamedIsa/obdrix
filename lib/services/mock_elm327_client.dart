import 'dart:async';
import 'dart:math';

import '../models/bluetooth_device_info.dart';
import 'elm327_frame_parser.dart';
import 'obd_exceptions.dart';
import 'obd_transport.dart';

/// Simulated ELM327 v1.5 Classic Bluetooth client for offline testing and demos.
///
/// Produces realistic fluctuating telemetry, responds to standard AT commands,
/// simulates ignition-on (`12.8V`) vs engine-running (`14.2V`) states, and
/// returns sample stored/pending DTCs that can be cleared with Mode `04`.
class MockElm327Client implements ObdTransport {
  MockElm327Client({
    this.engineRunning = true,
    Random? random,
  }) : _random = random ?? Random();

  static const BluetoothDeviceInfo simulatedAdapter = BluetoothDeviceInfo(
    name: 'OBDII',
    address: '00:1D:A5:00:12:34',
    paired: true,
  );

  static const List<BluetoothDeviceInfo> _mockDevices = [
    simulatedAdapter,
    BluetoothDeviceInfo(
      name: 'OBDLink MX+ (Sim)',
      address: '00:04:3E:5A:99:10',
      paired: true,
    ),
  ];

  final Random _random;
  final SequentialCommandQueue _queue = SequentialCommandQueue();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  bool engineRunning;
  bool _isConnected = false;
  String? _connectedName;
  String? _connectedAddress;
  bool _disposed = false;

  // Simulated ELM327 adapter configuration flags
  bool _echo = true;
  bool _linefeeds = true;
  bool _spaces = true;
  String _protocolCode = '0';

  // Smooth telemetry state
  int _tick = 0;
  double _coolantTempC = 68.0;
  double _rpm = 820.0;
  double _speedKmh = 0.0;

  // Simulated fault codes (2-byte hex DTC words)
  List<String> _storedDtcWords = ['0133', '0300'];
  List<String> _pendingDtcWords = ['0420', 'C100'];

  @override
  bool get isConnected => _isConnected;

  @override
  String? get connectedDeviceName => _connectedName;

  @override
  String? get connectedDeviceAddress => _connectedAddress;

  @override
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  /// Restores sample stored & pending DTCs (useful in demos after clearing).
  void resetSampleDtcs() {
    _storedDtcWords = ['0133', '0300'];
    _pendingDtcWords = ['0420', 'C100'];
  }

  @override
  Future<List<BluetoothDeviceInfo>> getPairedDevices() async {
    return List<BluetoothDeviceInfo>.unmodifiable(_mockDevices);
  }

  @override
  Future<void> connect(String address, {String? deviceName}) async {
    if (_disposed) {
      throw const ObdConnectionException('Mock transport has been disposed');
    }
    final match = _mockDevices.firstWhere(
      (d) => d.address.toUpperCase() == address.toUpperCase(),
      orElse: () => BluetoothDeviceInfo(
        name: deviceName ?? 'OBDII',
        address: address,
        paired: true,
      ),
    );
    _isConnected = true;
    _connectedName = match.name;
    _connectedAddress = match.address;
    if (!_connectionStateController.isClosed) {
      _connectionStateController.add(true);
    }
  }

  @override
  Future<void> disconnect() async {
    _queue.cancelAll(
      const ObdConnectionException('Disconnected from mock adapter'),
    );
    final wasConnected = _isConnected;
    _isConnected = false;
    _connectedName = null;
    _connectedAddress = null;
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
        const ObdConnectionException('Mock ELM327 adapter is not connected'),
      );
    }
    return _queue.enqueue(
      command,
      timeout: timeout,
      executor: _executeMockCommand,
    );
  }

  Future<String> _executeMockCommand(String command, Duration timeout) async {
    // Verify formatting matches real ELM327 \r framing contract.
    final formatted = formatElm327Command(command);
    final clean = formatted.trim().toUpperCase().replaceAll(' ', '');

    final rawReply = _buildReply(clean);
    final normalized = Elm327FrameBuffer.normalizeFrame(
      rawReply,
      sentCommand: clean,
    );
    validateElm327Response(normalized);
    return normalized;
  }

  String _buildReply(String cmd) {
    _tick++;

    // Advance dynamic engine simulation smoothly
    if (engineRunning) {
      final wave = sin(_tick * 0.25);
      final speedWave = (sin(_tick * 0.12) + 1) * 0.5; // 0..1
      _speedKmh = (22.0 + speedWave * 74.0 + (_random.nextDouble() - 0.5) * 3.0)
          .clamp(0.0, 220.0);
      _rpm = (1450.0 + speedWave * 1950.0 + wave * 280.0 +
              (_random.nextDouble() - 0.5) * 90.0)
          .clamp(720.0, 6500.0);
      if (_coolantTempC < 90.0) {
        _coolantTempC = (_coolantTempC + 0.4).clamp(60.0, 92.0);
      } else {
        _coolantTempC = (89.5 + sin(_tick * 0.08) * 2.2).clamp(84.0, 96.0);
      }
    } else {
      _speedKmh = 0.0;
      _rpm = 0.0;
      _coolantTempC = (_coolantTempC - 0.1).clamp(24.0, 90.0);
    }

    switch (cmd) {
      case 'ATZ':
        _echo = true;
        _linefeeds = true;
        _spaces = true;
        _protocolCode = '0';
        return _withOptionalEcho(cmd, 'ELM327 v1.5');
      case 'ATI':
        return _withOptionalEcho(cmd, 'ELM327 v1.5');
      case 'ATE0':
        _echo = false;
        return 'OK';
      case 'ATE1':
        _echo = true;
        return _withOptionalEcho(cmd, 'OK');
      case 'ATL0':
        _linefeeds = false;
        return _withOptionalEcho(cmd, 'OK');
      case 'ATL1':
        _linefeeds = true;
        return _withOptionalEcho(cmd, 'OK');
      case 'ATS0':
        _spaces = false;
        return _withOptionalEcho(cmd, 'OK');
      case 'ATS1':
        _spaces = true;
        return _withOptionalEcho(cmd, 'OK');
      case 'ATSP0':
      case 'ATSP4':
      case 'ATSP6':
        _protocolCode = cmd.substring(4);
        return _withOptionalEcho(cmd, 'OK');
      case 'ATDP':
        return _withOptionalEcho(cmd, _describeProtocol());
      case 'ATDPN':
        return _withOptionalEcho(cmd, 'A$_protocolCode');
      case 'ATRV':
        final baseVoltage = engineRunning ? 14.2 : 12.8;
        final jitter = (_random.nextDouble() - 0.5) * 0.1;
        final voltage = (baseVoltage + jitter).toStringAsFixed(1);
        return _withOptionalEcho(cmd, '${voltage}V');
      case '0100':
        return _formatHex('41 00 BE 3F A8 13');
      case '0104': // Engine load: A * 100 / 255
        final loadPercent = engineRunning
            ? (24.0 + (_rpm / 6500.0) * 52.0).clamp(12.0, 95.0)
            : 0.0;
        final a = ((loadPercent * 255.0) / 100.0).round().clamp(0, 255);
        return _formatHex('41 04 ${_hexByte(a)}');
      case '0105': // Coolant temp: A - 40
        final a = (_coolantTempC + 40.0).round().clamp(0, 255);
        return _formatHex('41 05 ${_hexByte(a)}');
      case '0106': // Short term fuel trim: (A - 128) * 100 / 128
        final trim = engineRunning ? (sin(_tick * 0.3) * 3.1) : 0.0;
        final a = ((trim * 128.0 / 100.0) + 128.0).round().clamp(0, 255);
        return _formatHex('41 06 ${_hexByte(a)}');
      case '0107': // Long term fuel trim: (A - 128) * 100 / 128
        final trim = engineRunning ? 1.6 : 0.0;
        final a = ((trim * 128.0 / 100.0) + 128.0).round().clamp(0, 255);
        return _formatHex('41 07 ${_hexByte(a)}');
      case '010C': // RPM: ((256 * A) + B) / 4
        final raw = (_rpm * 4.0).round().clamp(0, 65535);
        final a = (raw >> 8) & 0xFF;
        final b = raw & 0xFF;
        return _formatHex('41 0C ${_hexByte(a)} ${_hexByte(b)}');
      case '010D': // Speed: A
        final a = _speedKmh.round().clamp(0, 255);
        return _formatHex('41 0D ${_hexByte(a)}');
      case '010F': // Intake air temp: A - 40
        final iat = engineRunning ? 31.0 + sin(_tick * 0.1) * 2.0 : 24.0;
        final a = (iat + 40.0).round().clamp(0, 255);
        return _formatHex('41 0F ${_hexByte(a)}');
      case '0111': // Throttle position: A * 100 / 255
        final throttle = engineRunning
            ? (14.0 + (_rpm / 6500.0) * 48.0).clamp(11.0, 88.0)
            : 12.2;
        final a = ((throttle * 255.0) / 100.0).round().clamp(0, 255);
        return _formatHex('41 11 ${_hexByte(a)}');
      case '03':
        if (_storedDtcWords.isEmpty) {
          return _formatHex('43 00 00 00 00 00 00');
        }
        return _formatDtcReply('43', _storedDtcWords);
      case '07':
        if (_pendingDtcWords.isEmpty) {
          return _formatHex('47 00 00 00 00 00 00');
        }
        return _formatDtcReply('47', _pendingDtcWords);
      case '04':
        _storedDtcWords = [];
        _pendingDtcWords = [];
        return _formatHex('44');
      default:
        return '?';
    }
  }

  String _formatDtcReply(String modeByte, List<String> words) {
    final padded = List<String>.from(words);
    while (padded.length < 3) {
      padded.add('0000');
    }
    final bytePairs = padded
        .map((w) => '${w.substring(0, 2)} ${w.substring(2, 4)}')
        .join(' ');
    return _formatHex('$modeByte $bytePairs');
  }

  String _formatHex(String spacedHex) {
    return _spaces ? spacedHex : spacedHex.replaceAll(' ', '');
  }

  String _withOptionalEcho(String cmd, String reply) {
    final separator = _linefeeds ? '\r\n' : '\r';
    return _echo ? '$cmd$separator$reply' : reply;
  }

  String _describeProtocol() {
    switch (_protocolCode) {
      case '4':
        return 'AUTO, ISO 14230-4 (KWP FAST)';
      case '6':
        return 'ISO 15765-4 (CAN 11/500)';
      default:
        return 'AUTO, ISO 15765-4 (CAN 11/500)';
    }
  }

  static String _hexByte(int value) =>
      value.toRadixString(16).toUpperCase().padLeft(2, '0');

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await disconnect();
    _queue.dispose();
    await _connectionStateController.close();
  }
}

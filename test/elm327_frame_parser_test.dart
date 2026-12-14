import 'dart:async';
import 'dart:convert';

import 'package:flutter_bluetooth_classic_serial/flutter_bluetooth_classic.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obdrix/models/obd_protocol.dart';
import 'package:obdrix/services/elm327_bluetooth_client.dart';
import 'package:obdrix/services/elm327_frame_parser.dart';
import 'package:obdrix/services/obd_exceptions.dart';
import 'package:obdrix/services/obd_protocol_service.dart';

class _FakeBluetoothClassicBackend implements BluetoothClassicBackend {
  final StreamController<BluetoothConnectionState> connectionController =
      StreamController<BluetoothConnectionState>.broadcast();
  final StreamController<BluetoothData> dataController =
      StreamController<BluetoothData>.broadcast();

  final List<List<int>> sentPayloads = [];
  void Function(List<int> payload)? onSend;
  bool bluetoothSupported = true;
  bool bluetoothEnabled = true;
  List<BluetoothDevice> pairedDevices = [
    BluetoothDevice(name: 'OBDII', address: '00:1D:A5:00:12:34', paired: true),
  ];

  @override
  Stream<BluetoothConnectionState> get onConnectionChanged =>
      connectionController.stream;

  @override
  Stream<BluetoothData> get onDataReceived => dataController.stream;

  @override
  Future<bool> isBluetoothSupported() async => bluetoothSupported;

  @override
  Future<bool> isBluetoothEnabled() async => bluetoothEnabled;

  @override
  Future<bool> enableBluetooth() async => true;

  @override
  Future<List<BluetoothDevice>> getPairedDevices() async => pairedDevices;

  @override
  Future<bool> connect(String address) async {
    scheduleMicrotask(() {
      connectionController.add(
        BluetoothConnectionState(
          isConnected: true,
          deviceAddress: address,
          status: 'CONNECTED',
        ),
      );
    });
    return true;
  }

  @override
  Future<bool> disconnect() async => true;

  @override
  Future<bool> sendData(List<int> data) async {
    sentPayloads.add(data);
    onSend?.call(data);
    return true;
  }

  void emitChunk(String text) {
    dataController.add(
      BluetoothData(
        deviceAddress: '00:1D:A5:00:12:34',
        data: latin1.encode(text),
      ),
    );
  }

  Future<void> close() async {
    await connectionController.close();
    await dataController.close();
  }
}

void main() {
  group('ELM327 command formatting', () {
    test('terminates ASCII commands strictly with CR (\\r) and never LF', () {
      expect(formatElm327Command('ATZ'), 'ATZ\r');
      expect(formatElm327Command(' 010C \r\n'), '010C\r');
      final encoded = encodeElm327Command('ATE0\n');
      expect(encoded, equals(ascii.encode('ATE0\r')));
      expect(encoded.contains(10), isFalse);
      expect(encoded.last, equals(13));
    });

    test('throws ObdCommandException on empty commands', () {
      expect(
        () => formatElm327Command('   \r\n '),
        throwsA(isA<ObdCommandException>()),
      );
    });
  });

  group('Elm327FrameBuffer chunked serial buffering', () {
    test('accumulates arbitrary partial byte chunks until > prompt', () {
      final buffer = Elm327FrameBuffer();

      expect(buffer.addBytes(ascii.encode('41')), isEmpty);
      expect(buffer.hasPendingBytes, isTrue);
      expect(buffer.addBytes(ascii.encode(' 0C ')), isEmpty);
      expect(buffer.addBytes(ascii.encode('1A')), isEmpty);
      expect(buffer.addBytes(ascii.encode(' F8\r\r')), isEmpty);

      final frames = buffer.addBytes(ascii.encode('>'));
      expect(frames, equals(['41 0C 1A F8']));
      expect(buffer.hasPendingBytes, isFalse);
    });

    test('handles single-byte splits, NUL bytes, and multiple frames in one chunk', () {
      final buffer = Elm327FrameBuffer();

      expect(buffer.addBytes([0x00, ...ascii.encode('ELM')]), isEmpty);
      expect(buffer.addChunk('327 v1.5\r>OK\r>41'), equals(['ELM327 v1.5', 'OK']));
      expect(buffer.hasPendingBytes, isTrue);

      final finalFrames = buffer.addChunk('0D32\r>');
      expect(finalFrames, equals(['410D32']));
      expect(buffer.hasPendingBytes, isFalse);
    });

    test('strips command echo when normalizing completed frames', () {
      final normalized = Elm327FrameBuffer.normalizeFrame(
        'ATZ\r\rELM327 v1.5\r\r',
        sentCommand: 'ATZ',
      );
      expect(normalized, equals('ELM327 v1.5'));
    });
  });

  group('ELM327 error detection', () {
    test('detects NO DATA, UNABLE TO CONNECT, BUS INIT ERROR, TIMEOUT?, and ?', () {
      expect(
        () => validateElm327Response('SEARCHING...\nNO DATA'),
        throwsA(isA<ObdNoDataException>()),
      );
      expect(
        () => validateElm327Response('UNABLE TO CONNECT'),
        throwsA(isA<ObdConnectionException>()),
      );
      expect(
        () => validateElm327Response('BUS INIT: ...ERROR'),
        throwsA(isA<ObdConnectionException>()),
      );
      expect(
        () => validateElm327Response('TIMEOUT?'),
        throwsA(isA<ObdTimeoutException>()),
      );
      expect(
        () => validateElm327Response('?'),
        throwsA(isA<ObdCommandException>()),
      );
      expect(() => validateElm327Response('ELM327 v1.5'), returnsNormally);
    });
  });

  group('Elm327BluetoothClient sequential queue & initialization', () {
    late _FakeBluetoothClassicBackend backend;
    late Elm327BluetoothClient client;

    setUp(() {
      backend = _FakeBluetoothClassicBackend();
      client = Elm327BluetoothClient(backend: backend);
    });

    tearDown(() async {
      await client.dispose();
      await backend.close();
    });

    test('executes queued commands strictly one at a time across chunked replies', () async {
      await client.connect('00:1D:A5:00:12:34', deviceName: 'OBDII');

      final activeWrites = <String>[];
      backend.onSend = (payload) {
        final cmd = ascii.decode(payload).trim();
        activeWrites.add(cmd);

        if (cmd == 'ATI') {
          scheduleMicrotask(() {
            backend.emitChunk('ELM327 ');
            backend.emitChunk('v1.5\r>');
          });
        } else if (cmd == 'ATRV') {
          // Only emitted after ATI completed and queue popped ATRV.
          expect(activeWrites, equals(['ATI', 'ATRV']));
          scheduleMicrotask(() {
            backend.emitChunk('12.');
            backend.emitChunk('8V\r>');
          });
        }
      };

      // Dispatch two commands concurrently; queue must serialize them.
      final f1 = client.sendCommand('ATI');
      final f2 = client.sendCommand('ATRV');

      expect(activeWrites, equals(['ATI']));
      final results = await Future.wait([f1, f2]);
      expect(results, equals(['ELM327 v1.5', '12.8V']));
      expect(
        backend.sentPayloads.map(ascii.decode).toList(),
        equals(['ATI\r', 'ATRV\r']),
      );
    });

    test('runs ATZ -> ATE0 -> ATL0 -> ATS0 -> ATSPx initialization order', () async {
      await client.connect('00:1D:A5:00:12:34', deviceName: 'OBDII');

      final observedOrder = <String>[];
      backend.onSend = (payload) {
        final cmd = ascii.decode(payload).trim();
        observedOrder.add(cmd);
        scheduleMicrotask(() {
          if (cmd == 'ATZ') {
            backend.emitChunk('ATZ\r\rELM327 v1.5\r>');
          } else {
            backend.emitChunk('OK\r>');
          }
        });
      };

      final protocolService = ObdProtocolService(client);
      final banner = await protocolService.initializeAdapter(
        protocol: ObdProtocol.can11Bit500k,
      );

      expect(banner, equals('ELM327 v1.5'));
      expect(
        observedOrder,
        equals(['ATZ', 'ATE0', 'ATL0', 'ATS0', 'ATSP6']),
      );
    });

    test('times out with ObdTimeoutException when > prompt never arrives', () async {
      await client.connect('00:1D:A5:00:12:34', deviceName: 'OBDII');
      backend.onSend = (_) {
        backend.emitChunk('SEARCHING...');
      };

      await expectLater(
        client.sendCommand('010C', timeout: const Duration(milliseconds: 40)),
        throwsA(isA<ObdTimeoutException>()),
      );
    });
  });
}

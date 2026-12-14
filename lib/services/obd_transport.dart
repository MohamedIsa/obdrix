import 'dart:async';
import 'dart:collection';

import '../models/bluetooth_device_info.dart';
import 'obd_exceptions.dart';

/// Transport abstraction for communicating with an ELM327 OBD-II adapter.
abstract class ObdTransport {
  /// Whether the underlying Bluetooth / simulator link is currently active.
  bool get isConnected;

  /// Human-readable name of the connected device, if any.
  String? get connectedDeviceName;

  /// Hardware MAC address (or virtual identifier) of the connected device.
  String? get connectedDeviceAddress;

  /// Broadcast stream emitting connection state transitions (`true`/`false`).
  Stream<bool> get connectionStateStream;

  /// Lists paired Classic Bluetooth devices available to connect.
  Future<List<BluetoothDeviceInfo>> getPairedDevices();

  /// Opens a serial SPP connection to [address].
  Future<void> connect(String address, {String? deviceName});

  /// Closes the active connection and fails any pending commands cleanly.
  Future<void> disconnect();

  /// Enqueues an ASCII command (terminated with `\r`), waits for the ELM327
  /// `>` prompt, and returns the normalized response body.
  Future<String> sendCommand(
    String command, {
    Duration timeout = const Duration(seconds: 5),
  });

  /// Releases streams and internal resources.
  Future<void> dispose();
}

class _QueuedCommand {
  _QueuedCommand({
    required this.command,
    required this.timeout,
    required this.completer,
  });

  final String command;
  final Duration timeout;
  final Completer<String> completer;
}

/// Strict FIFO sequential command queue ensuring only one in-flight
/// [Completer] command executes against the ELM327 serial link at a time.
class SequentialCommandQueue {
  final Queue<_QueuedCommand> _queue = Queue<_QueuedCommand>();
  bool _isProcessing = false;
  bool _disposed = false;

  int get pendingCount => _queue.length;
  bool get isBusy => _isProcessing;

  Future<String> enqueue(
    String command, {
    required Duration timeout,
    required Future<String> Function(String command, Duration timeout) executor,
  }) {
    if (_disposed) {
      return Future.error(
        const ObdConnectionException('Command queue has been disposed'),
      );
    }
    final completer = Completer<String>();
    _queue.add(
      _QueuedCommand(
        command: command,
        timeout: timeout,
        completer: completer,
      ),
    );
    _pump(executor);
    return completer.future;
  }

  Future<void> _pump(
    Future<String> Function(String command, Duration timeout) executor,
  ) async {
    if (_isProcessing || _disposed) return;
    _isProcessing = true;
    try {
      while (_queue.isNotEmpty && !_disposed) {
        final item = _queue.removeFirst();
        if (item.completer.isCompleted) continue;
        try {
          final result = await executor(item.command, item.timeout);
          if (!item.completer.isCompleted) {
            item.completer.complete(result);
          }
        } catch (error, stackTrace) {
          if (!item.completer.isCompleted) {
            item.completer.completeError(error, stackTrace);
          }
        }
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Fails all waiting commands with [error] (e.g., when disconnecting).
  void cancelAll(ObdException error) {
    while (_queue.isNotEmpty) {
      final item = _queue.removeFirst();
      if (!item.completer.isCompleted) {
        item.completer.completeError(error);
      }
    }
  }

  void dispose() {
    _disposed = true;
    cancelAll(const ObdConnectionException('Transport disposed'));
  }
}

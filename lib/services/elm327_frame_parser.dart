import 'dart:convert';

import 'obd_exceptions.dart';

/// Formats a raw AT or OBD-II command for ELM327 serial transmission.
///
/// Strips whitespace and any `\r` or `\n` characters, then appends strictly a
/// single carriage return `\r` (never `\n`).
String formatElm327Command(String command) {
  final sanitized = command.replaceAll(RegExp(r'[\r\n]+'), '').trim();
  if (sanitized.isEmpty) {
    throw const ObdCommandException('Cannot send an empty command');
  }
  return '$sanitized\r';
}

/// Encodes a formatted ELM327 command as ASCII bytes terminated with `\r`.
List<int> encodeElm327Command(String command) {
  final formatted = formatElm327Command(command);
  return ascii.encode(formatted);
}

/// Accumulates arbitrary incoming serial byte chunks until the ELM327 prompt
/// character `>` is received, emitting complete response frames.
class Elm327FrameBuffer {
  final StringBuffer _buffer = StringBuffer();

  /// Returns true when the internal accumulator currently holds unframed bytes.
  bool get hasPendingBytes => _buffer.isNotEmpty;

  /// Clears any buffered partial response bytes (for example on disconnect or
  /// before sending a fresh command after an unexpected timeout).
  void clear() {
    _buffer.clear();
  }

  /// Appends raw bytes from the Bluetooth serial stream and returns zero or
  /// more complete frames delimited by the ELM327 prompt `>`.
  List<String> addBytes(List<int> bytes) {
    if (bytes.isEmpty) return const [];
    // Decode as Latin1 so arbitrary single-byte chunks never fail UTF-8
    // boundary validation and all 7-bit ASCII ELM327 characters map 1:1.
    final decoded = latin1.decode(bytes);
    return addChunk(decoded);
  }

  /// Appends a decoded string chunk and returns any complete `>`-terminated
  /// frames.
  List<String> addChunk(String chunk) {
    if (chunk.isEmpty) return const [];

    // Strip NUL bytes that some Bluetooth SPP stacks emit on connect/reset.
    final cleaned = chunk.replaceAll('\x00', '');
    if (cleaned.isEmpty) return const [];

    _buffer.write(cleaned);
    final frames = <String>[];

    var current = _buffer.toString();
    var promptIndex = current.indexOf('>');
    while (promptIndex != -1) {
      final rawFrame = current.substring(0, promptIndex);
      frames.add(normalizeFrame(rawFrame));
      current = current.substring(promptIndex + 1);
      promptIndex = current.indexOf('>');
    }

    _buffer
      ..clear()
      ..write(current);

    return frames;
  }

  /// Normalizes CR/LF line endings and trims extraneous whitespace from a
  /// completed ELM327 response frame.
  static String normalizeFrame(
    String rawFrame, {
    String? sentCommand,
  }) {
    final normalizedLines = rawFrame
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (sentCommand != null && normalizedLines.isNotEmpty) {
      final expectedEcho =
          sentCommand.replaceAll(RegExp(r'[\r\n]+'), '').trim().toUpperCase();
      if (normalizedLines.first.toUpperCase() == expectedEcho) {
        normalizedLines.removeAt(0);
      }
    }

    return normalizedLines.join('\n');
  }
}

/// Validates a normalized ELM327 response frame and throws a typed
/// [ObdException] if the adapter reported a protocol or link error.
void validateElm327Response(String frame) {
  final upper = frame.toUpperCase();
  if (upper.isEmpty) return;

  if (upper.contains('TIMEOUT?')) {
    throw ObdTimeoutException('ELM327 reported TIMEOUT?', rawResponse: frame);
  }

  if (upper.contains('UNABLE TO CONNECT')) {
    throw ObdConnectionException(
      'ELM327 unable to connect to vehicle ECU',
      rawResponse: frame,
    );
  }

  if (RegExp(r'BUS\s+INIT.*ERROR').hasMatch(upper)) {
    throw ObdConnectionException(
      'Vehicle bus initialization failed',
      rawResponse: frame,
    );
  }

  if (upper.contains('NO DATA')) {
    throw ObdNoDataException('Vehicle ECU returned NO DATA', frame);
  }

  const commandErrors = [
    'CAN ERROR',
    'BUS ERROR',
    'FB ERROR',
    'DATA ERROR',
    'BUFFER FULL',
    'ACT ALERT',
    'STOPPED',
  ];
  for (final token in commandErrors) {
    if (upper.contains(token)) {
      throw ObdCommandException('ELM327 error: $token', rawResponse: frame);
    }
  }

  // ELM327 responds with a standalone `?` when an AT/OBD command is invalid.
  final lines = upper.split('\n').map((line) => line.trim());
  if (lines.any((line) => line == '?')) {
    throw ObdCommandException('Unrecognized ELM327 command', rawResponse: frame);
  }
}

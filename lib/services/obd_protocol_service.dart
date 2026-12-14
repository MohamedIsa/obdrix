import '../models/dtc_code.dart';
import '../models/obd_protocol.dart';
import '../models/obd_telemetry.dart';
import 'obd_exceptions.dart';
import 'obd_transport.dart';

/// High-level OBD-II protocol encoder/decoder and ELM327 session orchestrator.
class ObdProtocolService {
  ObdProtocolService(this.transport);

  final ObdTransport transport;

  static final RegExp _voltageRegex = RegExp(r'(\d+(?:\.\d+)?)\s*V?', caseSensitive: false);
  static final RegExp _isoTpFramePrefix = RegExp(r'^[0-9A-Fa-f]+:');

  /// Runs the mandatory ELM327 v1.5 initialization sequence strictly in order:
  /// `ATZ` -> `ATE0` -> `ATL0` -> `ATS0` -> `ATSPx`.
  ///
  /// Returns the adapter banner returned by `ATZ` (e.g. `ELM327 v1.5`).
  Future<String> initializeAdapter({
    ObdProtocol protocol = ObdProtocol.auto,
  }) async {
    final resetResponse = await transport.sendCommand(
      'ATZ',
      timeout: const Duration(seconds: 6),
    );
    await transport.sendCommand('ATE0');
    await transport.sendCommand('ATL0');
    await transport.sendCommand('ATS0');
    await transport.sendCommand(protocol.atCommand);

    final lines = resetResponse
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.isEmpty ? 'ELM327' : lines.last;
  }

  /// Updates the active OBD-II vehicle bus protocol (`ATSP0`, `ATSP6`, `ATSP4`).
  Future<void> setProtocol(ObdProtocol protocol) async {
    await transport.sendCommand(protocol.atCommand);
  }

  /// Queries a single [ObdPid] and decodes its numeric engineering value.
  Future<double> queryPid(ObdPid pid) async {
    final raw = await transport.sendCommand(pid.command);
    return decodePidResponse(pid, raw);
  }

  /// Reads stored diagnostic trouble codes via Mode `03`.
  Future<List<DtcCode>> readStoredDtcs() async {
    try {
      final raw = await transport.sendCommand('03', timeout: const Duration(seconds: 8));
      return parseDtcResponse(raw, type: DtcType.stored);
    } on ObdNoDataException {
      return const [];
    }
  }

  /// Reads pending diagnostic trouble codes via Mode `07`.
  Future<List<DtcCode>> readPendingDtcs() async {
    try {
      final raw = await transport.sendCommand('07', timeout: const Duration(seconds: 8));
      return parseDtcResponse(raw, type: DtcType.pending);
    } on ObdNoDataException {
      return const [];
    }
  }

  /// Clears stored & pending DTCs and resets the MIL via Mode `04`.
  Future<void> clearDtcs() async {
    final raw = await transport.sendCommand('04', timeout: const Duration(seconds: 8));
    final hex = _collapseToHex(raw);
    if (hex.isNotEmpty && !hex.contains('44') && !raw.toUpperCase().contains('OK')) {
      throw ObdCommandException(
        'Unexpected response while clearing fault codes',
        rawResponse: raw,
      );
    }
  }

  /// Decodes any supported [ObdPid] from its raw ELM327 response frame.
  static double decodePidResponse(ObdPid pid, String rawResponse) {
    switch (pid) {
      case ObdPid.batteryVoltage:
        return parseBatteryVoltage(rawResponse);
      case ObdPid.engineRpm:
        return parseEngineRpm(rawResponse);
      case ObdPid.vehicleSpeed:
        return parseVehicleSpeed(rawResponse);
      case ObdPid.coolantTemp:
        return parseCoolantTemp(rawResponse);
      case ObdPid.engineLoad:
        return parseEngineLoad(rawResponse);
      case ObdPid.throttlePosition:
        return parseThrottlePosition(rawResponse);
      case ObdPid.intakeAirTemp:
        return parseIntakeAirTemp(rawResponse);
      case ObdPid.shortTermFuelTrim:
        return parseShortTermFuelTrim(rawResponse);
      case ObdPid.longTermFuelTrim:
        return parseLongTermFuelTrim(rawResponse);
    }
  }

  /// Parses `ATRV` adapter voltage output (e.g. `12.8V` or `14.2V`).
  static double parseBatteryVoltage(String rawResponse) {
    final match = _voltageRegex.firstMatch(rawResponse);
    if (match == null) {
      throw ObdCommandException(
        'Could not parse battery voltage from ATRV response',
        rawResponse: rawResponse,
      );
    }
    return double.parse(match.group(1)!);
  }

  /// `0104` Calculated Engine Load: `(A * 100) / 255` (%).
  static double parseEngineLoad(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '04', expectedBytes: 1);
    return (bytes[0] * 100.0) / 255.0;
  }

  /// `0105` Engine Coolant Temperature: `A - 40` (°C).
  static double parseCoolantTemp(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '05', expectedBytes: 1);
    return bytes[0] - 40.0;
  }

  /// `0106` Short Term Fuel Trim (Bank 1): `(A - 128) * 100 / 128` (%).
  static double parseShortTermFuelTrim(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '06', expectedBytes: 1);
    return ((bytes[0] - 128) * 100.0) / 128.0;
  }

  /// `0107` Long Term Fuel Trim (Bank 1): `(A - 128) * 100 / 128` (%).
  static double parseLongTermFuelTrim(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '07', expectedBytes: 1);
    return ((bytes[0] - 128) * 100.0) / 128.0;
  }

  /// `010C` Engine RPM: `((256 * A) + B) / 4` (rpm).
  static double parseEngineRpm(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '0C', expectedBytes: 2);
    return ((256 * bytes[0]) + bytes[1]) / 4.0;
  }

  /// `010D` Vehicle Speed: `A` (km/h).
  static double parseVehicleSpeed(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '0D', expectedBytes: 1);
    return bytes[0].toDouble();
  }

  /// `010F` Intake Air Temperature: `A - 40` (°C).
  static double parseIntakeAirTemp(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '0F', expectedBytes: 1);
    return bytes[0] - 40.0;
  }

  /// `0111` Throttle Position: `(A * 100) / 255` (%).
  static double parseThrottlePosition(String rawResponse) {
    final bytes = extractMode01Bytes(rawResponse, '11', expectedBytes: 1);
    return (bytes[0] * 100.0) / 255.0;
  }

  /// Extracts payload bytes following `41<pidHex>` from a Mode `01` response.
  ///
  /// Handles spaced or compact hex (`ATS0`/`ATS1`), `SEARCHING...` preambles,
  /// ECU negative responses (`7F01..`), and multi-line responses.
  static List<int> extractMode01Bytes(
    String rawResponse,
    String pidHex, {
    int expectedBytes = 1,
  }) {
    final normalizedPid = pidHex.toUpperCase().padLeft(2, '0');
    final targetHeader = '41$normalizedPid';

    final hexLines = _extractCleanHexLines(rawResponse);
    for (final hex in hexLines) {
      if (hex.startsWith('7F01')) {
        throw ObdCommandException(
          'ECU rejected Mode 01 PID $normalizedPid',
          rawResponse: rawResponse,
        );
      }

      final headerIndex = hex.indexOf(targetHeader);
      if (headerIndex == -1) continue;

      final payloadHex = hex.substring(headerIndex + targetHeader.length);
      final bytes = _hexToBytes(payloadHex);
      if (bytes.length < expectedBytes) {
        throw ObdCommandException(
          'Incomplete payload for PID $normalizedPid: '
          'expected $expectedBytes bytes, got ${bytes.length}',
          rawResponse: rawResponse,
        );
      }
      return bytes.sublist(0, expectedBytes);
    }

    throw ObdCommandException(
      'Missing Mode 01 response header $targetHeader',
      rawResponse: rawResponse,
    );
  }

  /// Parses Mode `03` (`43...`) or Mode `07` (`47...`) hex payloads into
  /// decoded [DtcCode] entries, ignoring `0000` padding.
  static List<DtcCode> parseDtcResponse(
    String rawResponse, {
    required DtcType type,
  }) {
    if (rawResponse.toUpperCase().contains('NO DATA')) {
      return const [];
    }

    final expectedModeByte = type == DtcType.stored ? '43' : '47';
    final hexLines = _extractCleanHexLines(rawResponse);
    if (hexLines.isEmpty) return const [];

    // Reassemble ISO-TP multi-frame payloads if multiple lines belong to one
    // response, or locate lines containing the mode byte.
    final combinedHex = hexLines.join();
    final modeIndex = combinedHex.indexOf(expectedModeByte);
    if (modeIndex == -1) {
      throw ObdCommandException(
        'Missing Mode ${type == DtcType.stored ? '03' : '07'} header '
        '($expectedModeByte)',
        rawResponse: rawResponse,
      );
    }

    final payloadBytes = _hexToBytes(combinedHex.substring(modeIndex + 2));
    if (payloadBytes.isEmpty) return const [];

    // CAN (ISO 15765-4) responses include a leading DTC count byte (`43 <N> ...`),
    // leaving an odd total byte count after the `43`/`47` mode byte, whereas
    // ISO 9141 / KWP2000 responses omit the count byte (even number of bytes).
    final dtcBytes = payloadBytes.length.isOdd
        ? payloadBytes.sublist(1)
        : payloadBytes;

    final results = <DtcCode>[];
    final seenCodes = <String>{};

    for (var i = 0; i + 1 < dtcBytes.length; i += 2) {
      final decoded = decodeDtcWord(
        dtcBytes[i],
        dtcBytes[i + 1],
        type: type,
      );
      if (decoded != null && seenCodes.add(decoded.code)) {
        results.add(decoded);
      }
    }

    return results;
  }

  /// Decodes a 2-byte DTC word `[b1, b2]` according to SAE J2012 bit-masking.
  /// Returns `null` for `0000` padding.
  static DtcCode? decodeDtcWord(
    int b1,
    int b2, {
    required DtcType type,
  }) {
    if ((b1 & 0xFF) == 0 && (b2 & 0xFF) == 0) {
      return null;
    }

    const prefixes = ['P', 'C', 'B', 'U'];
    final prefix = prefixes[(b1 >> 6) & 0x03];
    final digit2 = (b1 >> 4) & 0x03;
    final digit3 = (b1 & 0x0F).toRadixString(16).toUpperCase();
    final digit4 = ((b2 >> 4) & 0x0F).toRadixString(16).toUpperCase();
    final digit5 = (b2 & 0x0F).toRadixString(16).toUpperCase();

    final code = '$prefix$digit2$digit3$digit4$digit5';
    final rawHex =
        '${(b1 & 0xFF).toRadixString(16).padLeft(2, '0')}'
                '${(b2 & 0xFF).toRadixString(16).padLeft(2, '0')}'
            .toUpperCase();

    final category = DtcSystemCategory.fromCodePrefix(prefix);
    return DtcCode(
      code: code,
      type: type,
      category: category,
      rawHex: rawHex,
      description: DtcCode.lookupDescription(code, category),
    );
  }

  static List<String> _extractCleanHexLines(String rawResponse) {
    final lines = rawResponse
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');

    final hexLines = <String>[];
    for (var line in lines) {
      line = line.trim().toUpperCase();
      if (line.isEmpty) continue;
      if (line.startsWith('SEARCHING') ||
          line.startsWith('BUS INIT') ||
          line == 'OK') {
        continue;
      }

      // Strip ISO-TP multi-frame sequence prefix like `0:` or `1:`.
      if (_isoTpFramePrefix.hasMatch(line)) {
        line = line.replaceFirst(_isoTpFramePrefix, '');
      }

      final compact = line.replaceAll(RegExp(r'[^0-9A-F]'), '');
      if (compact.isEmpty) continue;

      // Skip standalone ISO-TP 3-nibble total length headers (e.g. `00A`).
      if (compact.length == 3) continue;

      hexLines.add(compact);
    }
    return hexLines;
  }

  static String _collapseToHex(String rawResponse) =>
      _extractCleanHexLines(rawResponse).join();

  static List<int> _hexToBytes(String hex) {
    final evenLength = hex.length - (hex.length % 2);
    final bytes = <int>[];
    for (var i = 0; i < evenLength; i += 2) {
      bytes.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return bytes;
  }
}

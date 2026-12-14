import 'package:flutter_test/flutter_test.dart';
import 'package:obdrix/models/dtc_code.dart';
import 'package:obdrix/models/obd_telemetry.dart';
import 'package:obdrix/services/obd_exceptions.dart';
import 'package:obdrix/services/obd_protocol_service.dart';

void main() {
  group('Mode 01 & ATRV payload extraction and conversion math', () {
    test('ATRV parses battery voltage across formats', () {
      expect(ObdProtocolService.parseBatteryVoltage('12.8V'), closeTo(12.8, 0.001));
      expect(ObdProtocolService.parseBatteryVoltage('14.2 V'), closeTo(14.2, 0.001));
      expect(ObdProtocolService.parseBatteryVoltage('13.5'), closeTo(13.5, 0.001));
    });

    test('010C Engine RPM computes ((256 * A) + B) / 4', () {
      // 0x1A = 26, 0xF8 = 248 -> (26*256 + 248)/4 = 6904/4 = 1726.0 rpm
      expect(ObdProtocolService.parseEngineRpm('41 0C 1A F8'), closeTo(1726.0, 0.001));
      expect(ObdProtocolService.parseEngineRpm('410C0C80'), closeTo(800.0, 0.001));
      expect(
        ObdProtocolService.parseEngineRpm('SEARCHING...\n410C0000'),
        closeTo(0.0, 0.001),
      );
    });

    test('010D Vehicle Speed computes A km/h', () {
      expect(ObdProtocolService.parseVehicleSpeed('41 0D 00'), closeTo(0.0, 0.001));
      expect(ObdProtocolService.parseVehicleSpeed('410D50'), closeTo(80.0, 0.001));
      expect(ObdProtocolService.parseVehicleSpeed('41 0D FF'), closeTo(255.0, 0.001));
    });

    test('0105 Coolant Temperature computes A - 40 °C', () {
      expect(ObdProtocolService.parseCoolantTemp('410500'), closeTo(-40.0, 0.001));
      expect(ObdProtocolService.parseCoolantTemp('41 05 28'), closeTo(0.0, 0.001));
      expect(ObdProtocolService.parseCoolantTemp('41 05 82'), closeTo(90.0, 0.001));
      expect(ObdProtocolService.parseCoolantTemp('4105FF'), closeTo(215.0, 0.001));
    });

    test('0104 Calculated Engine Load computes (A * 100) / 255', () {
      expect(ObdProtocolService.parseEngineLoad('410400'), closeTo(0.0, 0.001));
      expect(ObdProtocolService.parseEngineLoad('41 04 80'), closeTo(50.196, 0.01));
      expect(ObdProtocolService.parseEngineLoad('4104FF'), closeTo(100.0, 0.001));
    });

    test('0111 Throttle Position computes (A * 100) / 255', () {
      expect(ObdProtocolService.parseThrottlePosition('411100'), closeTo(0.0, 0.001));
      expect(ObdProtocolService.parseThrottlePosition('41 11 33'), closeTo(20.0, 0.01));
      expect(ObdProtocolService.parseThrottlePosition('4111FF'), closeTo(100.0, 0.001));
    });

    test('010F Intake Air Temperature computes A - 40 °C', () {
      expect(ObdProtocolService.parseIntakeAirTemp('410F28'), closeTo(0.0, 0.001));
      expect(ObdProtocolService.parseIntakeAirTemp('41 0F 46'), closeTo(30.0, 0.001));
    });

    test('0106 and 0107 Short/Long-Term Fuel Trim compute (A - 128) * 100 / 128', () {
      expect(ObdProtocolService.parseShortTermFuelTrim('410680'), closeTo(0.0, 0.001));
      expect(
        ObdProtocolService.parseShortTermFuelTrim('41 06 84'),
        closeTo(3.125, 0.001),
      );
      expect(
        ObdProtocolService.parseShortTermFuelTrim('41067C'),
        closeTo(-3.125, 0.001),
      );
      expect(
        ObdProtocolService.parseLongTermFuelTrim('41 07 90'),
        closeTo(12.5, 0.001),
      );
      expect(
        ObdProtocolService.parseLongTermFuelTrim('410770'),
        closeTo(-12.5, 0.001),
      );
    });

    test('decodePidResponse dispatches all ObdPid values and rejects 7F negative responses', () {
      expect(
        ObdProtocolService.decodePidResponse(ObdPid.engineRpm, '410C1000'),
        closeTo(1024.0, 0.001),
      );
      expect(
        () => ObdProtocolService.decodePidResponse(ObdPid.engineLoad, '7F0112'),
        throwsA(isA<ObdCommandException>()),
      );
    });
  });

  group('Mode 03 / 07 multi-code DTC bit-mask decoding', () {
    test('decodes P, C, B, and U 2-byte words and ignores 0000 padding', () {
      expect(
        ObdProtocolService.decodeDtcWord(0x01, 0x33, type: DtcType.stored)?.code,
        equals('P0133'),
      );
      expect(
        ObdProtocolService.decodeDtcWord(0x41, 0x23, type: DtcType.stored)?.code,
        equals('C0123'),
      );
      expect(
        ObdProtocolService.decodeDtcWord(0x92, 0x34, type: DtcType.stored)?.code,
        equals('B1234'),
      );
      expect(
        ObdProtocolService.decodeDtcWord(0xC1, 0x00, type: DtcType.pending)?.code,
        equals('U0100'),
      );
      expect(
        ObdProtocolService.decodeDtcWord(0xD1, 0xAB, type: DtcType.pending)?.code,
        equals('U11AB'),
      );
      expect(
        ObdProtocolService.decodeDtcWord(0x00, 0x00, type: DtcType.stored),
        isNull,
      );
    });

    test('parses KWP/ISO9141 Mode 03 response with 0000 padding', () {
      final dtcs = ObdProtocolService.parseDtcResponse(
        '43 01 33 41 23 00 00',
        type: DtcType.stored,
      );

      expect(dtcs.map((d) => d.code).toList(), equals(['P0133', 'C0123']));
      expect(dtcs[0].category, equals(DtcSystemCategory.powertrain));
      expect(dtcs[1].category, equals(DtcSystemCategory.chassis));
    });

    test('parses CAN Mode 07 response with leading count byte', () {
      final dtcs = ObdProtocolService.parseDtcResponse(
        '47020420C100',
        type: DtcType.pending,
      );

      expect(dtcs.map((d) => d.code).toList(), equals(['P0420', 'U0100']));
      expect(dtcs[0].type, equals(DtcType.pending));
      expect(dtcs[1].category, equals(DtcSystemCategory.network));
    });

    test('parses multi-frame ISO-TP CAN Mode 03 response across P, C, B, U', () {
      const raw = '00A\r0:430401330300\r1:412392340000';
      final dtcs = ObdProtocolService.parseDtcResponse(
        raw,
        type: DtcType.stored,
      );

      expect(
        dtcs.map((d) => d.code).toList(),
        equals(['P0133', 'P0300', 'C0123', 'B1234']),
      );
      expect(dtcs[2].category, equals(DtcSystemCategory.chassis));
      expect(dtcs[3].category, equals(DtcSystemCategory.body));
    });

    test('returns empty list for NO DATA or all-zero DTC slots', () {
      expect(
        ObdProtocolService.parseDtcResponse('NO DATA', type: DtcType.stored),
        isEmpty,
      );
      expect(
        ObdProtocolService.parseDtcResponse(
          '43 00 00 00 00 00 00',
          type: DtcType.stored,
        ),
        isEmpty,
      );
    });
  });
}

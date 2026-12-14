import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obdrix/main.dart';
import 'package:obdrix/models/obd_protocol.dart';
import 'package:obdrix/services/mock_elm327_client.dart';
import 'package:obdrix/services/obd_protocol_service.dart';
import 'package:obdrix/services/permission_service.dart';
import 'package:obdrix/state/obd_controller.dart';

class _TestPermissionService extends PermissionService {
  @override
  Future<BluetoothPermissionResult> ensureBluetoothPermissions() async {
    return const BluetoothPermissionResult(granted: true);
  }
}

void main() {
  group('MockElm327Client simulation', () {
    test('simulates 12.8V KOEO vs 14.2V engine running and DTC clear flow', () async {
      final mock = MockElm327Client(engineRunning: false);
      final protocol = ObdProtocolService(mock);

      await mock.connect(MockElm327Client.simulatedAdapter.address);
      final version = await protocol.initializeAdapter(protocol: ObdProtocol.auto);
      expect(version, equals('ELM327 v1.5'));

      // Ignition on (engine off): ~12.8V and 0 RPM
      final koeoVoltage = await mock.sendCommand('ATRV');
      expect(ObdProtocolService.parseBatteryVoltage(koeoVoltage), closeTo(12.8, 0.2));
      final koeoRpm = await mock.sendCommand('010C');
      expect(ObdProtocolService.parseEngineRpm(koeoRpm), equals(0.0));

      // Engine running: ~14.2V and >700 RPM
      mock.engineRunning = true;
      final runningVoltage = await mock.sendCommand('ATRV');
      expect(ObdProtocolService.parseBatteryVoltage(runningVoltage), closeTo(14.2, 0.2));
      final runningRpm = await mock.sendCommand('010C');
      expect(ObdProtocolService.parseEngineRpm(runningRpm), greaterThan(700.0));

      // Sample DTCs and Mode 04 clearing
      final storedBefore = await protocol.readStoredDtcs();
      final pendingBefore = await protocol.readPendingDtcs();
      expect(storedBefore.map((d) => d.code), contains('P0133'));
      expect(pendingBefore.map((d) => d.code), contains('U0100'));

      await protocol.clearDtcs();
      expect(await protocol.readStoredDtcs(), isEmpty);
      expect(await protocol.readPendingDtcs(), isEmpty);

      await mock.dispose();
    });
  });

  group('OBDrix UI integration smoke test', () {
    testWidgets('connects in Demo Simulator Mode and renders live telemetry & DTCs',
        (tester) async {
      final controller = ObdController(
        realTransportFactory: MockElm327Client.new,
        permissionService: _TestPermissionService(),
      );

      await tester.pumpWidget(ObdrixApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('OBDrix'), findsOneWidget);
      expect(find.text('Demo Simulator Mode'), findsOneWidget);

      // Enable Demo Simulator Mode
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      // Scroll to and connect to simulated OBDII adapter
      await tester.scrollUntilVisible(
        find.text('OBDII'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('OBDII'), findsOneWidget);

      final connectButton = find.widgetWithText(FilledButton, 'Connect').first;
      await tester.ensureVisible(connectButton);
      await tester.pumpAndSettle();
      await tester.tap(connectButton);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(OutlinedButton, 'Disconnect'), findsOneWidget);
      expect(find.text('Demo Active'), findsOneWidget);

      // Switch to Dashboard tab -> triggers sequential polling
      await tester.tap(find.text('Dashboard'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Engine RPM'), findsOneWidget);
      expect(find.text('Vehicle Speed'), findsOneWidget);
      expect(find.text('Coolant Temp'), findsOneWidget);
      expect(find.text('Battery Voltage'), findsOneWidget);

      // Switch to Diagnostics tab -> cleanly stops polling & scans DTCs
      await tester.tap(find.text('Diagnostics'));
      await tester.pumpAndSettle();
      expect(controller.isPolling, isFalse);

      await tester.tap(find.text('Scan Fault Codes'));
      await tester.pumpAndSettle();

      expect(find.text('P0133'), findsOneWidget);
      expect(find.text('U0100'), findsOneWidget);

      // Verify Clear Fault Codes requires confirmation dialog
      await tester.tap(find.text('Clear Fault Codes'));
      await tester.pumpAndSettle();
      expect(find.text('Clear Fault Codes?'), findsOneWidget);

      await tester.tap(find.text('Clear Codes (04)'));
      await tester.pumpAndSettle();
      expect(find.text('No Fault Codes Detected'), findsOneWidget);

      controller.dispose();
    });

    testWidgets('switches dynamically to Arabic (RTL) localization across screens',
        (tester) async {
      final controller = ObdController(
        realTransportFactory: MockElm327Client.new,
        permissionService: _TestPermissionService(),
      );

      await tester.pumpWidget(ObdrixApp(controller: controller));
      await tester.pumpAndSettle();

      // Open language menu and select العربية
      await tester.tap(find.byIcon(Icons.translate_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      expect(controller.localeOverride, equals(const Locale('ar')));
      expect(find.text('الاتصال'), findsOneWidget);
      expect(find.text('لوحة القيادة'), findsOneWidget);
      expect(find.text('الأعطال'), findsOneWidget);
      expect(find.text('وضع المحاكي التجريبي'), findsOneWidget);

      // Verify RTL directionality is active for Arabic
      final directionality = Directionality.of(
        tester.element(find.text('وضع المحاكي التجريبي')),
      );
      expect(directionality, equals(TextDirection.rtl));

      // Enable Demo Simulator Mode & connect in Arabic UI
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      final connectButton = find.widgetWithText(FilledButton, 'اتصال').first;
      await tester.ensureVisible(connectButton);
      await tester.pumpAndSettle();
      await tester.tap(connectButton);
      await tester.pumpAndSettle();

      expect(find.text('المحاكاة نشطة'), findsOneWidget);

      // Navigate to Arabic Dashboard
      await tester.tap(find.text('لوحة القيادة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('دوران المحرك'), findsOneWidget);
      expect(find.text('سرعة المركبة'), findsOneWidget);

      // Navigate to Arabic Diagnostics and scan DTCs
      await tester.tap(find.text('الأعطال'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('فحص أكواد الأعطال'));
      await tester.pumpAndSettle();

      expect(find.text('مجموعة الحركة'), findsWidgets);

      controller.dispose();
    });

    testWidgets('opens beginner tutorial and launches Demo Simulator from guide',
        (tester) async {
      final controller = ObdController(
        realTransportFactory: MockElm327Client.new,
        permissionService: _TestPermissionService(),
      );

      await tester.pumpWidget(ObdrixApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.help_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text("Beginner's Quick Guide"), findsOneWidget);
      expect(find.text('1. Plug In & Pair Your Adapter'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Launch Demo Simulator'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Launch Demo Simulator'));
      await tester.pumpAndSettle();

      // Should now be connected in Demo Mode on the Dashboard screen
      expect(controller.demoMode, isTrue);
      expect(controller.isConnected, isTrue);
      expect(find.text('Engine RPM'), findsOneWidget);

      // Navigate to the dedicated Terminal tab and send raw AT commands
      await tester.tap(find.text('Terminal'));
      await tester.pumpAndSettle();

      expect(find.text('Raw AT Console'), findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'ATI'));
      await tester.pumpAndSettle();

      expect(find.text('> ATI'), findsOneWidget);
      expect(find.text('ELM327 v1.5'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ATRV');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('> ATRV'), findsOneWidget);

      controller.dispose();
    });
  });
}

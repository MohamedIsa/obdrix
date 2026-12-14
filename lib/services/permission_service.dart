import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Result of checking/requesting Android Classic Bluetooth permissions.
class BluetoothPermissionResult {
  const BluetoothPermissionResult({
    required this.granted,
    this.permanentlyDenied = false,
    this.message,
  });

  final bool granted;
  final bool permanentlyDenied;
  final String? message;
}

/// Handles runtime Bluetooth permission requests across Android <= 11
/// (`BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION`) and Android 12+
/// (`BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`).
class PermissionService {
  PermissionService({
    MethodChannel? platformChannel,
  }) : _platformChannel =
            platformChannel ?? const MethodChannel('com.app.obdrix/platform');

  final MethodChannel _platformChannel;

  Future<int?> _getAndroidSdkInt() async {
    if (!Platform.isAndroid) return null;
    try {
      return await _platformChannel.invokeMethod<int>('getAndroidSdkInt');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Requests all runtime permissions required for Classic Bluetooth SPP on
  /// the current Android OS level.
  Future<BluetoothPermissionResult> ensureBluetoothPermissions() async {
    if (!Platform.isAndroid) {
      return const BluetoothPermissionResult(granted: true);
    }

    final sdkInt = await _getAndroidSdkInt();
    // Android 12 (API 31) introduced BLUETOOTH_CONNECT & BLUETOOTH_SCAN.
    final isAndroid12OrHigher = sdkInt == null || sdkInt >= 31;

    final permissions = isAndroid12OrHigher
        ? <Permission>[
            Permission.bluetoothConnect,
            Permission.bluetoothScan,
          ]
        : <Permission>[
            Permission.bluetooth,
            Permission.locationWhenInUse,
          ];

    final statuses = await permissions.request();
    final allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    if (allGranted) {
      return const BluetoothPermissionResult(granted: true);
    }

    final permanentlyDenied = statuses.values.any(
      (status) => status.isPermanentlyDenied,
    );

    final deniedNames = statuses.entries
        .where((e) => !e.value.isGranted && !e.value.isLimited)
        .map((e) => _labelForPermission(e.key))
        .join(', ');

    return BluetoothPermissionResult(
      granted: false,
      permanentlyDenied: permanentlyDenied,
      message: permanentlyDenied
          ? 'Missing permissions ($deniedNames). Open app settings to allow Bluetooth access.'
          : 'Bluetooth permissions required ($deniedNames) to connect to the OBD-II adapter.',
    );
  }

  Future<bool> openSettings() => openAppSettings();

  static String _labelForPermission(Permission permission) {
    if (permission == Permission.bluetoothConnect) return 'Nearby devices (Connect)';
    if (permission == Permission.bluetoothScan) return 'Nearby devices (Scan)';
    if (permission == Permission.locationWhenInUse) return 'Location (Android <=11 BT)';
    if (permission == Permission.bluetooth) return 'Bluetooth';
    return permission.toString();
  }
}

/// Represents a paired Classic Bluetooth device discoverable by the adapter.
class BluetoothDeviceInfo {
  const BluetoothDeviceInfo({
    required this.name,
    required this.address,
    required this.paired,
  });

  final String name;
  final String address;
  final bool paired;

  /// True when the device name is `OBDII` (case-insensitive), the standard
  /// identifier for ELM327 v1.5 Classic Bluetooth adapters.
  bool get isExactObdii => name.trim().toUpperCase() == 'OBDII';

  /// True when the device name looks like a compatible ELM327 / OBD-II dongle.
  bool get isLikelyObdAdapter {
    final upper = name.toUpperCase();
    return upper.contains('OBDII') ||
        upper.contains('OBD') ||
        upper.contains('ELM327') ||
        upper.contains('VGATE') ||
        upper.contains('OBDLINK');
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BluetoothDeviceInfo &&
        other.address == address &&
        other.name == name &&
        other.paired == paired;
  }

  @override
  int get hashCode => Object.hash(name, address, paired);
}

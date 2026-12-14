/// Standard Mode 01 PIDs and adapter voltage query supported by OBDrix.
enum ObdPid {
  batteryVoltage(
    command: 'ATRV',
    label: 'Battery Voltage',
    unit: 'V',
  ),
  engineRpm(
    command: '010C',
    label: 'Engine RPM',
    unit: 'rpm',
  ),
  vehicleSpeed(
    command: '010D',
    label: 'Vehicle Speed',
    unit: 'km/h',
  ),
  coolantTemp(
    command: '0105',
    label: 'Coolant Temp',
    unit: '°C',
  ),
  engineLoad(
    command: '0104',
    label: 'Engine Load',
    unit: '%',
  ),
  throttlePosition(
    command: '0111',
    label: 'Throttle Position',
    unit: '%',
  ),
  intakeAirTemp(
    command: '010F',
    label: 'Intake Air Temp',
    unit: '°C',
  ),
  shortTermFuelTrim(
    command: '0106',
    label: 'Short Fuel Trim',
    unit: '%',
  ),
  longTermFuelTrim(
    command: '0107',
    label: 'Long Fuel Trim',
    unit: '%',
  );

  const ObdPid({
    required this.command,
    required this.label,
    required this.unit,
  });

  final String command;
  final String label;
  final String unit;
}

/// Immutable snapshot of decoded live OBD-II telemetry.
class ObdLiveTelemetry {
  const ObdLiveTelemetry({
    this.batteryVoltage,
    this.rpm,
    this.speedKmh,
    this.coolantTempC,
    this.engineLoadPercent,
    this.throttlePositionPercent,
    this.intakeAirTempC,
    this.shortTermFuelTrimPercent,
    this.longTermFuelTrimPercent,
    this.updatedAt,
  });

  final double? batteryVoltage;
  final double? rpm;
  final double? speedKmh;
  final double? coolantTempC;
  final double? engineLoadPercent;
  final double? throttlePositionPercent;
  final double? intakeAirTempC;
  final double? shortTermFuelTrimPercent;
  final double? longTermFuelTrimPercent;
  final DateTime? updatedAt;

  ObdLiveTelemetry copyWith({
    double? batteryVoltage,
    double? rpm,
    double? speedKmh,
    double? coolantTempC,
    double? engineLoadPercent,
    double? throttlePositionPercent,
    double? intakeAirTempC,
    double? shortTermFuelTrimPercent,
    double? longTermFuelTrimPercent,
    DateTime? updatedAt,
  }) {
    return ObdLiveTelemetry(
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      rpm: rpm ?? this.rpm,
      speedKmh: speedKmh ?? this.speedKmh,
      coolantTempC: coolantTempC ?? this.coolantTempC,
      engineLoadPercent: engineLoadPercent ?? this.engineLoadPercent,
      throttlePositionPercent:
          throttlePositionPercent ?? this.throttlePositionPercent,
      intakeAirTempC: intakeAirTempC ?? this.intakeAirTempC,
      shortTermFuelTrimPercent:
          shortTermFuelTrimPercent ?? this.shortTermFuelTrimPercent,
      longTermFuelTrimPercent:
          longTermFuelTrimPercent ?? this.longTermFuelTrimPercent,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Whether a DTC was retrieved from Mode 03 (stored) or Mode 07 (pending).
enum DtcType {
  stored('Stored (Mode 03)'),
  pending('Pending (Mode 07)');

  const DtcType(this.label);
  final String label;
}

/// Top-level OBD-II system category encoded in the top 2 bits of a DTC word.
enum DtcSystemCategory {
  powertrain('P', 'Powertrain', 'Engine, transmission & emissions'),
  chassis('C', 'Chassis', 'ABS, steering & suspension'),
  body('B', 'Body', 'Airbags, climate & interior electronics'),
  network('U', 'Network', 'CAN / vehicle bus communication');

  const DtcSystemCategory(this.prefix, this.label, this.subtitle);

  final String prefix;
  final String label;
  final String subtitle;

  static DtcSystemCategory fromCodePrefix(String prefix) {
    switch (prefix.toUpperCase()) {
      case 'P':
        return DtcSystemCategory.powertrain;
      case 'C':
        return DtcSystemCategory.chassis;
      case 'B':
        return DtcSystemCategory.body;
      case 'U':
        return DtcSystemCategory.network;
      default:
        return DtcSystemCategory.powertrain;
    }
  }
}

/// Decoded Diagnostic Trouble Code (DTC).
class DtcCode {
  const DtcCode({
    required this.code,
    required this.type,
    required this.category,
    required this.rawHex,
    required this.description,
  });

  final String code;
  final DtcType type;
  final DtcSystemCategory category;
  final String rawHex;
  final String description;

  /// Looks up a human-readable description for common SAE J2012 DTCs,
  /// falling back to a clear system-level label when not in the local table.
  static String lookupDescription(String code, DtcSystemCategory category) {
    return _knownDescriptions[code.toUpperCase()] ??
        '${category.label} fault code ($code)';
  }

  static const Map<String, String> _knownDescriptions = {
    'P0100': 'Mass or Volume Air Flow (MAF) Circuit Malfunction',
    'P0101': 'Mass or Volume Air Flow (MAF) Circuit Range/Performance',
    'P0113': 'Intake Air Temperature (IAT) Sensor 1 Circuit High Input',
    'P0115': 'Engine Coolant Temperature (ECT) Circuit Malfunction',
    'P0118': 'Engine Coolant Temperature (ECT) Sensor Circuit High Input',
    'P0120': 'Throttle/Pedal Position Sensor/Switch A Circuit',
    'P0128': 'Coolant Thermostat (Coolant Temp Below Regulating Temp)',
    'P0130': 'O2 Sensor Circuit (Bank 1, Sensor 1)',
    'P0133': 'O2 Sensor Circuit Slow Response (Bank 1, Sensor 1)',
    'P0135': 'O2 Sensor Heater Circuit (Bank 1, Sensor 1)',
    'P0171': 'System Too Lean (Bank 1)',
    'P0172': 'System Too Rich (Bank 1)',
    'P0174': 'System Too Lean (Bank 2)',
    'P0300': 'Random / Multiple Cylinder Misfire Detected',
    'P0301': 'Cylinder 1 Misfire Detected',
    'P0302': 'Cylinder 2 Misfire Detected',
    'P0303': 'Cylinder 3 Misfire Detected',
    'P0304': 'Cylinder 4 Misfire Detected',
    'P0335': 'Crankshaft Position Sensor A Circuit Malfunction',
    'P0340': 'Camshaft Position Sensor A Circuit (Bank 1)',
    'P0401': 'Exhaust Gas Recirculation (EGR) Flow Insufficient',
    'P0420': 'Catalyst System Efficiency Below Threshold (Bank 1)',
    'P0440': 'Evaporative Emission (EVAP) System Malfunction',
    'P0442': 'Evaporative Emission (EVAP) System Small Leak Detected',
    'P0455': 'Evaporative Emission (EVAP) System Large Leak Detected',
    'P0500': 'Vehicle Speed Sensor (VSS) Malfunction',
    'P0505': 'Idle Air Control System Malfunction',
    'P0562': 'System Voltage Low',
    'P0700': 'Transmission Control System (MIL Request)',
    'C0035': 'Left Front Wheel Speed Sensor Circuit',
    'C0040': 'Right Front Wheel Speed Sensor Circuit',
    'B0001': 'Driver Frontal Stage 1 Deployment Control',
    'U0100': 'Lost Communication With ECM/PCM "A"',
    'U0101': 'Lost Communication With TCM (Transmission Control Module)',
    'U0121': 'Lost Communication With Anti-Lock Brake System (ABS) Module',
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DtcCode &&
        other.code == code &&
        other.type == type &&
        other.rawHex == rawHex;
  }

  @override
  int get hashCode => Object.hash(code, type, rawHex);
}

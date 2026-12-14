/// Supported ELM327 OBD-II protocol selection commands.
enum ObdProtocol {
  auto(
    atCommand: 'ATSP0',
    label: 'Auto',
    shortLabel: 'Auto',
    description: 'Automatic protocol detection (ATSP0)',
  ),
  can11Bit500k(
    atCommand: 'ATSP6',
    label: 'CAN 11-bit 500k',
    shortLabel: 'CAN 500k',
    description: 'ISO 15765-4 CAN 11-bit 500 kbaud (ATSP6)',
  ),
  kwpFastInit(
    atCommand: 'ATSP4',
    label: 'KWP Fast Init',
    shortLabel: 'KWP Fast',
    description: 'ISO 14230-4 KWP fast init (ATSP4)',
  );

  const ObdProtocol({
    required this.atCommand,
    required this.label,
    required this.shortLabel,
    required this.description,
  });

  /// ELM327 AT command used to set this protocol.
  final String atCommand;

  /// Human-readable protocol name.
  final String label;

  /// Compact label suitable for segmented buttons or chips.
  final String shortLabel;

  /// Detailed protocol standard description.
  final String description;
}

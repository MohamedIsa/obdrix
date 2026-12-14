/// Represents a single command/response pair in the raw AT console.
class ConsoleEntry {
  const ConsoleEntry({
    required this.timestamp,
    required this.command,
    required this.response,
    this.isError = false,
  });

  final DateTime timestamp;
  final String command;
  final String response;
  final bool isError;
}

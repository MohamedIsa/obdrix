/// Base class for all ELM327 / OBD-II transport and protocol errors.
sealed class ObdException implements Exception {
  const ObdException(this.message, {this.rawResponse});

  final String message;
  final String? rawResponse;

  @override
  String toString() =>
      rawResponse == null ? '$runtimeType: $message' : '$runtimeType: $message ($rawResponse)';
}

/// Raised when an ELM327 command exceeds its per-command timeout or the
/// adapter responds with `TIMEOUT?`.
final class ObdTimeoutException extends ObdException {
  const ObdTimeoutException(super.message, {super.rawResponse});
}

/// Raised when the ELM327 adapter reports `NO DATA`.
final class ObdNoDataException extends ObdException {
  const ObdNoDataException([
    super.message = 'Vehicle ECU returned NO DATA',
    String? rawResponse,
  ]) : super(rawResponse: rawResponse);
}

/// Raised on Bluetooth link failures, `UNABLE TO CONNECT`, or `BUS INIT: ...ERROR`.
final class ObdConnectionException extends ObdException {
  const ObdConnectionException(super.message, {super.rawResponse});
}

/// Raised when the ELM327 rejects a command (`?`) or reports a bus/adapter error.
final class ObdCommandException extends ObdException {
  const ObdCommandException(super.message, {super.rawResponse});
}

sealed class ApResult<T> {
  const ApResult();
}

final class ApSuccess<T> extends ApResult<T> {
  const ApSuccess(this.value);

  final T value;
}

final class ApFailed<T> extends ApResult<T> {
  const ApFailed(this.failure);

  final ApFailure failure;
}

enum ApErrorCode {
  validation,
  authorization,
  conflict,
  offline,
  timeout,
  unavailable,
  unknown,
}

final class ApFailure {
  const ApFailure({
    required this.code,
    required this.message,
    this.retryable = false,
    this.correlationId,
  });

  final ApErrorCode code;
  final String message;
  final bool retryable;
  final ApCorrelationId? correlationId;
}

extension type const ApCorrelationId(String value) {}
extension type const ApIdempotencyKey(String value) {}

final class ApEntityVersion {
  const ApEntityVersion(this.value)
    : assert(value >= 0, 'Version cannot be negative.');

  final int value;
}

abstract interface class ApClock {
  DateTime nowUtc();
}

abstract interface class ApLogger {
  void debug(
    String event, {
    ApCorrelationId? correlationId,
    Map<String, Object?> attributes = const {},
  });

  void info(
    String event, {
    ApCorrelationId? correlationId,
    Map<String, Object?> attributes = const {},
  });

  void warning(
    String event, {
    ApCorrelationId? correlationId,
    Map<String, Object?> attributes = const {},
  });

  void error(
    String event, {
    ApCorrelationId? correlationId,
    Map<String, Object?> attributes = const {},
  });
}

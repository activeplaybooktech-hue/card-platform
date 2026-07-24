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

final class SystemApClock implements ApClock {
  const SystemApClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

abstract interface class ApCancellationToken {
  bool get isCancelled;

  void throwIfCancelled();
}

final class ApOperationCancelled implements Exception {
  const ApOperationCancelled();
}

final class ApPageResult<T> {
  const ApPageResult({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<T> items;
  final bool hasMore;
  final String? nextCursor;
}

extension type const ApIdentifier(String value) {}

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

sealed class ApScreenState<T> {
  const ApScreenState();
}

final class ApScreenInitial<T> extends ApScreenState<T> {
  const ApScreenInitial();
}

final class ApScreenLoading<T> extends ApScreenState<T> {
  const ApScreenLoading();
}

final class ApScreenContent<T> extends ApScreenState<T> {
  const ApScreenContent(this.value);

  final T value;
}

final class ApScreenEmpty<T> extends ApScreenState<T> {
  const ApScreenEmpty();
}

final class ApScreenOfflineWithCache<T> extends ApScreenState<T> {
  const ApScreenOfflineWithCache(this.value);

  final T value;
}

final class ApScreenOfflineWithoutCache<T> extends ApScreenState<T> {
  const ApScreenOfflineWithoutCache();
}

final class ApScreenRecoverableError<T> extends ApScreenState<T> {
  const ApScreenRecoverableError(this.failure);

  final ApFailure failure;
}

final class ApScreenBlockingError<T> extends ApScreenState<T> {
  const ApScreenBlockingError(this.failure);

  final ApFailure failure;
}

final class ApScreenPermissionRequired<T> extends ApScreenState<T> {
  const ApScreenPermissionRequired();
}

final class ApScreenPermissionDenied<T> extends ApScreenState<T> {
  const ApScreenPermissionDenied();
}

final class ApScreenSessionExpired<T> extends ApScreenState<T> {
  const ApScreenSessionExpired();
}

final class ApScreenReadOnly<T> extends ApScreenState<T> {
  const ApScreenReadOnly([this.value]);

  final T? value;
}

sealed class ApActionState {
  const ApActionState();
}

final class ApActionIdle extends ApActionState {
  const ApActionIdle();
}

final class ApActionRunning extends ApActionState {
  const ApActionRunning();
}

final class ApActionSucceeded extends ApActionState {
  const ApActionSucceeded();
}

final class ApActionFailed extends ApActionState {
  const ApActionFailed(this.failure);

  final ApFailure failure;
}

sealed class ApOperationState<T> {
  const ApOperationState();
}

final class ApOperationIdle<T> extends ApOperationState<T> {
  const ApOperationIdle();
}

final class ApOperationRunning<T> extends ApOperationState<T> {
  const ApOperationRunning();
}

final class ApOperationSucceeded<T> extends ApOperationState<T> {
  const ApOperationSucceeded(this.value);
  final T value;
}

final class ApOperationFailed<T> extends ApOperationState<T> {
  const ApOperationFailed(this.failure);
  final ApFailure failure;
}

enum ApRefreshState { idle, refreshing, failed }

final class ApPaginationState<T> {
  const ApPaginationState({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.failure,
  });

  final List<T> items;
  final String? nextCursor;
  final bool isLoadingMore;
  final ApFailure? failure;
}

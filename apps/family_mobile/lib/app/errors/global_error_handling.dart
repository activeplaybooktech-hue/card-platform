import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/foundation.dart';

abstract interface class ApErrorReporter {
  Future<void> report(
    Object error,
    StackTrace stackTrace, {
    ApCorrelationId? correlationId,
  });
}

final class ConsoleErrorReporter implements ApErrorReporter {
  const ConsoleErrorReporter();

  @override
  Future<void> report(
    Object error,
    StackTrace stackTrace, {
    ApCorrelationId? correlationId,
  }) async {
    debugPrint(
      'Uncaught application error (${correlationId?.value ?? 'none'})',
    );
  }
}

final class NoOpErrorReporter implements ApErrorReporter {
  const NoOpErrorReporter();

  @override
  Future<void> report(
    Object error,
    StackTrace stackTrace, {
    ApCorrelationId? correlationId,
  }) async {}
}

final class ApUncaughtErrorHandler {
  const ApUncaughtErrorHandler(this.reporter);
  final ApErrorReporter reporter;

  void install() {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      unawaited(
        reporter.report(details.exception, details.stack ?? StackTrace.current),
      );
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      unawaited(reporter.report(error, stack));
      return true;
    };
  }
}

final class ApFailureMapper {
  const ApFailureMapper();

  ApFailure map(Object error, {ApCorrelationId? correlationId}) => ApFailure(
    code: error is TimeoutException ? ApErrorCode.timeout : ApErrorCode.unknown,
    message: 'operation_failed',
    retryable: error is TimeoutException,
    correlationId: correlationId,
  );
}

final class ApFatalErrorViewModel {
  const ApFatalErrorViewModel({
    required this.titleKey,
    required this.messageKey,
    required this.canRetry,
  });
  final String titleKey;
  final String messageKey;
  final bool canRetry;
}

final class ApCorrelationContext {
  const ApCorrelationContext(this.correlationId);
  final ApCorrelationId correlationId;
}

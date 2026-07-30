import 'package:ap_foundation/ap_foundation.dart';

enum AppLogSeverity { debug, info, warning, error, fatal }

final class AppLogRecord {
  const AppLogRecord({
    required this.severity,
    required this.operation,
    required this.environment,
    required this.appVersion,
    required this.metadata,
    this.correlationId,
  });

  final AppLogSeverity severity;
  final String operation;
  final String environment;
  final String appVersion;
  final ApCorrelationId? correlationId;
  final Map<String, Object?> metadata;
}

abstract interface class AppLogger {
  void log(AppLogRecord record);
}

final class ConsoleLogger implements AppLogger {
  const ConsoleLogger({this.enabled = true});
  final bool enabled;

  @override
  void log(AppLogRecord record) {
    if (!enabled) return;
    // ignore: avoid_print
    print(<String, Object?>{
      'severity': record.severity.name,
      'operation': record.operation,
      'environment': record.environment,
      'appVersion': record.appVersion,
      'correlationId': record.correlationId?.value,
      'metadata': PrivacyRedactor().redact(record.metadata),
    });
  }
}

final class AppMetric {
  const AppMetric(this.name, this.value, {this.attributes = const {}});
  final String name;
  final num value;
  final Map<String, Object?> attributes;
}

abstract interface class AppSpan {
  void finish();
}

abstract interface class PerformanceTracer {
  AppSpan startSpan(String operation, {ApCorrelationId? correlationId});
}

abstract interface class BreadcrumbRecorder {
  void record(String operation, Map<String, Object?> metadata);
}

final class NoOpBreadcrumbRecorder implements BreadcrumbRecorder {
  const NoOpBreadcrumbRecorder();

  @override
  void record(String operation, Map<String, Object?> metadata) {}
}

abstract interface class CrashReporter {
  Future<void> report(Object error, StackTrace stackTrace);
}

final class NoOpCrashReporter implements CrashReporter {
  const NoOpCrashReporter();

  @override
  Future<void> report(Object error, StackTrace stackTrace) async {}
}

final class PrivacyRedactor {
  const PrivacyRedactor();

  static final RegExp _sensitive = RegExp(
    r'authorization|cookie|password|secret|token|activation|license|payment|'
    r'camera|child.?profile|secure.?storage|refresh',
    caseSensitive: false,
  );

  Map<String, Object?> redact(Map<String, Object?> attributes) =>
      <String, Object?>{
        for (final MapEntry<String, Object?> entry in attributes.entries)
          entry.key: _sensitive.hasMatch(entry.key)
              ? '[REDACTED]'
              : _redactValue(entry.value),
      };

  Object? _redactValue(Object? value) {
    if (value is Map<String, Object?>) return redact(value);
    if (value is Iterable<Object?>) {
      return value.map<Object?>(_redactValue).toList(growable: false);
    }
    return value;
  }
}

final class ConsentAwareTelemetry {
  const ConsentAwareTelemetry({required this.hasConsent, required this.logger});
  final bool hasConsent;
  final AppLogger logger;

  void log(AppLogRecord record) {
    if (hasConsent) logger.log(record);
  }
}

final class ApTraceContext {
  const ApTraceContext({required this.correlationId, this.traceId});

  final ApCorrelationId correlationId;
  final String? traceId;
}

Map<String, Object?> redactTelemetryAttributes(
  Map<String, Object?> attributes,
) => const PrivacyRedactor().redact(attributes);

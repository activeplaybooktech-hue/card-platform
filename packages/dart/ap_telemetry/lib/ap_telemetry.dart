import 'package:ap_foundation/ap_foundation.dart';

final class ApTraceContext {
  const ApTraceContext({required this.correlationId, this.traceId});

  final ApCorrelationId correlationId;
  final String? traceId;
}

Map<String, Object?> redactTelemetryAttributes(
  Map<String, Object?> attributes,
) {
  final RegExp sensitive = RegExp(
    r'authorization|cookie|password|secret|token',
    caseSensitive: false,
  );
  return <String, Object?>{
    for (final MapEntry<String, Object?> entry in attributes.entries)
      entry.key: sensitive.hasMatch(entry.key) ? '[REDACTED]' : entry.value,
  };
}

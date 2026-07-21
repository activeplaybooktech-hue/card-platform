export interface TelemetryContext {
  readonly correlationId: string;
  readonly traceId?: string;
}

export interface StructuredLogRecord extends TelemetryContext {
  readonly level: "debug" | "info" | "warn" | "error";
  readonly event: string;
  readonly attributes?: Readonly<Record<string, unknown>>;
}

export interface ApLogger {
  write(record: StructuredLogRecord): void;
}

const sensitiveKey = /authorization|cookie|password|secret|token/i;

export const redactAttributes = (
  attributes: Readonly<Record<string, unknown>>
): Readonly<Record<string, unknown>> =>
  Object.fromEntries(
    Object.entries(attributes).map(([key, value]) => [
      key,
      sensitiveKey.test(key) ? "[REDACTED]" : value
    ])
  );

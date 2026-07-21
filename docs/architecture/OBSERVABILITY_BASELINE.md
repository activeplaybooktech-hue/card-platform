# Observability Baseline

CODEX-000 provides local-only OpenTelemetry and structured logging abstractions:

- request/job/workflow correlation ID;
- W3C trace context propagation;
- structured logger interfaces with redaction-first fields;
- console span exporter for local development;
- no production collector/backend configuration.

Forbidden log data includes credentials, tokens, activation secrets, payment data, raw auth payload, child data, camera frames and provider prompts containing sensitive input. Tests exercise redaction and correlation propagation.

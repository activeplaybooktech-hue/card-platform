# Observability and Redaction

`ap_telemetry` owns provider-neutral logs, metrics, spans, breadcrumbs, crash
reporting and consent-aware routing. Records include environment, version,
operation, severity and optional correlation ID. Privacy redaction covers
credentials, activation/license/payment values, camera data, child-profile
data and secure-storage content before a sink receives metadata.

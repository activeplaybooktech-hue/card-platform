# Dart client generation handoff

Canonical input: `contracts/openapi/platform-api-1.1.yaml`
Reserved output: `packages/dart/ap_networking/lib/src/generated/`
Required header: `DO NOT EDIT MANUALLY.`

CODEX-000 does not select or install a Java/Dart OpenAPI client generator because the workstation has neither Dart nor Java and no generator dependency has passed a dedicated compatibility review. A follow-up contract task must compare generated nullability, sealed unions, OpenAPI 3.1.1 support, command headers, and cancellation behavior before approving a tool. It must generate only transport models/client plumbing; domain behavior stays in handwritten ports.

Until then, `ap_networking` exposes provider-neutral request/response/interceptor interfaces and must not contain handwritten DTO copies of canonical contracts.

# MASVS Control Matrix

This is a planning matrix, not a compliance claim. The exact current OWASP
version requires approved network verification.

| Family | Status | Current evidence | Next gate |
|---|---|---|---|
| STORAGE | PARTIAL | storage port, classification | native adapter review |
| CRYPTO | BACKLOG | signed-config/public-key port | approved algorithm/keys |
| AUTH | PARTIAL | auth/recent-auth ports | provider task |
| NETWORK | PARTIAL | repository/API boundary | TLS/provider tests |
| PLATFORM | PARTIAL | lifecycle/integrity ports | native attestation spike |
| CODE | PARTIAL | pinned toolchain, CI analysis | obfuscation review |
| RESILIENCE | BACKLOG | integrity hint policy | device testing |
| PRIVACY | PARTIAL | redaction and camera rule | privacy audit |

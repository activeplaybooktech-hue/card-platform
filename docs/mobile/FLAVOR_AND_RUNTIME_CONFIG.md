# Flavor and Runtime Configuration

Dev, staging and prod use separate Dart entrypoints and Android application
identifiers. Runtime configuration contains public build-time values only and
is validated before use. Production rejects mock providers. No endpoint default
is a functioning production connection; `.invalid` safe defaults fail closed.

Environment icon badges and iOS schemes remain blocked pending approved assets
and macOS verification.

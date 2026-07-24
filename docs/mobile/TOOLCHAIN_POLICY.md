# Mobile Toolchain Policy

`toolchain.json`, ADR-004 and the dependency register pin Flutter `3.44.6`,
Dart `3.12.2`, JDK 21 and Android SDK/build-tools 36. Doctor reports missing or
incompatible tools but never installs or upgrades them. iOS builds require
macOS/Xcode and run without codesigning in CI until release credentials are
separately approved.

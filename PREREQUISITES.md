# CODEX-000 prerequisites

Status on the audited Windows workstation on `2026-07-17`:

| Tool              |  Required version |                                                                       Verified version | Audit status                      | Installation                             |
| ----------------- | ----------------: | -------------------------------------------------------------------------------------: | --------------------------------- | ---------------------------------------- |
| Git               | `2.45.2` or newer |                                                                             compatible | Installed                         | Existing workstation installation        |
| Node.js           |         `22.16.0` |                                                                              `22.16.0` | Installed                         | Existing workstation installation        |
| Corepack          |          `0.32.0` |                                                                             compatible | Installed                         | Existing workstation installation        |
| pnpm              |         `10.33.0` |                                                                              `10.33.0` | Installed                         | Existing workstation installation        |
| Flutter           |          `3.44.6` |                                                                        `3.44.6 stable` | Installed / verified              | `D:\DevTools\ActivePlaybook\flutter`     |
| Dart              |          `3.12.2` |                                                                               `3.12.2` | Installed / verified              | Supplied by Flutter                      |
| Docker Desktop    |          `4.82.0` |                                                                               `4.82.0` | Installed / daemon verified       | WSL2 backend; data root `D:\DockerData`  |
| Supabase CLI      |         `2.109.1` |                                                                              `2.109.1` | Installed / verified              | `D:\DevTools\ActivePlaybook\supabase`    |
| Temporal CLI      |           `1.8.0` |                                                                                `1.8.0` | Installed / local server verified | `D:\DevTools\ActivePlaybook\temporal`    |
| Terraform         |          `1.15.8` |                                                                               `1.15.8` | Installed / validate verified     | `D:\DevTools\ActivePlaybook\terraform`   |
| JDK               | Flutter-supported |                                                                   Temurin `21.0.11+10` | Installed / verified              | `D:\DevTools\ActivePlaybook\jdk-21`      |
| Android SDK / adb | Flutter-supported | platform `36`, build-tools `36.0.0`, NDK `28.2.13676358`, CMake `3.22.1`, adb `37.0.1` | Installed / debug APK verified    | `D:\DevTools\ActivePlaybook\android-sdk` |
| Gitleaks          |          `8.30.1` |                                                                               `8.30.1` | Installed / scan verified         | `D:\DevTools\ActivePlaybook\gitleaks`    |

## Windows platform state

- Windows registry `LongPathsEnabled=1`.
- Git `core.longpaths=true`.
- User environment defines `FLUTTER_ROOT`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`, `JAVA_HOME`, `PUB_CACHE`, and `GRADLE_USER_HOME`; all required tool directories are present in the user `PATH`.
- Docker Desktop uses WSL2 and was initialized without signing into a Docker account. Organization licensing remains an Owner/legal review item.
- Docker/Supabase local images were pruned after validation and the Docker VHD was compacted. The first Android native build subsequently installed Flutter-required Gradle, NDK, CMake and build-cache artifacts; about 5.2 GB remained free on D: after final regression. The local service images will be downloaded again when the stack is next started.
- `flutter doctor -v` passes the Flutter, Android and Chrome checks. Visual Studio is not installed, so Windows desktop builds are not enabled; that target is outside the Android bootstrap scope.
- Android SDK licenses are accepted. `app-debug.apk` builds and passes `aapt` manifest plus `apksigner` verification. `adb` is installed and its server responds, but `adb devices -l` reported no connected Android target on 2026-07-17. Hardware virtualization is disabled in firmware, so no local AVD was added.
- iOS runner structure and identifiers are checked on Windows; compilation requires macOS/Xcode. CI defines a macOS no-codesign build smoke without production signing or credentials.
- Terraform remains subject to the BUSL-1.1 review recorded in the dependency register; CODEX-000 only performs provider-free local validation.

Open a new terminal after workstation installation so it inherits the persistent user environment. Run `pnpm run doctor` before repository work.

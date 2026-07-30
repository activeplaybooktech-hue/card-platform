import { existsSync, readFileSync, readdirSync } from "node:fs";
import { resolve } from "node:path";
import { run } from "./process.mjs";
import {
  configuredMobileConfigPath,
  exampleMobileConfigPath,
  readAndValidateAndroidSigning,
  readAndValidateMobileConfig
} from "./staging-config.mjs";

const action = process.argv[2];
const root = process.cwd();
const packageRoot = resolve(root, "packages/dart");
const packagePaths = readdirSync(packageRoot, { withFileTypes: true })
  .filter((entry) => entry.isDirectory())
  .map((entry) => resolve(packageRoot, entry.name));
const appPath = resolve(root, "apps/family_mobile");
const localRealMobileConfigPath = resolve(root, "config/local-real/mobile.dart-defines.json");

const flutter = process.platform === "win32" ? "flutter.bat" : "flutter";
const dart = process.platform === "win32" ? "dart.bat" : "dart";

const hasTests = (path) => {
  const testRoot = resolve(path, "test");
  return (
    existsSync(testRoot) &&
    readdirSync(testRoot, { recursive: true }).some((entry) => String(entry).endsWith("_test.dart"))
  );
};

const usesFlutter = (path) =>
  readFileSync(resolve(path, "pubspec.yaml"), "utf8").includes("sdk: flutter");

const stagingDefineArgument = (filePath) => `--dart-define-from-file=${filePath}`;

const deployableStagingConfigPath = () => {
  const filePath = configuredMobileConfigPath();
  readAndValidateMobileConfig(filePath);
  return filePath;
};

const actions = {
  format: async () => run(dart, ["format", "apps/family_mobile", "packages/dart"]),
  "format-check": async () =>
    run(dart, [
      "format",
      "--output=none",
      "--set-exit-if-changed",
      "apps/family_mobile",
      "packages/dart"
    ]),
  analyze: async () => run(flutter, ["analyze"], { cwd: root }),
  test: async () => {
    for (const path of [...packagePaths, appPath].filter(hasTests)) {
      await run(usesFlutter(path) ? flutter : dart, ["test"], { cwd: path });
    }
  },
  "test-identity-household": async () => {
    for (const featurePath of ["test/features/identity", "test/features/household"]) {
      if (existsSync(resolve(appPath, featurePath))) {
        await run(flutter, ["test", featurePath], { cwd: appPath });
      }
    }
  },
  "native-check": async () => run("node", ["tools/scripts/native-mobile-check.mjs"]),
  "build-smoke": async () => run(flutter, ["build", "bundle", "--debug"], { cwd: appPath }),
  "run-dev": async () =>
    run(flutter, ["run", "--flavor", "dev", "-t", "lib/main_dev.dart"], { cwd: appPath }),
  "run-staging": async () =>
    run(
      flutter,
      [
        "run",
        "--flavor",
        "staging",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(deployableStagingConfigPath())
      ],
      {
        cwd: appPath
      }
    ),
  "run-web-dev": async () =>
    run(flutter, ["run", "-d", "chrome", "-t", "lib/main_dev.dart"], { cwd: appPath }),
  "run-web-staging": async () =>
    run(
      flutter,
      [
        "run",
        "-d",
        "chrome",
        "--web-hostname",
        "127.0.0.1",
        "--web-port",
        "7358",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(deployableStagingConfigPath())
      ],
      { cwd: appPath }
    ),
  "run-web-local-real": async () =>
    run(
      flutter,
      [
        "run",
        "-d",
        "chrome",
        "--web-hostname",
        "127.0.0.1",
        "--web-port",
        "7358",
        "-t",
        "lib/main_local_real.dart",
        stagingDefineArgument(localRealMobileConfigPath)
      ],
      { cwd: appPath }
    ),
  "run-windows-dev": async () =>
    run(flutter, ["run", "-d", "windows", "-t", "lib/main_dev.dart"], { cwd: appPath }),
  "build-dev": async () =>
    run(flutter, ["build", "apk", "--debug", "--flavor", "dev", "-t", "lib/main_dev.dart"], {
      cwd: appPath
    }),
  "build-staging": async () =>
    run(
      flutter,
      [
        "build",
        "apk",
        "--debug",
        "--flavor",
        "staging",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(deployableStagingConfigPath())
      ],
      { cwd: appPath }
    ),
  "build-staging-smoke": async () => {
    readAndValidateMobileConfig(exampleMobileConfigPath, { deployable: false });
    await run(
      flutter,
      [
        "build",
        "apk",
        "--debug",
        "--flavor",
        "staging",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(exampleMobileConfigPath)
      ],
      { cwd: appPath }
    );
  },
  "build-staging-release": async () => {
    const filePath = deployableStagingConfigPath();
    readAndValidateAndroidSigning();
    await run(
      flutter,
      [
        "build",
        "appbundle",
        "--release",
        "--flavor",
        "staging",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(filePath)
      ],
      { cwd: appPath }
    );
  },
  "build-web-dev": async () =>
    run(flutter, ["build", "web", "--debug", "-t", "lib/main_dev.dart"], {
      cwd: appPath
    }),
  "build-web-staging": async () =>
    run(
      flutter,
      [
        "build",
        "web",
        "--debug",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(deployableStagingConfigPath())
      ],
      { cwd: appPath }
    ),
  "build-web-staging-smoke": async () => {
    readAndValidateMobileConfig(exampleMobileConfigPath, { deployable: false });
    await run(
      flutter,
      [
        "build",
        "web",
        "--debug",
        "-t",
        "lib/main_staging.dart",
        stagingDefineArgument(exampleMobileConfigPath)
      ],
      { cwd: appPath }
    );
  },
  "build-web-local-real": async () =>
    run(
      flutter,
      [
        "build",
        "web",
        "--debug",
        "-t",
        "lib/main_local_real.dart",
        stagingDefineArgument(localRealMobileConfigPath)
      ],
      { cwd: appPath }
    ),
  "build-windows-dev": async () =>
    run(flutter, ["build", "windows", "--debug", "-t", "lib/main_dev.dart"], {
      cwd: appPath
    }),
  "build-prod": async () =>
    run(
      flutter,
      ["build", "appbundle", "--release", "--flavor", "prod", "-t", "lib/main_prod.dart"],
      { cwd: appPath }
    ),
  "build-android-debug": async () =>
    run(flutter, ["build", "apk", "--debug", "--flavor", "dev", "-t", "lib/main_dev.dart"], {
      cwd: appPath
    }),
  "build-ios-debug": async () => {
    if (process.platform !== "darwin") {
      throw new Error("iOS build smoke requires macOS/Xcode; run native-check on other platforms.");
    }
    await run(flutter, ["build", "ios", "--debug", "--no-codesign"], { cwd: appPath });
  },
  run: async () => run(flutter, ["run"], { cwd: appPath })
};

const selected = actions[action];
if (!selected) throw new Error(`Unsupported Flutter workspace action: ${String(action)}`);
await selected();

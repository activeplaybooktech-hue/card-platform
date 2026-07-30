import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const mobileRoot = resolve(root, "apps/family_mobile");
const failures = [];

const requireFile = (relativePath) => {
  const absolutePath = resolve(mobileRoot, relativePath);
  if (!existsSync(absolutePath)) {
    failures.push(`Missing native runner file: ${relativePath}`);
    return "";
  }
  return readFileSync(absolutePath, "utf8");
};

const expectText = (content, expected, source) => {
  if (!content.includes(expected)) {
    failures.push(`${source} must contain ${JSON.stringify(expected)}`);
  }
};

const androidGradle = requireFile("android/app/build.gradle.kts");
const androidManifest = requireFile("android/app/src/main/AndroidManifest.xml");
const mainActivity = requireFile(
  "android/app/src/main/kotlin/com/activeplaybook/family/MainActivity.kt"
);
const iosProject = requireFile("ios/Runner.xcodeproj/project.pbxproj");
const iosInfo = requireFile("ios/Runner/Info.plist");
const webIndex = requireFile("web/index.html");
const webManifest = requireFile("web/manifest.json");
const windowsCmake = requireFile("windows/CMakeLists.txt");
const windowsMain = requireFile("windows/runner/main.cpp");
const windowsResources = requireFile("windows/runner/Runner.rc");
const windowsWindow = requireFile("windows/runner/win32_window.cpp");
const metadata = requireFile(".metadata");

for (const relativePath of [
  "android/gradle/wrapper/gradle-wrapper.properties",
  "ios/Runner/AppDelegate.swift",
  "ios/Runner/SceneDelegate.swift",
  "ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata",
  "ios/Runner.xcworkspace/contents.xcworkspacedata",
  "ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json",
  "windows/flutter/CMakeLists.txt",
  "windows/runner/CMakeLists.txt",
  "windows/runner/flutter_window.cpp",
  "web/index.html",
  "web/manifest.json"
]) {
  requireFile(relativePath);
}

expectText(androidGradle, 'namespace = "com.activeplaybook.family"', "Android Gradle config");
expectText(androidGradle, 'applicationId = "com.activeplaybook.family"', "Android Gradle config");
expectText(androidManifest, 'android:label="${appName}"', "Android manifest");
expectText(
  androidManifest,
  '<uses-permission android:name="android.permission.INTERNET"/>',
  "Android manifest"
);
expectText(androidGradle, 'create("dev")', "Android Gradle flavors");
expectText(androidGradle, 'applicationIdSuffix = ".dev"', "Android dev flavor");
expectText(androidGradle, 'create("staging")', "Android Gradle flavors");
expectText(androidGradle, 'applicationIdSuffix = ".staging"', "Android staging flavor");
expectText(androidGradle, 'create("prod")', "Android Gradle flavors");
expectText(androidGradle, 'rootProject.file("key.properties")', "Android release signing");
expectText(androidGradle, 'create("release")', "Android release signing");
expectText(mainActivity, "package com.activeplaybook.family", "Android MainActivity");
expectText(iosProject, "PRODUCT_BUNDLE_IDENTIFIER = com.activeplaybook.family;", "iOS project");
expectText(
  iosProject,
  "PRODUCT_BUNDLE_IDENTIFIER = com.activeplaybook.family.RunnerTests;",
  "iOS test target"
);
expectText(iosProject, 'ORGANIZATIONNAME = "Active Playbook";', "iOS project organization");
expectText(iosInfo, "<string>Active Playbook</string>", "iOS Info.plist");
expectText(webIndex, "<title>Active Playbook</title>", "Web index");
expectText(webManifest, '"name": "Active Playbook"', "Web manifest");
expectText(webManifest, '"orientation": "any"', "Web manifest");
expectText(webManifest, '"background_color": "#F4F7FB"', "Web manifest");
expectText(webManifest, '"theme_color": "#01235E"', "Web manifest");
expectText(windowsCmake, 'set(BINARY_NAME "active_playbook_family_dev")', "Windows CMake config");
expectText(windowsMain, 'window.Create(L"Active Playbook"', "Windows runner");
expectText(windowsResources, 'VALUE "ProductName", "Active Playbook"', "Windows resources");
expectText(windowsWindow, "LoadIcon(nullptr, IDI_APPLICATION)", "Windows runner icon fallback");
expectText(metadata, "- platform: android", "Flutter metadata");
expectText(metadata, "- platform: ios", "Flutter metadata");
expectText(metadata, "- platform: web", "Flutter metadata");
expectText(metadata, "- platform: windows", "Flutter metadata");

for (const placeholderPath of [
  "web/favicon.png",
  "web/icons/Icon-192.png",
  "web/icons/Icon-512.png",
  "windows/runner/resources/app_icon.ico"
]) {
  if (existsSync(resolve(mobileRoot, placeholderPath))) {
    failures.push(`Unapproved generated placeholder icon remains: ${placeholderPath}`);
  }
}

for (const forbidden of [
  "com.activeplaybook.family_mobile",
  "com.activeplaybook.familyMobile",
  'signingConfig = signingConfigs.getByName("debug")'
]) {
  if (
    [
      androidGradle,
      androidManifest,
      mainActivity,
      iosProject,
      iosInfo,
      webIndex,
      webManifest,
      windowsCmake,
      windowsMain,
      windowsResources,
      windowsWindow
    ].some((text) => text.includes(forbidden))
  ) {
    failures.push(`Forbidden native scaffold value remains: ${forbidden}`);
  }
}

if (
  existsSync(
    resolve(
      mobileRoot,
      "android/app/src/main/kotlin/com/activeplaybook/family_mobile/MainActivity.kt"
    )
  )
) {
  failures.push(
    "Obsolete Android MainActivity remains in package com.activeplaybook.family_mobile"
  );
}

if (failures.length > 0) {
  throw new Error(
    `Native mobile structure/configuration check failed:\n- ${failures.join("\n- ")}`
  );
}

console.log("Family runner structure/configuration is valid for Android, iOS, Web and Windows.");

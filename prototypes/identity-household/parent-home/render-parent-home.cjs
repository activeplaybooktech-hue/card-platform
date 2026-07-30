const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");
const { pathToFileURL } = require("node:url");

const screenId = "SCREEN-IH-PARENT-HOME";
const applicableStates = [
  "DEFAULT",
  "LOADING",
  "EMPTY",
  "SUCCESS",
  "ERROR_RECOVERABLE",
  "ERROR_BLOCKING",
  "OFFLINE",
  "PERMISSION_DENIED",
  "SESSION_EXPIRED",
  "READ_ONLY",
  "REDUCED_MOTION",
  "LARGE_TEXT",
];
const viewports = [
  { width: 360, height: 800 },
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 },
  { width: 1440, height: 900 },
];
const auditViewports = [
  { width: 320, height: 700, expectedClass: "compact" },
  { width: 599, height: 800, expectedClass: "compact" },
  { width: 600, height: 800, expectedClass: "medium" },
  { width: 839, height: 700, expectedClass: "medium" },
  { width: 840, height: 620, expectedClass: "expanded" },
  { width: 1200, height: 760, expectedClass: "large" },
];

const chromeCandidates = [
  process.env.CHROME_BIN,
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
].filter(Boolean);
const executablePath = chromeCandidates.find((candidate) => fs.existsSync(candidate));
if (!executablePath) throw new Error("Không tìm thấy Chrome hoặc Edge cục bộ để render.");

const prototypeFile = path.join(__dirname, "index.html");
const outputDirectory = path.resolve(__dirname, "../../../design/screens/identity-household", screenId);
fs.mkdirSync(outputDirectory, { recursive: true });
const profileDirectory = fs.mkdtempSync(path.join(os.tmpdir(), "parent-home-review-"));

const commonArguments = [
  `--user-data-dir=${profileDirectory}`,
  "--headless=new",
  "--disable-background-networking",
  "--disable-background-mode",
  "--disable-component-update",
  "--disable-extensions",
  "--disable-sync",
  "--disable-gpu",
  "--hide-scrollbars",
  "--metrics-recording-only",
  "--no-first-run",
  "--no-default-browser-check",
  "--no-sandbox",
  "--allow-file-access-from-files",
  "--run-all-compositor-stages-before-draw",
  "--virtual-time-budget=1200",
  "--force-device-scale-factor=1",
];

function buildUrl(state, textScale, captureWidth) {
  const url = new URL(pathToFileURL(prototypeFile));
  url.searchParams.set("state", state);
  if (textScale) url.searchParams.set("textScale", String(textScale));
  if (captureWidth) url.searchParams.set("captureWidth", String(captureWidth));
  return url.href;
}

function dumpDom(state, viewport, textScale, captureWidth = viewport.width) {
  const result = spawnSync(executablePath, [
    `--window-size=${viewport.width},${viewport.height}`,
    "--dump-dom",
    ...commonArguments,
    buildUrl(state, textScale, captureWidth),
  ], {
    encoding: "utf8",
    maxBuffer: 12 * 1024 * 1024,
    timeout: 30000,
  });
  if (result.status !== 0) {
    throw new Error(`${state} không thể mở tại ${viewport.width}x${viewport.height}: ${result.stderr}`);
  }
  for (const marker of [
    'data-visual-review-ready="true"',
    'data-user-language-gate="passed"',
    'data-layout-audit="passed"',
  ]) {
    if (!result.stdout.includes(marker)) {
      throw new Error(`${state} ${viewport.width}x${viewport.height} thiếu ${marker}.`);
    }
  }
  if (result.stdout.includes("Bản thiết kế này chưa sẵn sàng để xem")) {
    throw new Error(`${state} ${viewport.width}x${viewport.height} bị chặn trước review.`);
  }
  return {
    widthClass: result.stdout.match(/data-width-class="([^"]+)"/)?.[1] || "unknown",
    viewportWidth: Number(result.stdout.match(/data-viewport-width="([^"]+)"/)?.[1] || 0),
  };
}

try {
  const audit = [];
  for (const viewport of auditViewports) {
    // Give Chrome enough outer width while the prototype's container is fixed
    // to the requested canonical logical width.
    const resolved = dumpDom("DEFAULT", {
      width: viewport.width + 22,
      height: viewport.height,
    }, undefined, viewport.width);
    const widthClass = resolved.widthClass;
    if (widthClass !== viewport.expectedClass) {
      throw new Error(
        `Breakpoint ${viewport.width} expected ${viewport.expectedClass} but resolved ${widthClass} at inner width ${resolved.viewportWidth}.`,
      );
    }
    audit.push({
      viewport: `${viewport.width}x${viewport.height}`,
      widthClass,
      layout: "PASSED",
      language: "PASSED",
    });
  }
  const largeTextResolved = dumpDom(
    "LARGE_TEXT",
    { width: 412, height: 844 },
    2,
    390,
  );
  audit.push({
    viewport: "390x844@2.0",
    widthClass: largeTextResolved.widthClass,
    layout: "PASSED",
    language: "PASSED",
  });

  const renders = [];
  for (const state of applicableStates) {
    dumpDom(state, { width: 390, height: 844 });
    for (const viewport of viewports) {
      const filename = `${screenId}__${state}__${viewport.width}x${viewport.height}__v2.png`;
      const outputFile = path.join(outputDirectory, filename);
      if (fs.existsSync(outputFile) && fs.statSync(outputFile).size > 0) {
        renders.push({
          state,
          viewport: `${viewport.width}x${viewport.height}`,
          filename,
          bytes: fs.statSync(outputFile).size,
        });
        continue;
      }
      const result = spawnSync(executablePath, [
        `--window-size=${viewport.width},${viewport.height}`,
        `--screenshot=${outputFile}`,
        ...commonArguments,
        buildUrl(state, undefined, viewport.width),
      ], {
        encoding: "utf8",
        maxBuffer: 8 * 1024 * 1024,
        timeout: 30000,
      });
      if (result.status !== 0) {
        throw new Error(`${state} không thể render ${viewport.width}x${viewport.height}: ${result.stderr}`);
      }
      if (!fs.existsSync(outputFile) || fs.statSync(outputFile).size === 0) {
        throw new Error(`${filename} không được tạo.`);
      }
      renders.push({
        state,
        viewport: `${viewport.width}x${viewport.height}`,
        filename,
        bytes: fs.statSync(outputFile).size,
      });
    }
  }

  process.stdout.write(`${JSON.stringify({
    screenId,
    applicableStates: applicableStates.length,
    renders: renders.length,
    responsiveAudit: audit,
    files: renders,
  }, null, 2)}\n`);
} finally {
  fs.rmSync(profileDirectory, { recursive: true, force: true });
}

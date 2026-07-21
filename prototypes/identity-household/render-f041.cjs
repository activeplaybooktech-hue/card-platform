const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { pathToFileURL } = require('node:url');

const states = [
  'DEFAULT',
  'LOADING',
  'EMPTY',
  'SUCCESS',
  'ERROR_RECOVERABLE',
  'ERROR_BLOCKING',
  'OFFLINE',
  'PERMISSION_DENIED',
  'SESSION_EXPIRED',
  'READ_ONLY',
  'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION',
  'REDUCED_MOTION',
  'LARGE_TEXT'
];

const viewports = [
  { width: 360, height: 800 },
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 }
];

const chromeCandidates = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean);

const executablePath = chromeCandidates.find(candidate => fs.existsSync(candidate));
if (!executablePath) throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để render.');

const prototypeFile = path.join(__dirname, 'index.html');
const outputDirectory = path.resolve(__dirname, '../../design/screens/identity-household/F-041');
fs.mkdirSync(outputDirectory, { recursive: true });
const chromeProfileDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'f041-render-'));

const chromeIsolationArguments = [
  `--user-data-dir=${chromeProfileDirectory}`,
  '--disable-background-networking',
  '--disable-background-mode',
  '--disable-component-update',
  '--disable-extensions',
  '--disable-sync',
  '--metrics-recording-only',
  '--no-sandbox'
];

try {
  const results = [];
  for (const state of states) {
    const reviewUrl = new URL(pathToFileURL(prototypeFile));
    reviewUrl.searchParams.set('screen', 'F-041');
    reviewUrl.searchParams.set('state', state);
    reviewUrl.searchParams.set('captureWidth', '390');
    const reviewArguments = [
      '--headless=new',
      ...chromeIsolationArguments,
      '--disable-gpu',
      '--hide-scrollbars',
      '--no-first-run',
      '--no-default-browser-check',
      '--allow-file-access-from-files',
      '--run-all-compositor-stages-before-draw',
      '--virtual-time-budget=500',
      reviewUrl.href
    ];
    const domResult = spawnSync(executablePath, ['--dump-dom', ...reviewArguments], {
      encoding: 'utf8',
      maxBuffer: 8 * 1024 * 1024,
      timeout: 30000
    });
    if (domResult.status !== 0) throw new Error(`${state} không thể mở bằng Chrome Headless: ${domResult.stderr}`);
    if (!domResult.stdout.includes('data-visual-review-ready="true"')) throw new Error(`${state} chưa sẵn sàng để review.`);
    if (!domResult.stdout.includes('data-user-language-gate="passed"')) throw new Error(`${state} không vượt user-facing language gate.`);
    if (domResult.stdout.includes('user-copy-blocked')) throw new Error(`${state} đã bị copy gate thay bằng màn chặn.`);

    for (const viewport of viewports) {
      const url = new URL(pathToFileURL(prototypeFile));
      url.searchParams.set('screen', 'F-041');
      url.searchParams.set('state', state);
      url.searchParams.set('captureWidth', String(viewport.width));

      const commonArguments = [
        '--headless=new',
        ...chromeIsolationArguments,
        '--disable-gpu',
        '--hide-scrollbars',
        '--no-first-run',
        '--no-default-browser-check',
        '--allow-file-access-from-files',
        '--run-all-compositor-stages-before-draw',
        '--virtual-time-budget=500',
        url.href
      ];

      const filename = `F-041__${state}__${viewport.width}x${viewport.height}__v1.png`;
      const outputFile = path.join(outputDirectory, filename);
      const screenshotResult = spawnSync(executablePath, [
        `--screenshot=${outputFile}`,
        `--window-size=${viewport.width},${viewport.height}`,
        '--force-device-scale-factor=1',
        ...commonArguments
      ], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024, timeout: 30000 });
      if (screenshotResult.status !== 0) throw new Error(`${state} không thể render ${viewport.width}x${viewport.height}: ${screenshotResult.stderr}`);
      if (!fs.existsSync(outputFile) || fs.statSync(outputFile).size === 0) throw new Error(`${filename} không được tạo.`);

      results.push({
        state,
        viewport: `${viewport.width}x${viewport.height}`,
        filename,
        languageGate: 'PASSED',
        visualReviewReady: true
      });
    }
  }
  process.stdout.write(`${JSON.stringify(results, null, 2)}\n`);
} catch (error) {
  console.error(error);
  process.exitCode = 1;
} finally {
  fs.rmSync(chromeProfileDirectory, { recursive: true, force: true });
}

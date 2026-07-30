const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { pathToFileURL } = require('node:url');

const allStates = [
  'DEFAULT',
  'LOADING',
  'SUCCESS',
  'ERROR_RECOVERABLE',
  'ERROR_BLOCKING',
  'OFFLINE',
  'REDUCED_MOTION',
  'LARGE_TEXT'
];
const states = process.env.F003_RENDER_STATE
  ? [process.env.F003_RENDER_STATE]
  : allStates;

const allViewports = [
  { width: 360, height: 800 },
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 }
];
const viewports = process.env.F003_RENDER_VIEWPORT
  ? allViewports.filter(
      viewport =>
        `${viewport.width}x${viewport.height}` ===
        process.env.F003_RENDER_VIEWPORT
    )
  : allViewports;

if (!states.length || !viewports.length) {
  throw new Error('State hoặc viewport render không hợp lệ.');
}

const chromeCandidates = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean);

const executablePath = chromeCandidates.find(candidate =>
  fs.existsSync(candidate)
);
if (!executablePath) {
  throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để render.');
}

const prototypeFile = path.join(__dirname, 'index.html');
const outputDirectory = path.resolve(
  __dirname,
  '../../design/screens/identity-household/F-003'
);
fs.mkdirSync(outputDirectory, { recursive: true });

try {
  const results = [];
  for (const state of states) {
    for (const viewport of viewports) {
      const url = new URL(pathToFileURL(prototypeFile));
      url.searchParams.set('screen', 'F-003');
      url.searchParams.set('state', state);
      url.searchParams.set('variant', 'spatial');
      url.searchParams.set('captureWidth', String(viewport.width));

      const commonArguments = [
        '--headless=new',
        '--disable-gpu',
        '--hide-scrollbars',
        '--no-first-run',
        '--no-default-browser-check',
        '--allow-file-access-from-files',
        '--run-all-compositor-stages-before-draw',
        '--virtual-time-budget=1000',
        url.href
      ];

      const domResult = spawnSync(
        executablePath,
        ['--dump-dom', ...commonArguments],
        { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 }
      );
      if (domResult.status !== 0) {
        throw new Error(
          `${state} không thể mở bằng Chrome Headless: ${domResult.stderr}`
        );
      }
      if (!domResult.stdout.includes('data-visual-review-ready="true"')) {
        throw new Error(`${state} chưa sẵn sàng để review.`);
      }
      if (!domResult.stdout.includes('data-user-language-gate="passed"')) {
        throw new Error(`${state} không vượt user-facing language gate.`);
      }
      if (domResult.stdout.includes('user-copy-blocked')) {
        throw new Error(`${state} đã bị copy gate thay bằng màn chặn.`);
      }

      const viewportId = `${viewport.width}x${viewport.height}`;
      const filename = `F-003__${state}__${viewportId}__v5.png`;
      const outputFile = path.join(outputDirectory, filename);
      const screenshotResult = spawnSync(
        executablePath,
        [
          `--screenshot=${outputFile}`,
          `--window-size=${viewport.width},${viewport.height}`,
          '--force-device-scale-factor=1',
          ...commonArguments
        ],
        { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 }
      );
      if (screenshotResult.status !== 0) {
        throw new Error(
          `${state} không thể render ${viewportId}: ${screenshotResult.stderr}`
        );
      }
      if (!fs.existsSync(outputFile) || fs.statSync(outputFile).size === 0) {
        throw new Error(`${filename} không được tạo.`);
      }

      results.push({
        state,
        viewport: viewportId,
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
}

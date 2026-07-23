const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { pathToFileURL } = require('node:url');

const repositoryRoot = path.resolve(__dirname, '../..');
const prototypeFile = path.join(__dirname, 'index.html');
const outputRoot = path.join(repositoryRoot, 'design/screens/catalogue-order-payment');
const chromeCandidates = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean);
const executable = chromeCandidates.find(candidate => fs.existsSync(candidate));

if (!executable) throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để render.');

const allScenarios = {
  'F-012': ['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-013': ['DEFAULT', 'LOADING', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-014': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-015': ['DEFAULT', 'LOADING', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-016': ['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-017': ['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'F-047': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-ORDER-PROBLEM': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-ORDER-PROBLEM-STATUS': ['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-PRODUCT': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-OFFER': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-PRICEBOOK': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-PROMOTION': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-ORDER-SEARCH': ['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-ORDER': ['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-PAYMENT-ATTEMPT': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-WEBHOOK': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'O-031': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-FULFILLMENT': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-REMEDY': ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
  'SCREEN-COP-OP-ADJUSTMENT': ['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT']
};
const screenBatch = {
  'F-012': 'A', 'F-013': 'A', 'F-014': 'B', 'F-015': 'B', 'F-016': 'B',
  'F-017': 'C', 'F-047': 'C', 'SCREEN-COP-ORDER-PROBLEM': 'C', 'SCREEN-COP-ORDER-PROBLEM-STATUS': 'C',
  'SCREEN-COP-OP-PRODUCT': 'D', 'SCREEN-COP-OP-OFFER': 'D', 'SCREEN-COP-OP-PRICEBOOK': 'D',
  'SCREEN-COP-OP-PROMOTION': 'D', 'SCREEN-COP-OP-ORDER-SEARCH': 'D', 'SCREEN-COP-OP-ORDER': 'D',
  'SCREEN-COP-OP-PAYMENT-ATTEMPT': 'D', 'SCREEN-COP-OP-WEBHOOK': 'D', 'O-031': 'D',
  'SCREEN-COP-OP-FULFILLMENT': 'D', 'SCREEN-COP-OP-REMEDY': 'D', 'SCREEN-COP-OP-ADJUSTMENT': 'D'
};
const requestedScreen = process.env.COP_RENDER_SCREEN;
const requestedState = process.env.COP_RENDER_STATE;
const requestedBatch = process.env.COP_RENDER_BATCH;
const scenarios = Object.fromEntries(
  Object.entries(allScenarios)
    .filter(([screen]) => (!requestedScreen || screen === requestedScreen) && (!requestedBatch || screenBatch[screen] === requestedBatch))
    .map(([screen, states]) => [screen, states.filter(state => !requestedState || state === requestedState)])
    .filter(([, states]) => states.length > 0)
);
if (Object.keys(scenarios).length === 0) throw new Error(`Không có kịch bản render cho ${requestedBatch || '*'} / ${requestedScreen || '*'} / ${requestedState || '*'}.`);
const operatorOnly = Object.keys(scenarios).every(screen => screenBatch[screen] === 'D');
const virtualTimeBudget = Number(process.env.COP_RENDER_VIRTUAL_TIME_MS || (operatorOnly ? 5000 : 3000));
const allViewports = operatorOnly
  ? [{ width: 1440, height: 1024 }, { width: 1280, height: 800 }]
  : [{ width: 390, height: 844 }, { width: 1440, height: 1024 }];
const requestedViewport = process.env.COP_RENDER_VIEWPORT;
const viewports = requestedViewport
  ? allViewports.filter(viewport => `${viewport.width}x${viewport.height}` === requestedViewport)
  : allViewports;
if (viewports.length === 0) throw new Error(`Viewport không được hỗ trợ: ${requestedViewport}`);

const forbidden = ['user-copy-blocked', 'data-user-language-gate="failed"'];
const skipExisting = process.env.COP_RENDER_SKIP_EXISTING === '1';
const results = [];

for (const [screen, states] of Object.entries(scenarios)) {
  const directory = path.join(outputRoot, screen);
  fs.mkdirSync(directory, { recursive: true });
  for (const state of states) {
    for (const viewport of viewports) {
      const filename = `${screen}__${state}__${viewport.width}x${viewport.height}__v1.png`;
      const target = path.join(directory, filename);
      if (skipExisting && fs.existsSync(target) && fs.statSync(target).size > 0) {
        results.push({ screen, state, viewport: `${viewport.width}x${viewport.height}`, filename, language_gate: 'PASSED_PREVIOUS_RENDER', skipped: true });
        continue;
      }
      const url = new URL(pathToFileURL(prototypeFile));
      url.searchParams.set('screen', screen);
      url.searchParams.set('state', state);
      url.searchParams.set('captureWidth', String(viewport.width));
      const common = [
        '--headless=new',
        '--disable-gpu',
        '--hide-scrollbars',
        '--no-first-run',
        '--no-default-browser-check',
        '--allow-file-access-from-files',
        '--run-all-compositor-stages-before-draw',
        '--disable-features=PaintHolding',
        // Allow local brand imagery and Vietnamese glyphs to finish decoding and
        // painting before capture. A shorter budget produced intermittent partial
        // text/logo paint in late mobile captures on Windows Chrome headless.
        `--virtual-time-budget=${virtualTimeBudget}`,
        url.href
      ];
      const dom = spawnSync(executable, ['--dump-dom', ...common], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 });
      if (dom.status !== 0) throw new Error(`${screen}/${state} không thể mở: ${dom.stderr}`);
      if (!dom.stdout.includes('data-visual-review-ready="true"') || !dom.stdout.includes('data-user-language-gate="passed"')) throw new Error(`${screen}/${state} chưa vượt copy gate.`);
      if (forbidden.some(value => dom.stdout.includes(value))) throw new Error(`${screen}/${state} có nội dung bị chặn.`);
      const capture = spawnSync(executable, [
        `--screenshot=${target}`,
        `--window-size=${viewport.width},${viewport.height}`,
        '--force-device-scale-factor=1',
        ...common
      ], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 });
      if (capture.status !== 0 || !fs.existsSync(target) || fs.statSync(target).size === 0) throw new Error(`${filename} không được tạo: ${capture.stderr}`);
      results.push({ screen, state, viewport: `${viewport.width}x${viewport.height}`, filename, language_gate: 'PASSED' });
    }
  }
}

process.stdout.write(`${JSON.stringify({ render_method: 'STATIC_HTML_CHROME_HEADLESS', human_visual_approval: 'PENDING', count: results.length, results }, null, 2)}\n`);

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');
const {pathToFileURL} = require('node:url');
const {screens, variantsFor, versionForVariant} = require('./visual-config.cjs');

const root = path.resolve(__dirname, '../..');
const prototypeFile = path.join(__dirname, 'index.html');
const outputRoot = path.join(root, 'design/screens/scan-recognition-linker');
const executable = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean).find(candidate => fs.existsSync(candidate));

if (!executable) throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để render.');

const renderProfile = fs.mkdtempSync(path.join(os.tmpdir(), 'srl-visual-render-'));
process.on('exit', () => {
  try {
    fs.rmSync(renderProfile, {recursive: true, force: true});
  } catch {
    // The operating system may briefly retain a browser cache lock at process exit.
  }
});

const requestedBatch = process.env.SRL_RENDER_BATCH;
const requestedScreen = process.env.SRL_RENDER_SCREEN;
const requestedState = process.env.SRL_RENDER_STATE;
const requestedViewport = process.env.SRL_RENDER_VIEWPORT;
const skipExisting = process.env.SRL_RENDER_SKIP_EXISTING === '1';
const verbose = process.env.SRL_RENDER_VERBOSE === '1';
const results = [];

for (const [screenId, screen] of Object.entries(screens)) {
  if (requestedScreen && requestedScreen !== screenId) continue;
  if (requestedBatch && !screen.batches.includes(requestedBatch)) continue;
  const directory = path.join(outputRoot, screenId);
  fs.mkdirSync(directory, {recursive: true});
  for (const state of screen.applicable) {
    if (screen.blocked.includes(state)) continue;
    if (requestedState && requestedState !== state) continue;
    for (const [variantIndex, variant] of variantsFor(screen, state).entries()) {
      const version = versionForVariant(variant, variantIndex);
      const url = new URL(pathToFileURL(prototypeFile));
      url.searchParams.set('screen', screenId);
      url.searchParams.set('state', state);
      if (variant) url.searchParams.set('variant', variant);
      url.searchParams.set('captureWidth', screen.viewports[0].split('x')[0]);
      const common = [
        '--headless=new',
        '--disable-gpu',
        '--disable-gpu-compositing',
        '--disable-gpu-rasterization',
        '--disable-gpu-sandbox',
        '--disable-gpu-shader-disk-cache',
        '--disable-skia-graphite',
        '--use-gl=angle',
        '--use-angle=swiftshader',
        '--hide-scrollbars',
        '--no-first-run',
        '--no-default-browser-check',
        `--user-data-dir=${renderProfile}`,
        `--disk-cache-dir=${path.join(renderProfile, 'cache')}`,
        '--allow-file-access-from-files',
        '--run-all-compositor-stages-before-draw',
        '--disable-features=PaintHolding,Vulkan,UseDMSAA,SkiaGraphite,SkiaGraphitePrecompilation',
        '--virtual-time-budget=1500',
        url.href
      ];
      const dom = spawnSync(executable, ['--dump-dom', ...common], {encoding: 'utf8', maxBuffer: 8 * 1024 * 1024});
      if (dom.status !== 0) throw new Error(`${screenId}/${state} không thể mở: ${dom.stderr}`);
      if (!dom.stdout.includes('data-visual-review-ready="true"') || !dom.stdout.includes('data-user-language-gate="passed"')) {
        throw new Error(`${screenId}/${state}/${variant || 'DEFAULT'} chưa vượt user-facing language gate.`);
      }
      if (dom.stdout.includes('user-copy-blocked')) throw new Error(`${screenId}/${state} đang fail closed.`);
      for (const viewport of screen.viewports) {
        if (requestedViewport && requestedViewport !== viewport) continue;
        const [width, height] = viewport.split('x').map(Number);
        const filename = `${screenId}__${state}__${viewport}__v${version}.png`;
        const target = path.join(directory, filename);
        if (skipExisting && fs.existsSync(target) && fs.statSync(target).size > 0) {
          results.push({screen: screenId, state, variant, viewport, filename, skipped: true});
          continue;
        }
        const captureUrl = new URL(url);
        captureUrl.searchParams.set('captureWidth', String(width));
        const captureCommon = [...common.slice(0, -1), captureUrl.href];
        const capture = spawnSync(executable, [
          `--screenshot=${target}`,
          `--window-size=${width},${height}`,
          '--force-device-scale-factor=1',
          ...captureCommon
        ], {encoding: 'utf8', maxBuffer: 8 * 1024 * 1024});
        if (capture.status !== 0 || !fs.existsSync(target) || fs.statSync(target).size === 0) {
          throw new Error(`${filename} không được tạo: ${capture.stderr}`);
        }
        results.push({screen: screenId, state, variant, viewport, filename});
      }
    }
  }
}

if (!results.length) throw new Error('Không có visual scenario phù hợp bộ lọc.');
const summary = {
  render_method: 'STATIC_HTML_CHROME_HEADLESS',
  human_visual_approval: 'PENDING',
  count: results.length,
  rendered: results.filter(result => !result.skipped).length,
  skipped: results.filter(result => result.skipped).length
};
if (verbose) summary.results = results;
process.stdout.write(`${JSON.stringify(summary, null, 2)}\n`);

const fs = require('node:fs');
const path = require('node:path');
const { spawn, spawnSync } = require('node:child_process');
const sharp = require('sharp');

const repositoryRoot = path.resolve(__dirname, '../..');
const projectRoot = __dirname;
const flutterPath = process.env.FLUTTER_BIN || 'D:/DevTools/ActivePlaybook/flutter/bin/flutter.bat';
const systemFont = 'C:/Windows/Fonts/segoeui.ttf';
const renderFont = path.join(projectRoot, '.render-assets/segoeui.ttf');
const logoFile = path.join(repositoryRoot, 'design/brand/active-playbook-mark.png');
const sheetRoot = path.join(projectRoot, 'build/render-sheets');
const flutterTempRoot = path.join(projectRoot, 'build/flutter-temp');
const outputRoot = path.join(repositoryRoot, 'design/screens/ownership-entitlement');
const viewports = ['390x844', '360x800', '430x932', '1024x1366'];
// Flutter's shared test_cache is not concurrency-safe on Windows. Keep render
// jobs serialized so deterministic artboards cannot collide on cache writes.
const parallelism = 1;
const allScenarios = [
  ['F-018', 'DEFAULT'], ['F-018', 'OFFLINE'], ['F-018', 'SESSION_EXPIRED'], ['F-018', 'REDUCED_MOTION'], ['F-018', 'LARGE_TEXT'],
  ['F-019', 'DEFAULT'], ['F-019', 'ERROR_RECOVERABLE'], ['F-019', 'OFFLINE'], ['F-019', 'PERMISSION_REQUIRED'], ['F-019', 'PERMISSION_DENIED'], ['F-019', 'SESSION_EXPIRED'], ['F-019', 'REDUCED_MOTION'], ['F-019', 'LARGE_TEXT'],
  ['F-020', 'DEFAULT'], ['F-020', 'LOADING'], ['F-020', 'ERROR_RECOVERABLE'], ['F-020', 'ERROR_BLOCKING'], ['F-020', 'OFFLINE'], ['F-020', 'SESSION_EXPIRED'], ['F-020', 'REDUCED_MOTION'], ['F-020', 'LARGE_TEXT'],
  ['F-021', 'DEFAULT'], ['F-021', 'LOADING'], ['F-021', 'ERROR_BLOCKING'], ['F-021', 'SESSION_EXPIRED'], ['F-021', 'CONFIRMATION'], ['F-021', 'REDUCED_MOTION'], ['F-021', 'LARGE_TEXT'],
  ['F-022', 'SUCCESS'], ['F-022', 'READ_ONLY'], ['F-022', 'REDUCED_MOTION'], ['F-022', 'LARGE_TEXT'],
  ['F-023', 'DEFAULT'], ['F-023', 'LOADING'], ['F-023', 'SUCCESS'], ['F-023', 'ERROR_BLOCKING'], ['F-023', 'SESSION_EXPIRED'], ['F-023', 'REDUCED_MOTION'], ['F-023', 'LARGE_TEXT'],
  ['F-025', 'DEFAULT'], ['F-025', 'LOADING'], ['F-025', 'ERROR_RECOVERABLE'], ['F-025', 'ERROR_BLOCKING'], ['F-025', 'OFFLINE'], ['F-025', 'SESSION_EXPIRED'], ['F-025', 'READ_ONLY'], ['F-025', 'REDUCED_MOTION'], ['F-025', 'LARGE_TEXT'],
  ['F-045', 'DEFAULT'], ['F-045', 'LOADING'], ['F-045', 'EMPTY'], ['F-045', 'ERROR_RECOVERABLE'], ['F-045', 'ERROR_BLOCKING'], ['F-045', 'OFFLINE'], ['F-045', 'PERMISSION_DENIED'], ['F-045', 'SESSION_EXPIRED'], ['F-045', 'READ_ONLY'], ['F-045', 'REDUCED_MOTION'], ['F-045', 'LARGE_TEXT'],
];
const requestedScreen = process.env.OE_RENDER_SCREEN;
const requestedState = process.env.OE_RENDER_STATE;
const scenarios = allScenarios.filter(
  ([screenId, stateId]) =>
    (!requestedScreen || screenId === requestedScreen) &&
    (!requestedState || stateId === requestedState),
);

if ((requestedScreen || requestedState) && scenarios.length === 0) {
  throw new Error(`No render scenarios found for ${requestedScreen || '*'} / ${requestedState || '*'}.`);
}

function ensureLocalAssets() {
  if (!fs.existsSync(flutterPath)) throw new Error(`Flutter executable not found: ${flutterPath}`);
  if (!fs.existsSync(systemFont)) throw new Error(`System font not found: ${systemFont}`);
  if (!fs.existsSync(logoFile)) throw new Error(`Canonical brand mark not found: ${logoFile}`);
  fs.mkdirSync(path.dirname(renderFont), { recursive: true });
  fs.copyFileSync(systemFont, renderFont);
  const result = spawnSync(flutterPath, ['pub', 'get', '--offline'], { cwd: projectRoot, encoding: 'utf8', shell: true, windowsHide: true });
  if (result.status !== 0) throw new Error(`flutter pub get failed:\n${result.stdout}\n${result.stderr}`);
}

function terminateProcessTree(pid) {
  spawnSync('taskkill.exe', ['/PID', String(pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });
}

function renderArtboard(viewport, screenId, stateId) {
  return new Promise((resolve, reject) => {
    const sourceFile = path.join(sheetRoot, `${viewport}-${screenId}-${stateId}.png`);
    const jobTemp = path.join(flutterTempRoot, `${viewport}-${screenId}-${stateId}`);
    if (!jobTemp.startsWith(`${flutterTempRoot}${path.sep}`)) throw new Error(`Unsafe Flutter temp path: ${jobTemp}`);
    fs.rmSync(sourceFile, { force: true });
    fs.rmSync(jobTemp, { recursive: true, force: true });
    fs.mkdirSync(jobTemp, { recursive: true });
    const child = spawn(flutterPath, ['test', 'test/render_batch_a_test.dart', '--no-pub'], {
      cwd: projectRoot,
      env: {
        ...process.env,
        TEMP: jobTemp,
        TMP: jobTemp,
        OE_REPO_ROOT: repositoryRoot,
        OE_VIEWPORT: viewport,
        OE_SCREEN: screenId,
        OE_STATE: stateId,
        OE_SINGLE: '1',
      },
      shell: true,
      windowsHide: true,
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    let output = '';
    let completed = false;
    let settled = false;
    const cleanup = () => fs.rmSync(jobTemp, { recursive: true, force: true });
    const timeout = setTimeout(() => {
      if (settled) return;
      settled = true;
      terminateProcessTree(child.pid);
      cleanup();
      reject(new Error(`Render timed out for ${screenId}/${stateId}/${viewport}.\n${output}`));
    }, 90000);
    const finish = () => {
      if (settled || !completed || !fs.existsSync(sourceFile)) return;
      settled = true;
      clearTimeout(timeout);
      terminateProcessTree(child.pid);
      cleanup();
      if (/EXCEPTION CAUGHT|A RenderFlex overflowed|Some tests failed|\[E\]/.test(output)) reject(new Error(`Flutter render error for ${screenId}/${stateId}/${viewport}.\n${output}`));
      else resolve(sourceFile);
    };
    const consume = chunk => {
      output += chunk.toString('utf8');
      if (output.includes('Renderer complete')) {
        completed = true;
        setTimeout(finish, 250);
      }
    };
    child.stdout.on('data', consume);
    child.stderr.on('data', consume);
    child.on('error', error => { if (!settled) { settled = true; clearTimeout(timeout); cleanup(); reject(error); } });
    child.on('exit', code => {
      if (settled) return;
      if (completed && fs.existsSync(sourceFile)) return finish();
      settled = true;
      clearTimeout(timeout);
      cleanup();
      reject(new Error(`Flutter exited early for ${screenId}/${stateId}/${viewport} (${code}).\n${output}`));
    });
  });
}

async function writeArtboard(viewport, screenId, stateId, sourceFile, logo) {
  const [width, height] = viewport.split('x').map(Number);
  const metadata = await sharp(sourceFile).metadata();
  if (metadata.width !== width || metadata.height !== height) throw new Error(`${screenId}/${stateId}/${viewport} rendered ${metadata.width}x${metadata.height}.`);
  const directory = path.join(outputRoot, screenId);
  const target = path.join(directory, `${screenId}__${stateId}__${viewport}__v1.png`);
  const temporary = `${target}.tmp.png`;
  fs.mkdirSync(directory, { recursive: true });
  await sharp(sourceFile).composite([{ input: logo, left: Math.round((width - 38) / 2), top: 16 }]).png({ compressionLevel: 9, adaptiveFiltering: false }).toFile(temporary);
  fs.copyFileSync(temporary, target);
  fs.rmSync(temporary, { force: true });
}

async function renderViewport(viewport, logo) {
  let cursor = 0;
  let completed = 0;
  async function worker() {
    while (true) {
      const index = cursor;
      cursor += 1;
      if (index >= scenarios.length) return;
      const [screenId, stateId] = scenarios[index];
      const source = await renderArtboard(viewport, screenId, stateId);
      await writeArtboard(viewport, screenId, stateId, source, logo);
      completed += 1;
      if (completed % 8 === 0 || completed === scenarios.length) process.stdout.write(`Rendered ${viewport}: ${completed}/${scenarios.length}\n`);
    }
  }
  await Promise.all(Array.from({ length: parallelism }, worker));
}

async function main() {
  ensureLocalAssets();
  const logo = await sharp(logoFile).resize({ width: 38, height: 38, fit: 'contain' }).png().toBuffer();
  for (const viewport of viewports) await renderViewport(viewport, logo);
  process.stdout.write(`${JSON.stringify({ renderMethod: 'FLUTTER_GOLDEN_SINGLE_ARTBOARD', scenarios: scenarios.length, viewports: viewports.length, pngFiles: scenarios.length * viewports.length, brandAsset: 'design/brand/active-playbook-mark.png', humanVisualApproval: 'PENDING' }, null, 2)}\n`);
}

main().catch(error => { process.stderr.write(`${error.stack || error.message}\n`); process.exitCode = 1; });

const fs = require('fs');
const os = require('os');
const path = require('path');
const { pathToFileURL } = require('url');
const { spawn } = require('child_process');

const root = path.resolve(__dirname, '..', '..');
const prototypeFile = path.join(__dirname, 'index.html');
const outputDir = path.join(root, 'design', 'screens', 'identity-household', 'F-038');
const chromePath = process.env.CHROME_PATH || 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const version = 'v1';
const states = [
  'DEFAULT',
  'LOADING',
  'SUCCESS',
  'ERROR_RECOVERABLE',
  'ERROR_BLOCKING',
  'OFFLINE',
  'PERMISSION_DENIED',
  'SESSION_EXPIRED',
  'CONFIRMATION',
  'REDUCED_MOTION',
  'LARGE_TEXT'
];
const viewports = [
  { width: 390, height: 844 },
  { width: 360, height: 800 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 }
];
const selectedStates = process.env.F038_STATES
  ? states.filter(state => process.env.F038_STATES.split(',').includes(state))
  : states;
const selectedViewports = process.env.F038_VIEWPORTS
  ? viewports.filter(viewport => process.env.F038_VIEWPORTS.split(',').includes(`${viewport.width}x${viewport.height}`))
  : viewports;

function runChrome(args, timeout = 45000) {
  return new Promise((resolve, reject) => {
    const child = spawn(chromePath, args, { windowsHide: true });
    const stdout = [];
    const stderr = [];
    const timer = setTimeout(() => child.kill(), timeout);
    child.stdout.on('data', chunk => stdout.push(chunk));
    child.stderr.on('data', chunk => stderr.push(chunk));
    child.on('error', error => {
      clearTimeout(timer);
      reject(error);
    });
    child.on('close', code => {
      clearTimeout(timer);
      const result = { stdout: Buffer.concat(stdout).toString('utf8'), stderr: Buffer.concat(stderr).toString('utf8') };
      if (code !== 0) reject(new Error(result.stderr || `Chrome exited with ${code}`));
      else resolve(result);
    });
  });
}

function pngDimensions(file) {
  const buffer = fs.readFileSync(file);
  if (buffer.length < 24 || buffer.toString('ascii', 1, 4) !== 'PNG') throw new Error(`${file}: invalid PNG`);
  return { width: buffer.readUInt32BE(16), height: buffer.readUInt32BE(20) };
}

async function main() {
  fs.mkdirSync(outputDir, { recursive: true });
  const results = [];

  for (const state of selectedStates) {
    const gateProfile = path.join(os.tmpdir(), `codex-f038-${process.pid}-${state}-gate`);
    const gateUrl = new URL(pathToFileURL(prototypeFile));
    gateUrl.searchParams.set('screen', 'F-038');
    gateUrl.searchParams.set('state', state);
    gateUrl.searchParams.set('captureWidth', '390');
    const commonArgs = profile => [
        '--headless=new',
        '--disable-gpu',
        '--no-first-run',
        '--disable-default-apps',
        '--allow-file-access-from-files',
        '--force-device-scale-factor=1',
        '--hide-scrollbars',
        '--run-all-compositor-stages-before-draw',
        '--virtual-time-budget=1000',
        `--user-data-dir=${profile}`
      ];

    try {
      const domResult = await runChrome([...commonArgs(gateProfile), '--dump-dom', gateUrl.href]);
        const dom = domResult.stdout;
      if (!dom.includes('data-visual-review-ready="true"')) throw new Error(`${state}: visual review gate failed`);
      if (!dom.includes('data-user-language-gate="passed"')) throw new Error(`${state}: user-facing language gate failed`);
      if (!dom.includes('class="invite-screen')) throw new Error(`${state}: dedicated renderer missing`);
      if (dom.includes('user-copy-blocked')) throw new Error(`${state}: fail-closed copy surface rendered`);
    } finally {
      fs.rmSync(gateProfile, { recursive: true, force: true });
    }

    const stateResults = await Promise.all(selectedViewports.map(async viewport => {
      const profile = path.join(os.tmpdir(), `codex-f038-${process.pid}-${state}-${viewport.width}`);
      const url = new URL(pathToFileURL(prototypeFile));
      url.searchParams.set('screen', 'F-038');
      url.searchParams.set('state', state);
      url.searchParams.set('captureWidth', String(viewport.width));
      try {
        const fileName = `F-038__${state}__${viewport.width}x${viewport.height}__${version}.png`;
        const outputFile = path.join(outputDir, fileName);
        await runChrome([
          ...commonArgs(profile),
          `--window-size=${viewport.width},${viewport.height}`,
          `--screenshot=${outputFile}`,
          url.href
        ]);
        if (!fs.existsSync(outputFile)) throw new Error(`${state} ${viewport.width}x${viewport.height}: screenshot missing`);
        const metadata = pngDimensions(outputFile);
        if (metadata.width !== viewport.width || metadata.height !== viewport.height) {
          throw new Error(`${state} ${viewport.width}x${viewport.height}: expected ${viewport.width}x${viewport.height}, got ${metadata.width}x${metadata.height}`);
        }
        return { state, viewport: `${viewport.width}x${viewport.height}`, fileName, languageGate: 'PASSED', visualReady: true };
      } finally {
        fs.rmSync(profile, { recursive: true, force: true });
      }
    }));
    results.push(...stateResults);
  }

  process.stdout.write(`${JSON.stringify({ rendered: results.length, results }, null, 2)}\n`);
}

main().catch(error => {
  process.stderr.write(`${error.stack || error.message}\n`);
  process.exitCode = 1;
});

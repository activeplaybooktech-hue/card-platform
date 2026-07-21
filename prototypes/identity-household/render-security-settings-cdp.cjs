const fs = require('node:fs');
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');
const {spawn} = require('node:child_process');
const {pathToFileURL} = require('node:url');

const allStates = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION',
  'REDUCED_MOTION', 'LARGE_TEXT'
];
const screenStates = {
  'F-042': allStates.filter(value => !['EMPTY', 'PERMISSION_REQUIRED'].includes(value)),
  'F-043': allStates,
  'F-044': allStates.filter(value => !['PERMISSION_REQUIRED', 'DESTRUCTIVE_CONFIRMATION'].includes(value)),
  'F-051': allStates.filter(value => !['EMPTY', 'DESTRUCTIVE_CONFIRMATION'].includes(value))
};
const viewports = [
  {width: 360, height: 800},
  {width: 390, height: 844},
  {width: 430, height: 932},
  {width: 1024, height: 1366}
];
const options = new Map(process.argv.slice(2).map(argument => {
  const [key, ...value] = argument.replace(/^--/, '').split('=');
  return [key, value.length ? value.join('=') : true];
}));
const verifyOnly = options.has('verify-only');
const requestedScreen = options.get('screen');
const requestedState = options.get('state');
const requestedStates = options.get('states') ? String(options.get('states')).split(',').filter(Boolean) : null;
const requestedViewport = options.get('viewport');

const chromeCandidates = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean);
const executablePath = chromeCandidates.find(candidate => fs.existsSync(candidate));
if (!executablePath) throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để render.');

const prototypeFile = path.join(__dirname, 'index.html');
const repositoryRoot = path.resolve(__dirname, '../..');
const temporaryRoot = path.resolve(os.tmpdir());
const profileDirectory = fs.mkdtempSync(path.join(temporaryRoot, 'active-playbook-cdp-'));
const portFile = path.join(profileDirectory, 'DevToolsActivePort');
let browser;
let protocol;

function delay(milliseconds) {
  return new Promise(resolve => setTimeout(resolve, milliseconds));
}

async function waitForPortFile() {
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    if (fs.existsSync(portFile)) {
      const [port] = fs.readFileSync(portFile, 'utf8').trim().split(/\r?\n/u);
      if (port) return Number(port);
    }
    await delay(100);
  }
  throw new Error('Chrome không mở cổng kiểm tra trong thời gian cho phép.');
}

function openTarget(port) {
  return new Promise((resolve, reject) => {
    const request = http.request({
      hostname: '127.0.0.1',
      port,
      path: '/json/new?about%3Ablank',
      method: 'PUT'
    }, response => {
      let body = '';
      response.setEncoding('utf8');
      response.on('data', chunk => { body += chunk; });
      response.on('end', () => {
        try {
          const target = JSON.parse(body);
          if (!target.webSocketDebuggerUrl) throw new Error('Chrome không trả về địa chỉ kiểm tra trang.');
          resolve(target.webSocketDebuggerUrl);
        } catch (error) {
          reject(error);
        }
      });
    });
    request.on('error', reject);
    request.end();
  });
}

class DevToolsProtocol {
  constructor(webSocketUrl) {
    this.webSocket = new WebSocket(webSocketUrl);
    this.sequence = 0;
    this.pending = new Map();
    this.waiters = new Map();
  }

  async open() {
    if (this.webSocket.readyState === WebSocket.OPEN) return;
    await new Promise((resolve, reject) => {
      const timeout = setTimeout(() => reject(new Error('Không thể kết nối trang render.')), 10_000);
      this.webSocket.addEventListener('open', () => {
        clearTimeout(timeout);
        resolve();
      }, {once: true});
      this.webSocket.addEventListener('error', event => {
        clearTimeout(timeout);
        reject(event.error || new Error('Kết nối trang render gặp lỗi.'));
      }, {once: true});
    });
    this.webSocket.addEventListener('message', event => {
      const message = JSON.parse(String(event.data));
      if (message.id) {
        const pending = this.pending.get(message.id);
        if (!pending) return;
        this.pending.delete(message.id);
        if (message.error) pending.reject(new Error(message.error.message));
        else pending.resolve(message.result);
        return;
      }
      const waiters = this.waiters.get(message.method);
      if (!waiters?.length) return;
      const waiter = waiters.shift();
      waiter(message.params);
    });
  }

  send(method, params = {}) {
    const id = ++this.sequence;
    return new Promise((resolve, reject) => {
      this.pending.set(id, {resolve, reject});
      this.webSocket.send(JSON.stringify({id, method, params}));
    });
  }

  waitFor(method, timeoutMilliseconds = 10_000) {
    return new Promise((resolve, reject) => {
      const waiters = this.waiters.get(method) || [];
      const timeout = setTimeout(() => {
        const current = this.waiters.get(method) || [];
        this.waiters.set(method, current.filter(item => item !== finish));
        reject(new Error(`Không nhận được ${method} trong thời gian cho phép.`));
      }, timeoutMilliseconds);
      const finish = value => {
        clearTimeout(timeout);
        resolve(value);
      };
      waiters.push(finish);
      this.waiters.set(method, waiters);
    });
  }

  close() {
    this.webSocket.close();
  }
}

function buildUrl(screenId, stateId, width) {
  const url = new URL(pathToFileURL(prototypeFile));
  url.searchParams.set('screen', screenId);
  url.searchParams.set('state', stateId);
  url.searchParams.set('captureWidth', String(width));
  return url.href;
}

async function openPage(url, viewport) {
  await protocol.send('Emulation.setDeviceMetricsOverride', {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: 1,
    mobile: false,
    screenWidth: viewport.width,
    screenHeight: viewport.height
  });
  const loaded = protocol.waitFor('Page.loadEventFired', 15_000);
  await protocol.send('Page.navigate', {url});
  await loaded;
  await protocol.send('Runtime.evaluate', {
    expression: `new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => { scrollTo(0, 0); resolve(true); })))`,
    awaitPromise: true,
    returnByValue: true
  });
  const evaluation = await protocol.send('Runtime.evaluate', {
    expression: `({ready: document.documentElement.dataset.visualReviewReady, gate: document.documentElement.dataset.userLanguageGate, blocked: Boolean(document.querySelector('#app > .user-copy-blocked')), scrollX, scrollY, rootTop: document.querySelector('.trust-screen')?.getBoundingClientRect().top, headerTop: document.querySelector('.trust-header')?.getBoundingClientRect().top, pageTop: visualViewport.pageTop, pageLeft: visualViewport.pageLeft})`,
    returnByValue: true
  });
  return evaluation.result.value;
}

async function prepareViewport(viewport) {
  await protocol.send('Emulation.setDeviceMetricsOverride', {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: 1,
    mobile: false,
    screenWidth: viewport.width,
    screenHeight: viewport.height
  });
  await protocol.send('Runtime.evaluate', {
    expression: `new Promise(resolve => { document.documentElement.style.setProperty('--capture-width', '${viewport.width}px'); requestAnimationFrame(() => requestAnimationFrame(() => { scrollTo(0, 0); resolve(true); })); })`,
    awaitPromise: true,
    returnByValue: true
  });
  const evaluation = await protocol.send('Runtime.evaluate', {
    expression: `({ready: document.documentElement.dataset.visualReviewReady, gate: document.documentElement.dataset.userLanguageGate, blocked: Boolean(document.querySelector('#app > .user-copy-blocked')), scrollX, scrollY, rootTop: document.querySelector('.trust-screen')?.getBoundingClientRect().top, headerTop: document.querySelector('.trust-header')?.getBoundingClientRect().top, pageTop: visualViewport.pageTop, pageLeft: visualViewport.pageLeft})`,
    returnByValue: true
  });
  return evaluation.result.value;
}

function assertPngDimensions(buffer, viewport, filename) {
  const signature = buffer.subarray(1, 4).toString('ascii');
  const width = buffer.readUInt32BE(16);
  const height = buffer.readUInt32BE(20);
  if (signature !== 'PNG' || width !== viewport.width || height !== viewport.height) {
    throw new Error(`${filename} có kích thước ${width}x${height}, không khớp ${viewport.width}x${viewport.height}.`);
  }
}

async function render() {
  browser = spawn(executablePath, [
    '--headless=new',
    '--remote-debugging-port=0',
    '--remote-allow-origins=*',
    `--user-data-dir=${profileDirectory}`,
    '--disable-gpu',
    '--disable-extensions',
    '--disable-background-networking',
    '--disable-component-update',
    '--disable-sync',
    '--hide-scrollbars',
    '--no-first-run',
    '--no-default-browser-check',
    '--no-sandbox',
    '--allow-file-access-from-files',
    '--force-device-scale-factor=1',
    'about:blank'
  ], {windowsHide: true, stdio: 'ignore'});
  const port = await waitForPortFile();
  const webSocketUrl = await openTarget(port);
  protocol = new DevToolsProtocol(webSocketUrl);
  await protocol.open();
  await protocol.send('Page.enable');
  await protocol.send('Runtime.enable');

  const screens = requestedScreen ? [requestedScreen] : Object.keys(screenStates);
  const selectedViewports = requestedViewport
    ? viewports.filter(viewport => `${viewport.width}x${viewport.height}` === requestedViewport)
    : viewports;
  if (!selectedViewports.length) throw new Error(`Viewport ${requestedViewport} không thuộc batch này.`);
  const results = [];

  for (const screenId of screens) {
    if (!screenStates[screenId]) throw new Error(`Màn hình ${screenId} không thuộc batch này.`);
    const states = requestedState ? [requestedState] : requestedStates || screenStates[screenId];
    for (const stateId of states) {
      if (!screenStates[screenId].includes(stateId)) throw new Error(`${screenId}/${stateId} không phải trạng thái áp dụng.`);
      const verification = await openPage(buildUrl(screenId, stateId, 390), {width: 390, height: 844});
      if (options.has('debug')) process.stdout.write(`DEBUG verify ${JSON.stringify(verification)}\n`);
      if (verification.ready !== 'true' || verification.gate !== 'passed' || verification.blocked) {
        throw new Error(`${screenId}/${stateId} chưa vượt renderer hoặc user-facing language gate.`);
      }
      process.stdout.write(`VERIFIED ${screenId}/${stateId}\n`);
      if (verifyOnly) {
        results.push({screenId, stateId, languageGate: 'PASSED', visualReviewReady: true});
        continue;
      }

      const outputDirectory = path.join(repositoryRoot, 'design/screens/identity-household', screenId);
      fs.mkdirSync(outputDirectory, {recursive: true});
      for (const viewport of selectedViewports) {
        const page = await prepareViewport(viewport);
        if (options.has('debug')) process.stdout.write(`DEBUG capture ${JSON.stringify(page)}\n`);
        if (page.ready !== 'true' || page.gate !== 'passed' || page.blocked || page.scrollX !== 0 || page.scrollY !== 0) {
          throw new Error(`${screenId}/${stateId}/${viewport.width}x${viewport.height} chưa sẵn sàng để chụp.`);
        }
        const screenshot = await protocol.send('Page.captureScreenshot', {
          format: 'png',
          fromSurface: true,
          captureBeyondViewport: false,
          clip: {
            x: 0,
            y: 0,
            width: viewport.width,
            height: viewport.height,
            scale: 1
          }
        });
        const buffer = Buffer.from(screenshot.data, 'base64');
        const filename = `${screenId}__${stateId}__${viewport.width}x${viewport.height}__v1.png`;
        assertPngDimensions(buffer, viewport, filename);
        fs.writeFileSync(path.join(outputDirectory, filename), buffer);
        results.push({screenId, stateId, viewport: `${viewport.width}x${viewport.height}`, filename});
        process.stdout.write(`RENDERED ${screenId}/${stateId}/${viewport.width}x${viewport.height}\n`);
      }
    }
  }
  process.stdout.write(`${JSON.stringify({verifyOnly, count: results.length}, null, 2)}\n`);
}

async function cleanup() {
  try {
    if (protocol) {
      await protocol.send('Browser.close').catch(() => {});
      protocol.close();
    }
  } finally {
    if (browser && browser.exitCode === null) {
      const exited = await new Promise(resolve => {
        const timeout = setTimeout(() => resolve(false), 5_000);
        browser.once('exit', () => {
          clearTimeout(timeout);
          resolve(true);
        });
      });
      if (!exited && browser.exitCode === null) {
        browser.kill();
        await new Promise(resolve => {
          const timeout = setTimeout(resolve, 3_000);
          browser.once('exit', () => {
            clearTimeout(timeout);
            resolve();
          });
        });
      }
    }
    const resolvedProfile = path.resolve(profileDirectory);
    if (path.dirname(resolvedProfile) !== temporaryRoot || !path.basename(resolvedProfile).startsWith('active-playbook-cdp-')) {
      throw new Error('Từ chối dọn thư mục tạm ngoài vị trí render đã xác minh.');
    }
    for (let attempt = 0; attempt < 50; attempt += 1) {
      try {
        fs.rmSync(resolvedProfile, {recursive: true, force: true});
        break;
      } catch (error) {
        if (attempt === 49) throw error;
        await delay(200);
      }
    }
  }
}

(async () => {
  try {
    await render();
  } catch (error) {
    console.error(error);
    process.exitCode = 1;
  } finally {
    await cleanup();
  }
})();

const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { spawn } = require("node:child_process");
const { pathToFileURL } = require("node:url");

const repositoryRoot = path.resolve(__dirname, "..", "..");
const prototypeFile = path.resolve(__dirname, "F-026", "index.html");
const outputDirectory = path.resolve(repositoryRoot, "design", "screens", "offline-content-licensing", "F-026");
const profileDirectory = fs.mkdtempSync(path.join(os.tmpdir(), "active-playbook-f026-cdp-"));
const portFile = path.join(profileDirectory, "DevToolsActivePort");
const chromeCandidates = [
  process.env.CHROME_BIN,
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
].filter(Boolean);
const executable = chromeCandidates.find(fs.existsSync);
if (!executable) throw new Error("Chrome or Edge is required for deterministic F-026 rendering.");

const states = [
  "DEFAULT", "LOADING", "EMPTY", "SUCCESS", "ERROR_RECOVERABLE",
  "ERROR_BLOCKING", "OFFLINE", "PERMISSION_REQUIRED", "PERMISSION_DENIED",
  "SESSION_EXPIRED", "READ_ONLY", "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION",
  "REDUCED_MOTION", "LARGE_TEXT"
];
const viewports = [
  { width: 390, height: 844 },
  { width: 360, height: 800 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 }
];
const selectedStates = process.env.F026_STATES
  ? states.filter(state => process.env.F026_STATES.split(",").includes(state))
  : states;
const selectedViewports = process.env.F026_VIEWPORTS
  ? viewports.filter(viewport => process.env.F026_VIEWPORTS.split(",").includes(`${viewport.width}x${viewport.height}`))
  : viewports;
let browser;
let protocol;

const delay = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds));

async function waitForPort() {
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    if (fs.existsSync(portFile)) {
      const [port] = fs.readFileSync(portFile, "utf8").trim().split(/\r?\n/u);
      if (port) return Number(port);
    }
    await delay(100);
  }
  throw new Error("Chrome did not expose a DevTools port.");
}

function openTarget(port) {
  return new Promise((resolve, reject) => {
    const request = http.request({
      hostname: "127.0.0.1",
      port,
      path: "/json/new?about%3Ablank",
      method: "PUT"
    }, response => {
      let body = "";
      response.setEncoding("utf8");
      response.on("data", chunk => { body += chunk; });
      response.on("end", () => {
        try {
          const target = JSON.parse(body);
          if (!target.webSocketDebuggerUrl) throw new Error("Chrome target has no debugger URL.");
          resolve(target.webSocketDebuggerUrl);
        } catch (error) {
          reject(error);
        }
      });
    });
    request.on("error", reject);
    request.end();
  });
}

class DevToolsProtocol {
  constructor(webSocketUrl) {
    this.socket = new WebSocket(webSocketUrl);
    this.sequence = 0;
    this.pending = new Map();
    this.waiters = new Map();
  }
  async open() {
    await new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error("DevTools connection timed out.")), 10_000);
      this.socket.addEventListener("open", () => {
        clearTimeout(timer);
        resolve();
      }, { once: true });
      this.socket.addEventListener("error", event => {
        clearTimeout(timer);
        reject(event.error || new Error("DevTools connection failed."));
      }, { once: true });
    });
    this.socket.addEventListener("message", event => {
      const message = JSON.parse(String(event.data));
      if (message.id) {
        const pending = this.pending.get(message.id);
        if (!pending) return;
        this.pending.delete(message.id);
        if (message.error) pending.reject(new Error(message.error.message));
        else pending.resolve(message.result);
        return;
      }
      const queue = this.waiters.get(message.method);
      if (queue?.length) queue.shift()(message.params);
    });
  }
  send(method, params = {}) {
    const id = ++this.sequence;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.socket.send(JSON.stringify({ id, method, params }));
    });
  }
  waitFor(method, timeout = 15_000) {
    return new Promise((resolve, reject) => {
      const queue = this.waiters.get(method) || [];
      const timer = setTimeout(() => reject(new Error(`${method} timed out.`)), timeout);
      queue.push(value => {
        clearTimeout(timer);
        resolve(value);
      });
      this.waiters.set(method, queue);
    });
  }
  close() { this.socket.close(); }
}

function assertPng(buffer, viewport, filename) {
  const signature = buffer.subarray(1, 4).toString("ascii");
  const width = buffer.readUInt32BE(16);
  const height = buffer.readUInt32BE(20);
  if (signature !== "PNG" || width !== viewport.width || height !== viewport.height) {
    throw new Error(`${filename}: expected ${viewport.width}x${viewport.height}, got ${width}x${height}.`);
  }
}

async function renderState(state, viewport) {
  await protocol.send("Emulation.setDeviceMetricsOverride", {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: 1,
    mobile: false,
    screenWidth: viewport.width,
    screenHeight: viewport.height
  });
  const url = new URL(pathToFileURL(prototypeFile));
  url.searchParams.set("state", state);
  url.searchParams.set("captureWidth", String(viewport.width));
  const loaded = protocol.waitFor("Page.loadEventFired");
  await protocol.send("Page.navigate", { url: url.href });
  await loaded;
  await protocol.send("Runtime.evaluate", {
    expression: "new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => { scrollTo(0, 0); resolve(true); })))",
    awaitPromise: true,
    returnByValue: true
  });
  const gate = await protocol.send("Runtime.evaluate", {
    expression: `({
      state: document.body.dataset.state,
      fixture: document.querySelector("#app")?.dataset.fixture,
      languageGate: document.querySelector("#app")?.dataset.userLanguageGate,
      viewportWidth: innerWidth,
      scrollWidth: document.documentElement.scrollWidth,
      scrollX,
      scrollY
    })`,
    returnByValue: true
  });
  const facts = gate.result.value;
  if (facts.state !== state || facts.fixture !== "synthetic-deterministic" || facts.languageGate !== "passed") {
    throw new Error(`${state}: deterministic fixture or language gate failed.`);
  }
  if (facts.viewportWidth !== viewport.width || facts.scrollWidth > viewport.width || facts.scrollX !== 0 || facts.scrollY !== 0) {
    throw new Error(`${state}/${viewport.width}x${viewport.height}: horizontal overflow or viewport mismatch ${JSON.stringify(facts)}.`);
  }
  const capture = await protocol.send("Page.captureScreenshot", {
    format: "png",
    fromSurface: true,
    captureBeyondViewport: false,
    clip: { x: 0, y: 0, width: viewport.width, height: viewport.height, scale: 1 }
  });
  const buffer = Buffer.from(capture.data, "base64");
  const filename = `F-026__${state}__${viewport.width}x${viewport.height}__v1.png`;
  assertPng(buffer, viewport, filename);
  fs.writeFileSync(path.join(outputDirectory, filename), buffer);
  process.stdout.write(`RENDERED F-026/${state}/${viewport.width}x${viewport.height}\n`);
}

async function cleanup() {
  try {
    if (protocol) {
      await protocol.send("Browser.close").catch(() => {});
      protocol.close();
    }
  } finally {
    if (browser && browser.exitCode === null) {
      await Promise.race([
        new Promise(resolve => browser.once("exit", resolve)),
        delay(5_000)
      ]);
      if (browser.exitCode === null) browser.kill();
    }
    for (let attempt = 0; attempt < 40; attempt += 1) {
      try {
        fs.rmSync(profileDirectory, { recursive: true, force: true });
        break;
      } catch (error) {
        if (attempt === 39) throw error;
        await delay(200);
      }
    }
  }
}

async function main() {
  fs.mkdirSync(outputDirectory, { recursive: true });
  browser = spawn(executable, [
    "--headless=new",
    "--remote-debugging-port=0",
    "--remote-allow-origins=*",
    `--user-data-dir=${profileDirectory}`,
    "--no-sandbox",
    "--disable-gpu",
    "--disable-software-rasterizer",
    "--disable-features=Vulkan,UseSkiaRenderer,Dawn",
    "--disable-extensions",
    "--disable-background-networking",
    "--disable-component-update",
    "--disable-sync",
    "--hide-scrollbars",
    "--no-first-run",
    "--no-default-browser-check",
    "--allow-file-access-from-files",
    "--force-device-scale-factor=1",
    "about:blank"
  ], { windowsHide: true, stdio: "ignore" });
  const port = await waitForPort();
  // A fresh target per viewport prevents Chromium from retaining a stale surface
  // origin when device metrics change between mobile and tablet dimensions.
  for (const viewport of selectedViewports) {
    if (protocol) protocol.close();
    const debuggerUrl = await openTarget(port);
    protocol = new DevToolsProtocol(debuggerUrl);
    await protocol.open();
    await protocol.send("Page.enable");
    await protocol.send("Runtime.enable");
    for (const state of selectedStates) await renderState(state, viewport);
  }
  process.stdout.write(`Rendered ${selectedStates.length * selectedViewports.length} deterministic F-026 PNG files.\n`);
}

(async () => {
  try {
    await main();
  } catch (error) {
    process.stderr.write(`${error.stack || error.message}\n`);
    process.exitCode = 1;
  } finally {
    await cleanup();
  }
})();

const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { spawn } = require("node:child_process");
const { pathToFileURL } = require("node:url");

const viewports = [
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 },
  { width: 1440, height: 900 },
];

const chromeCandidates = [
  process.env.CHROME_BIN,
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
].filter(Boolean);
const executablePath = chromeCandidates.find((candidate) => fs.existsSync(candidate));
if (!executablePath) throw new Error("Không tìm thấy Chrome hoặc Edge cục bộ để render.");

const screenId = "SCREEN-IH-PARENT-HOME";
const prototypeFile = path.join(__dirname, "index.html");
const repositoryRoot = path.resolve(__dirname, "../../..");
const outputDirectory = path.join(
  repositoryRoot,
  "design/screens/identity-household",
  screenId,
  "_direction-review",
);
const profileDirectory = fs.mkdtempSync(path.join(os.tmpdir(), "parent-home-editorial-"));
const portFile = path.join(profileDirectory, "DevToolsActivePort");
let browser;
let socket;
let sequence = 0;
const pending = new Map();
const waiters = new Map();
const keepAlive = setInterval(() => {}, 1_000);

const delay = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));

async function waitForPort() {
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    if (fs.existsSync(portFile)) {
      const [port] = fs.readFileSync(portFile, "utf8").trim().split(/\r?\n/u);
      if (port) return Number(port);
    }
    await delay(100);
  }
  throw new Error("Chrome không mở cổng kiểm tra trong thời gian cho phép.");
}

function createTarget(port) {
  return new Promise((resolve, reject) => {
    const request = http.request({
      hostname: "127.0.0.1",
      port,
      path: "/json/new?about%3Ablank",
      method: "PUT",
    }, (response) => {
      let body = "";
      response.setEncoding("utf8");
      response.on("data", (chunk) => { body += chunk; });
      response.on("end", () => {
        try {
          resolve(JSON.parse(body).webSocketDebuggerUrl);
        } catch (error) {
          reject(error);
        }
      });
    });
    request.on("error", reject);
    request.end();
  });
}

function send(method, params = {}) {
  const id = ++sequence;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    socket.send(JSON.stringify({ id, method, params }));
  });
}

function waitFor(method, timeoutMilliseconds = 15_000) {
  return new Promise((resolve, reject) => {
    const timeout = setTimeout(
      () => reject(new Error(`Không nhận được ${method}.`)),
      timeoutMilliseconds,
    );
    const handlers = waiters.get(method) || [];
    handlers.push((params) => {
      clearTimeout(timeout);
      resolve(params);
    });
    waiters.set(method, handlers);
  });
}

async function connect(webSocketUrl) {
  socket = new WebSocket(webSocketUrl);
  await new Promise((resolve, reject) => {
    socket.addEventListener("open", resolve, { once: true });
    socket.addEventListener("error", reject, { once: true });
  });
  socket.addEventListener("message", (event) => {
    const message = JSON.parse(String(event.data));
    if (message.id) {
      const handler = pending.get(message.id);
      if (!handler) return;
      pending.delete(message.id);
      if (message.error) handler.reject(new Error(message.error.message));
      else handler.resolve(message.result);
      return;
    }
    const handlers = waiters.get(message.method);
    if (handlers?.length) handlers.shift()(message.params);
  });
}

async function render(viewport) {
  await send("Emulation.setDeviceMetricsOverride", {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: 1,
    mobile: false,
    screenWidth: viewport.width,
    screenHeight: viewport.height,
  });
  const loaded = waitFor("Page.loadEventFired");
  await send("Page.navigate", { url: pathToFileURL(prototypeFile).href });
  await loaded;
  await send("Runtime.evaluate", {
    expression: "document.fonts.ready.then(() => new Promise(resolve => setTimeout(resolve, 420)))",
    awaitPromise: true,
  });

  const audit = await send("Runtime.evaluate", {
    expression: `({
      ready: document.documentElement.dataset.visualReviewReady,
      copyGate: document.documentElement.dataset.userLanguageGate,
      widthClass: document.documentElement.dataset.widthClass,
      overflowX: document.documentElement.scrollWidth > innerWidth + 1,
      viewport: { width: innerWidth, height: innerHeight },
      touchTargets: [...document.querySelectorAll('a')].map((node) => {
        const rect = node.getBoundingClientRect();
        return { label: node.getAttribute('aria-label') || node.textContent.trim(), width: rect.width, height: rect.height };
      })
    })`,
    returnByValue: true,
  });
  const result = audit.result.value;
  if (result.ready !== "true" || result.copyGate !== "passed" || result.overflowX) {
    throw new Error(`Kiểm tra bố cục thất bại: ${JSON.stringify(result)}`);
  }

  const screenshot = await send("Page.captureScreenshot", {
    format: "png",
    fromSurface: true,
    captureBeyondViewport: false,
  });
  const filename =
    `${screenId}__DEFAULT__${viewport.width}x${viewport.height}` +
    "__direction-editorial-v1.png";
  fs.writeFileSync(path.join(outputDirectory, filename), Buffer.from(screenshot.data, "base64"));
  process.stdout.write(`${filename} ${JSON.stringify(result)}\n`);
}

async function main() {
  fs.mkdirSync(outputDirectory, { recursive: true });
  browser = spawn(executablePath, [
    "--headless=new",
    "--remote-debugging-port=0",
    "--remote-allow-origins=*",
    `--user-data-dir=${profileDirectory}`,
    "--disable-gpu",
    "--disable-extensions",
    "--disable-background-networking",
    "--disable-component-update",
    "--disable-sync",
    "--hide-scrollbars",
    "--no-first-run",
    "--no-default-browser-check",
    "--no-sandbox",
    "--allow-file-access-from-files",
    "--force-device-scale-factor=1",
    "about:blank",
  ], { stdio: "ignore", windowsHide: true });

  const port = await waitForPort();
  await connect(await createTarget(port));
  await send("Page.enable");
  await send("Runtime.enable");
  for (const viewport of viewports) await render(viewport);
}

async function cleanup() {
  clearInterval(keepAlive);
  if (socket) {
    await send("Browser.close").catch(() => {});
    socket.close();
  }
  if (browser && browser.exitCode === null) browser.kill();
  await delay(200);
  for (let attempt = 0; attempt < 30; attempt += 1) {
    try {
      fs.rmSync(profileDirectory, { recursive: true, force: true });
      break;
    } catch (error) {
      if (attempt === 29) throw error;
      await delay(100);
    }
  }
}

main()
  .catch((error) => {
    process.stderr.write(`${error.stack || error}\n`);
    process.exitCode = 1;
  })
  .finally(cleanup);

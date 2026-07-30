const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { spawn } = require("node:child_process");
const { pathToFileURL } = require("node:url");

const screenId = "SCREEN-IH-PARENT-HOME";
const states = [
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
const selectedStates = process.env.PARENT_HOME_STATE
  ? states.filter((state) => state === process.env.PARENT_HOME_STATE)
  : states;
if (!selectedStates.length) {
  throw new Error(`Trạng thái ${process.env.PARENT_HOME_STATE} không thuộc Parent Home.`);
}
const viewports = [
  { width: 360, height: 800 },
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 1024, height: 1366 },
  { width: 1440, height: 900 },
];
const responsiveChecks = [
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
const repositoryRoot = path.resolve(__dirname, "../../..");
const outputDirectory = path.join(repositoryRoot, "design/screens/identity-household", screenId);
const temporaryRoot = path.resolve(os.tmpdir());
const profileDirectory = fs.mkdtempSync(path.join(temporaryRoot, "parent-home-cdp-"));
const portFile = path.join(profileDirectory, "DevToolsActivePort");
let browser;
let protocol;

const delay = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));

async function waitForPortFile() {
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

function openTarget(port) {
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
          const target = JSON.parse(body);
          if (!target.webSocketDebuggerUrl) throw new Error("Chrome không trả về địa chỉ kiểm tra trang.");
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
    this.webSocket = new WebSocket(webSocketUrl);
    this.sequence = 0;
    this.pending = new Map();
    this.waiters = new Map();
  }

  async open() {
    await new Promise((resolve, reject) => {
      const timeout = setTimeout(() => reject(new Error("Không thể kết nối trang render.")), 10_000);
      this.webSocket.addEventListener("open", () => {
        clearTimeout(timeout);
        resolve();
      }, { once: true });
      this.webSocket.addEventListener("error", () => {
        clearTimeout(timeout);
        reject(new Error("Kết nối trang render gặp lỗi."));
      }, { once: true });
    });
    this.webSocket.addEventListener("message", (event) => {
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
      waiters.shift()(message.params);
    });
  }

  send(method, params = {}) {
    const id = ++this.sequence;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.webSocket.send(JSON.stringify({ id, method, params }));
    });
  }

  waitFor(method, timeoutMilliseconds = 10_000) {
    return new Promise((resolve, reject) => {
      const waiters = this.waiters.get(method) || [];
      const timeout = setTimeout(() => reject(new Error(`Không nhận được ${method}.`)), timeoutMilliseconds);
      waiters.push((value) => {
        clearTimeout(timeout);
        resolve(value);
      });
      this.waiters.set(method, waiters);
    });
  }

  close() {
    this.webSocket.close();
  }
}

function buildUrl(state, width, textScale) {
  const url = new URL(pathToFileURL(prototypeFile));
  url.searchParams.set("state", state);
  url.searchParams.set("captureWidth", String(width));
  if (textScale) url.searchParams.set("textScale", String(textScale));
  return url.href;
}

async function setViewport(viewport) {
  await protocol.send("Emulation.setDeviceMetricsOverride", {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: 1,
    mobile: false,
    screenWidth: viewport.width,
    screenHeight: viewport.height,
  });
  await protocol.send("Emulation.setPageScaleFactor", { pageScaleFactor: 1 });
}

async function waitForStableLayout() {
  await protocol.send("Runtime.evaluate", {
    expression: "new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => { document.scrollingElement.scrollLeft = 0; document.scrollingElement.scrollTop = 0; scrollTo(0, 0); resolve(true); })))",
    awaitPromise: true,
    returnByValue: true,
  });
}

async function inspectPage() {
  const evaluation = await protocol.send("Runtime.evaluate", {
    expression: `({
      ready: document.documentElement.dataset.visualReviewReady,
      gate: document.documentElement.dataset.userLanguageGate,
      layout: document.documentElement.dataset.layoutAudit,
      widthClass: document.documentElement.dataset.widthClass,
      viewportWidth: Number(document.documentElement.dataset.viewportWidth),
      blocked: document.querySelector('.state-card[role="alert"]')?.textContent.includes('chưa sẵn sàng') || false,
      overflow: document.documentElement.scrollWidth > innerWidth + 1 || document.body.scrollWidth > innerWidth + 1,
      scrollX,
      scrollY,
      pageTop: visualViewport.pageTop,
      pageLeft: visualViewport.pageLeft,
      headerTop: document.querySelector('.parent-header')?.getBoundingClientRect().top,
      root: (() => {
        const rect = document.querySelector('.parent-home')?.getBoundingClientRect();
        return rect ? {left: rect.left, top: rect.top, width: rect.width} : null;
      })()
    })`,
    returnByValue: true,
  });
  return evaluation.result.value;
}

async function openPage(state, viewport, textScale) {
  await setViewport(viewport);
  const loaded = protocol.waitFor("Page.loadEventFired", 15_000);
  await protocol.send("Page.navigate", { url: buildUrl(state, viewport.width, textScale) });
  await loaded;
  await waitForStableLayout();
  return inspectPage();
}

function assertReady(page, state, viewport) {
  const name = `${state}/${viewport.width}x${viewport.height}`;
  if (
    page.ready !== "true"
    || page.gate !== "passed"
    || page.layout !== "passed"
    || page.blocked
    || page.overflow
    || page.scrollX !== 0
    || page.scrollY !== 0
    || page.pageTop !== 0
    || page.pageLeft !== 0
    || page.headerTop !== 0
    || !page.root
    || page.root.left !== 0
    || page.root.top !== 0
    || Math.round(page.root.width) !== viewport.width
    || page.viewportWidth !== viewport.width
  ) {
    throw new Error(`${name} chưa sẵn sàng: ${JSON.stringify(page)}`);
  }
}

function assertPngDimensions(buffer, viewport, filename) {
  const signature = buffer.subarray(1, 4).toString("ascii");
  const width = buffer.readUInt32BE(16);
  const height = buffer.readUInt32BE(20);
  if (signature !== "PNG" || width !== viewport.width || height !== viewport.height) {
    throw new Error(`${filename} có kích thước ${width}x${height}, không khớp ${viewport.width}x${viewport.height}.`);
  }
}

async function render() {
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
  ], { windowsHide: true, stdio: "ignore" });

  const port = await waitForPortFile();
  protocol = new DevToolsProtocol(await openTarget(port));
  await protocol.open();
  await protocol.send("Page.enable");
  await protocol.send("Runtime.enable");

  const audits = [];
  for (const viewport of responsiveChecks) {
    const page = await openPage("DEFAULT", viewport);
    assertReady(page, "DEFAULT", viewport);
    if (page.widthClass !== viewport.expectedClass) {
      throw new Error(`${viewport.width} phải là ${viewport.expectedClass}, nhận ${page.widthClass}.`);
    }
    audits.push({ viewport: `${viewport.width}x${viewport.height}`, widthClass: page.widthClass });
  }
  const largeTextPage = await openPage("LARGE_TEXT", { width: 390, height: 844 }, 2);
  assertReady(largeTextPage, "LARGE_TEXT@2.0", { width: 390, height: 844 });
  audits.push({ viewport: "390x844@2.0", widthClass: largeTextPage.widthClass });

  fs.mkdirSync(outputDirectory, { recursive: true });
  const renders = [];
  for (const state of selectedStates) {
    for (const viewport of viewports) {
      const page = await openPage(state, viewport);
      assertReady(page, state, viewport);
      const screenshot = await protocol.send("Page.captureScreenshot", {
        format: "png",
        fromSurface: true,
        captureBeyondViewport: false,
        clip: {
          x: 0,
          y: 0,
          width: viewport.width,
          height: viewport.height,
          scale: 1,
        },
      });
      const buffer = Buffer.from(screenshot.data, "base64");
      const filename = `${screenId}__${state}__${viewport.width}x${viewport.height}__v4.png`;
      assertPngDimensions(buffer, viewport, filename);
      fs.writeFileSync(path.join(outputDirectory, filename), buffer);
      renders.push({ state, viewport: `${viewport.width}x${viewport.height}`, filename, bytes: buffer.length });
    }
  }

  process.stdout.write(`${JSON.stringify({
    screenId,
    method: "STATIC_HTML_CHROME_CDP",
    applicableStates: selectedStates.length,
    renders: renders.length,
    responsiveAudit: audits,
    files: renders,
  }, null, 2)}\n`);
}

async function cleanup() {
  try {
    if (protocol) {
      await protocol.send("Browser.close").catch(() => {});
      protocol.close();
    }
  } finally {
    if (browser && browser.exitCode === null) browser.kill();
    const resolvedProfile = path.resolve(profileDirectory);
    if (
      path.dirname(resolvedProfile) !== temporaryRoot
      || !path.basename(resolvedProfile).startsWith("parent-home-cdp-")
    ) {
      throw new Error("Từ chối dọn thư mục tạm ngoài vị trí render đã xác minh.");
    }
    for (let attempt = 0; attempt < 30; attempt += 1) {
      try {
        fs.rmSync(resolvedProfile, { recursive: true, force: true });
        break;
      } catch (error) {
        if (attempt === 29) throw error;
        await delay(100);
      }
    }
  }
}

render()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(cleanup);

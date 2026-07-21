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

const executablePath = [
  process.env.CHROME_BIN,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
].filter(Boolean).find(candidate => fs.existsSync(candidate));

if (!executablePath) throw new Error('Không tìm thấy Chrome hoặc Edge cục bộ để kiểm tra DOM.');

const prototypeFile = path.join(__dirname, 'index.html');
const chromeProfileDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'f041-a11y-'));

const stripMarkup = value => value
  .replace(/<[^>]+>/g, ' ')
  .replace(/&(?:nbsp|rarr|larr|amp|lt|gt);/g, ' ')
  .replace(/\s+/g, ' ')
  .trim();

const count = (source, expression) => [...source.matchAll(expression)].length;

try {
  const reports = [];

  for (const state of states) {
    const url = new URL(pathToFileURL(prototypeFile));
    url.searchParams.set('screen', 'F-041');
    url.searchParams.set('state', state);
    url.searchParams.set('captureWidth', '390');

    const result = spawnSync(executablePath, [
      '--dump-dom',
      '--headless=new',
      `--user-data-dir=${chromeProfileDirectory}`,
      '--disable-background-networking',
      '--disable-background-mode',
      '--disable-component-update',
      '--disable-extensions',
      '--disable-sync',
      '--disable-gpu',
      '--hide-scrollbars',
      '--no-first-run',
      '--no-default-browser-check',
      '--no-sandbox',
      '--allow-file-access-from-files',
      '--run-all-compositor-stages-before-draw',
      '--virtual-time-budget=500',
      url.href
    ], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024, timeout: 30000 });

    if (result.status !== 0) throw new Error(`${state}: Chrome Headless không trả về DOM.`);
    const dom = result.stdout;
    const issues = [];

    if (!/<html\b[^>]*\blang="vi"/i.test(dom)) issues.push('thiếu ngôn ngữ tài liệu');
    if (count(dom, /<main\b/gi) !== 1) issues.push('cần đúng một vùng nội dung chính');
    if (count(dom, /<h1\b/gi) !== 1) issues.push('cần đúng một tiêu đề cấp một');
    if (!dom.includes('data-user-language-gate="passed"')) issues.push('không vượt cổng ngôn ngữ');
    if (!dom.includes('data-visual-review-ready="true"')) issues.push('chưa sẵn sàng review');

    for (const image of dom.matchAll(/<img\b([^>]*)>/gi)) {
      if (!/\balt="[^"]+"/i.test(image[1])) issues.push('ảnh thiếu mô tả');
    }

    for (const control of dom.matchAll(/<(a|button)\b([^>]*)>([\s\S]*?)<\/\1>/gi)) {
      const attributes = control[2];
      const accessibleText = stripMarkup(control[3]);
      if (!accessibleText && !/\baria-label="[^"]+"/i.test(attributes)) {
        issues.push(`${control[1]} thiếu tên truy cập`);
      }
    }

    const ids = [...dom.matchAll(/\bid="([^"]+)"/gi)].map(match => match[1]);
    if (new Set(ids).size !== ids.length) issues.push('ID bị trùng');
    if (issues.length) throw new Error(`${state}: ${[...new Set(issues)].join('; ')}`);

    reports.push({ state, result: 'PASSED' });
  }

  process.stdout.write(`${JSON.stringify({ result: 'A11Y_DOM_VALID', reports }, null, 2)}\n`);
} finally {
  fs.rmSync(chromeProfileDirectory, { recursive: true, force: true });
}

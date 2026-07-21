const fs = require('node:fs');
const path = require('node:path');
const sharp = require('sharp');

const repo = path.resolve(__dirname, '../..');
const evidenceRoot = path.join(repo, 'design/screens/ownership-entitlement');
const auditRoot = path.join(__dirname, 'build/visual-audit');
const viewports = ['390x844', '360x800', '430x932', '1024x1366'];
const screens = ['F-018', 'F-019', 'F-020', 'F-021', 'F-022', 'F-023', 'F-025', 'F-045'];

function escapeXml(value) {
  return value.replace(/[&<>"']/g, character => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&apos;' })[character]);
}

function filesFor(viewport) {
  return screens.flatMap(screen => {
    const manifest = JSON.parse(fs.readFileSync(path.join(evidenceRoot, screen, 'screen-manifest.json'), 'utf8'));
    return Object.entries(manifest.states).flatMap(([state, delivery]) => delivery.render_files.filter(file => file.includes(`__${viewport}__`)).map(file => ({ screen, state, file: path.join(repo, file) })));
  });
}

async function inspect(item, viewport) {
  const [width, height] = viewport.split('x').map(Number);
  const { data, info } = await sharp(item.file).removeAlpha().raw().toBuffer({ resolveWithObject: true });
  let pureDebugRed = 0;
  let debugEdgeYellow = 0;
  let edgeInk = 0;
  let bottomInk = 0;
  let headerLogoPixels = 0;
  let headerHelpInk = 0;
  const railLeft = width >= 700 ? Math.round((width - 720) / 2) : 0;
  const railWidth = width >= 700 ? 720 : width;
  const headerInset = width >= 700 ? 56 : 20;
  const helpLeft = railLeft + railWidth - headerInset - 72;
  const helpRight = railLeft + railWidth - headerInset;
  for (let y = 0; y < info.height; y += 1) for (let x = 0; x < info.width; x += 1) {
    const offset = (y * info.width + x) * info.channels;
    const r = data[offset], g = data[offset + 1], b = data[offset + 2];
    const chroma = Math.max(r, g, b) - Math.min(r, g, b);
    const contentPixel = Math.min(r, g, b) < 205 || chroma > 55;
    if (r > 245 && g < 30 && b < 30) pureDebugRed += 1;
    if ((x < 8 || x >= width - 8) && r > 230 && g > 140 && g < 230 && b < 80) debugEdgeYellow += 1;
    if ((x < 8 || x >= width - 8) && contentPixel) edgeInk += 1;
    if (y >= height - 12 && contentPixel) bottomInk += 1;
    if (x >= width / 2 - 25 && x < width / 2 + 25 && y >= 10 && y < 62 && r > 145 && g < 215 && b < 205) headerLogoPixels += 1;
    if (x >= helpLeft && x < helpRight && y >= 10 && y < 64 && r < 145 && g < 170 && b < 215) headerHelpInk += 1;
  }
  return {
    ...item,
    pureDebugRed,
    debugEdgeYellow,
    edgeInk,
    bottomInk,
    headerLogoPixels,
    headerHelpInk,
    flagged: pureDebugRed > 8 || debugEdgeYellow > 8 || edgeInk > height * 0.08 || bottomInk > width * 0.05 || headerLogoPixels < 50 || headerHelpInk < 30,
  };
}

async function contactSheet(viewport, items) {
  const [width, height] = viewport.split('x').map(Number);
  const scale = viewport === '1024x1366' ? 0.18 : 0.28;
  const thumbWidth = Math.round(width * scale);
  const thumbHeight = Math.round(height * scale);
  const labelHeight = 26;
  const columns = 8;
  const rows = Math.ceil(items.length / columns);
  const canvasWidth = columns * thumbWidth;
  const canvasHeight = rows * (thumbHeight + labelHeight);
  const composites = [];
  for (let index = 0; index < items.length; index += 1) {
    const item = items[index];
    const left = (index % columns) * thumbWidth;
    const top = Math.floor(index / columns) * (thumbHeight + labelHeight);
    const image = await sharp(item.file).resize(thumbWidth, thumbHeight, { fit: 'fill' }).png().toBuffer();
    const label = `${item.screen} ${item.state}${item.flagged ? '  CHECK' : ''}`;
    const svg = Buffer.from(`<svg width="${thumbWidth}" height="${labelHeight}" xmlns="http://www.w3.org/2000/svg"><rect width="100%" height="100%" fill="${item.flagged ? '#FFF1F0' : '#FFFFFF'}"/><text x="8" y="18" fill="#081A36" font-family="Segoe UI, Arial" font-size="11" font-weight="700">${escapeXml(label)}</text></svg>`);
    composites.push({ input: svg, left, top });
    composites.push({ input: image, left, top: top + labelHeight });
  }
  fs.mkdirSync(auditRoot, { recursive: true });
  const output = path.join(auditRoot, `contact-${viewport}.png`);
  await sharp({ create: { width: canvasWidth, height: canvasHeight, channels: 3, background: '#E9EEF6' } }).composite(composites).png().toFile(output);
  return output;
}

async function main() {
  const report = [];
  const sheets = [];
  for (const viewport of viewports) {
    const inspected = [];
    for (const item of filesFor(viewport)) inspected.push(await inspect(item, viewport));
    report.push(...inspected);
    sheets.push(await contactSheet(viewport, inspected));
  }
  const summary = {
    checked: report.length,
    pureDebugRedFiles: report.filter(item => item.pureDebugRed > 8).map(item => `${item.screen}/${item.state}/${path.basename(item.file)}`),
    debugStripeFiles: report.filter(item => item.pureDebugRed > 8 || item.debugEdgeYellow > 8).map(item => path.basename(item.file)),
    edgeContactFiles: report.filter(item => item.edgeInk > Number(item.file.match(/__(\d+)x(\d+)__/)[2]) * 0.08).map(item => path.basename(item.file)),
    bottomContactFiles: report.filter(item => item.bottomInk > Number(item.file.match(/__(\d+)x(\d+)__/)[1]) * 0.05).map(item => path.basename(item.file)),
    missingLogoFiles: report.filter(item => item.headerLogoPixels < 50).map(item => path.basename(item.file)),
    missingHelpFiles: report.filter(item => item.headerHelpInk < 30).map(item => path.basename(item.file)),
    sheets,
  };
  fs.writeFileSync(path.join(auditRoot, 'layout-report.json'), `${JSON.stringify(summary, null, 2)}\n`, 'utf8');
  process.stdout.write(`${JSON.stringify(summary, null, 2)}\n`);
}

main().catch(error => { process.stderr.write(`${error.stack || error.message}\n`); process.exitCode = 1; });

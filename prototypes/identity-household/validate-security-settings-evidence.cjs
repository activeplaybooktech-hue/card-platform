const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..', '..');
const states = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'
];
const viewports = ['360x800', '390x844', '430x932', '1024x1366'];
const screens = {
  'F-042': ['EMPTY', 'PERMISSION_REQUIRED'],
  'F-043': [],
  'F-044': ['PERMISSION_REQUIRED', 'DESTRUCTIVE_CONFIRMATION'],
  'F-051': ['EMPTY', 'DESTRUCTIVE_CONFIRMATION']
};
const failures = [];
const results = [];

function luminance(hex) {
  const channels = hex.match(/[a-f\d]{2}/gi).map(value => parseInt(value, 16) / 255).map(value => value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4);
  return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2];
}
function contrast(foreground, background) {
  const values = [luminance(foreground), luminance(background)].sort((a, b) => b - a);
  return (values[0] + 0.05) / (values[1] + 0.05);
}

function fail(message) { failures.push(message); }
function readStrict(relative) {
  const buffer = fs.readFileSync(path.join(root, relative));
  try { return new TextDecoder('utf-8', {fatal: true}).decode(buffer); }
  catch { fail(`${relative}: UTF-8 không hợp lệ`); return ''; }
}
function pngDimensions(relative) {
  const buffer = fs.readFileSync(path.join(root, relative));
  if (buffer.subarray(1, 4).toString('ascii') !== 'PNG') fail(`${relative}: không phải PNG`);
  return [buffer.readUInt32BE(16), buffer.readUInt32BE(20)];
}
function scanText(relative, slice) {
  const text = slice || readStrict(relative);
  const cp = (...values) => String.fromCodePoint(...values);
  const markers = [
    cp(0xfffd), cp(0x00c4, 0x2018), cp(0x00c6, 0x00b0), cp(0x00c6, 0x00a1),
    cp(0x00e1, 0x00ba), cp(0x00e1, 0x00bb), cp(0x00e2, 0x20ac),
    cp(0x00c2, 0x00b0), cp(0x00c2, 0x00b7),
  ];
  for (const marker of markers) if (text.includes(marker)) fail(`${relative}: phát hiện dấu hiệu mojibake ${JSON.stringify(marker)}`);
}
function marked(relative, start, end) {
  const text = readStrict(relative); const from = text.indexOf(start); const to = text.indexOf(end);
  if (from < 0 || to < from) { fail(`${relative}: thiếu evidence marker`); return ''; }
  return text.slice(from, to + end.length);
}

let pngCount = 0;
for (const [screen, notApplicable] of Object.entries(screens)) {
  const manifestPath = `design/screens/identity-household/${screen}/screen-manifest.json`;
  const requirementPath = `docs/requirements/01_identity_household/screens/${screen}.md`;
  const manifest = JSON.parse(readStrict(manifestPath));
  const requirement = readStrict(requirementPath);
  scanText(manifestPath, JSON.stringify(manifest));
  scanText(requirementPath, requirement);
  if (manifest.status !== 'PENDING_HUMAN_REVIEW') fail(`${screen}: manifest status không an toàn`);
  if (manifest.human_visual_approval.status !== 'PENDING' || manifest.human_visual_approval.reviewer !== null) fail(`${screen}: human approval bị ghi sai`);
  if (Object.keys(manifest.states).join('|') !== states.join('|')) fail(`${screen}: manifest không đủ/đúng thứ tự 15 state`);
  if (manifest.traceability.length !== 15) fail(`${screen}: traceability manifest không đủ 15 dòng`);
  for (let section = 1; section <= 20; section += 1) {
    if (section === 16) {
      if (!requirement.includes('## EMOTIONAL AND TRUST DESIGN')) fail(`${screen}: thiếu mục 16 Emotional and Trust Design`);
    } else if (!requirement.includes(`## ${section}.`)) fail(`${screen}: thiếu mục ${section}`);
  }
  for (const state of states) {
    const applicable = !notApplicable.includes(state);
    const stateRecord = manifest.states[state];
    if (stateRecord.applicability !== (applicable ? 'APPLICABLE' : 'NOT APPLICABLE')) fail(`${screen}/${state}: applicability sai`);
    if (!applicable) {
      if (stateRecord.delivery_status !== 'NOT_APPLICABLE' || stateRecord.render_files.length || stateRecord.prototype_refs.length) fail(`${screen}/${state}: NOT APPLICABLE vẫn có evidence`);
      continue;
    }
    if (stateRecord.delivery_status !== 'REVIEW_PENDING' || stateRecord.render_files.length !== 4) fail(`${screen}/${state}: delivery chưa đủ`);
    for (const viewport of viewports) {
      const [width, height] = viewport.split('x').map(Number);
      const relative = `design/screens/identity-household/${screen}/${screen}__${state}__${viewport}__v1.png`;
      if (!fs.existsSync(path.join(root, relative))) { fail(`${relative}: thiếu file`); continue; }
      const [actualWidth, actualHeight] = pngDimensions(relative);
      if (actualWidth !== width || actualHeight !== height) fail(`${relative}: ${actualWidth}x${actualHeight} không khớp`);
      if (!manifest.states[state].render_files.includes(relative)) fail(`${screen}/${state}: manifest thiếu ${viewport}`);
      pngCount += 1;
    }
    const preview = `![${screen} ${state} 390×844]`;
    if (!requirement.includes(preview)) fail(`${screen}/${state}: Requirement chưa nhúng preview`);
  }
  results.push(`${screen}: ${(states.length - notApplicable.length) * 4} PNG, 15 state, human=PENDING`);
}

const traceability = readStrict('docs/traceability/Screen_Visual_Traceability.csv').split(/\r?\n/).filter(line => /,"F-0(?:42|43|44|51)",/.test(line));
if (traceability.length !== 60) fail(`Screen_Visual_Traceability: cần 60 dòng, có ${traceability.length}`);
scanText('docs/traceability/Screen_Visual_Traceability.csv (target rows)', traceability.join('\n'));
const backlog = readStrict('docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv').split(/\r?\n/).filter(line => /^"F-0(?:42|43|44|51)",/.test(line));
if (backlog.length !== 4 || backlog.some(line => !line.includes('PENDING_HUMAN_REVIEW'))) fail('Backlog: bốn màn chưa đồng bộ PENDING_HUMAN_REVIEW');
scanText('docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv (target rows)', backlog.join('\n'));
const initialTraceability = readStrict('docs/traceability/Initial_Traceability_Matrix.csv').split(/\r?\n/).filter(line => /^"TR-(?:001|022|025|028)",/.test(line));
if (initialTraceability.length !== 4 || initialTraceability.some(line => !/EVIDENCE_(?:INVENTORIED|READY)/u.test(line))) fail('Initial_Traceability_Matrix: bốn capability row chưa đồng bộ evidence');
scanText('docs/traceability/Initial_Traceability_Matrix.csv (target rows)', initialTraceability.join('\n'));

scanText('docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md (target block)', marked('docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md', '<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->', '<!-- SECURITY_SETTINGS_F042_F051_END -->'));
scanText('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md (target block)', marked('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md', '<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->', '<!-- SECURITY_SETTINGS_F042_F051_END -->'));
for (const relative of [
  'prototypes/identity-household/assets/security-settings.js',
  'prototypes/identity-household/assets/security-settings.css',
  'prototypes/identity-household/render-security-settings-cdp.cjs',
  'prototypes/identity-household/generate-security-settings-evidence.cjs',
  'tests/acceptance/identity_household/ui/UC-FAM-001_identity_visual.feature',
  'tests/acceptance/identity_household/ui/UC-FAM-003_device_visual.feature'
]) scanText(relative);

const contrastPairs = [
  ['navy/white', '#01235E', '#FFFFFF'], ['ink/white', '#081A36', '#FFFFFF'],
  ['soft/white', '#52637B', '#FFFFFF'], ['teal text/white', '#007D79', '#FFFFFF'],
  ['danger/white', '#902D29', '#FFFFFF'], ['warning/cream', '#7D5100', '#FFFAF0'],
  ['teal dark/mint', '#006D69', '#E8FBFA']
];
const ratios = contrastPairs.map(([name, foreground, background]) => [name, contrast(foreground, background)]);
for (const [name, ratio] of ratios) if (ratio < 4.5) fail(`Contrast ${name}: ${ratio.toFixed(2)}:1 dưới 4.5:1`);

if (pngCount !== 216) fail(`Tổng PNG: cần 216, có ${pngCount}`);
if (failures.length) {
  process.stderr.write(`VALIDATION FAILED (${failures.length})\n${failures.map(item => `- ${item}`).join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write(`VALIDATION PASSED\n${results.map(item => `- ${item}`).join('\n')}\n- Tổng: ${pngCount} PNG; 54 state áp dụng; 60 dòng traceability\n- Contrast: ${ratios.map(([name, ratio]) => `${name} ${ratio.toFixed(2)}:1`).join('; ')}\n`);
}

const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');
const {canonicalStates, screens, variantsFor} = require('./visual-config.cjs');

const root = path.resolve(__dirname, '../..');
const visualRoot = path.join(root, 'design/screens/scan-recognition-linker');
const expectedPng = Object.values(screens).reduce((total, screen) => total + screen.applicable
  .filter(state => !screen.blocked.includes(state))
  .reduce((stateTotal, state) => stateTotal + (screen.viewports.length * variantsFor(screen, state).length), 0), 0);
const expectedNotApplicable = Object.values(screens).reduce(
  (total, screen) => total + canonicalStates.filter(state => !screen.applicable.includes(state)).length,
  0
);
const errors = [];
let pngCount = 0;
const manifestRenderFiles = [];

function fail(message) {
  errors.push(message);
}

function pngDimensions(file) {
  const buffer = fs.readFileSync(file);
  if (buffer.length < 24 || buffer.toString('hex', 0, 8) !== '89504e470d0a1a0a') return null;
  return {width: buffer.readUInt32BE(16), height: buffer.readUInt32BE(20)};
}

function decodePngRgb(file, maxRow) {
  const buffer = fs.readFileSync(file);
  const width = buffer.readUInt32BE(16);
  const height = buffer.readUInt32BE(20);
  const bitDepth = buffer[24];
  const colorType = buffer[25];
  const interlace = buffer[28];
  if (bitDepth !== 8 || colorType !== 2 || interlace !== 0) {
    throw new Error(`${file}: validator chỉ chấp nhận RGB8 non-interlaced Chrome PNG`);
  }
  const idat = [];
  let offset = 8;
  while (offset < buffer.length) {
    const length = buffer.readUInt32BE(offset);
    const type = buffer.toString('ascii', offset + 4, offset + 8);
    if (type === 'IDAT') idat.push(buffer.subarray(offset + 8, offset + 8 + length));
    offset += 12 + length;
  }
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const bytesPerPixel = 3;
  const stride = width * bytesPerPixel;
  let previous = Buffer.alloc(stride);
  const rows = [];
  const rowLimit = Math.min(height, maxRow + 1);
  for (let y = 0; y < rowLimit; y += 1) {
    const sourceOffset = y * (stride + 1);
    const filter = raw[sourceOffset];
    const source = raw.subarray(sourceOffset + 1, sourceOffset + 1 + stride);
    const row = Buffer.allocUnsafe(stride);
    for (let x = 0; x < stride; x += 1) {
      const left = x >= bytesPerPixel ? row[x - bytesPerPixel] : 0;
      const up = previous[x];
      const upLeft = x >= bytesPerPixel ? previous[x - bytesPerPixel] : 0;
      let predictor = 0;
      if (filter === 1) predictor = left;
      else if (filter === 2) predictor = up;
      else if (filter === 3) predictor = Math.floor((left + up) / 2);
      else if (filter === 4) {
        const estimate = left + up - upLeft;
        const leftDistance = Math.abs(estimate - left);
        const upDistance = Math.abs(estimate - up);
        const upLeftDistance = Math.abs(estimate - upLeft);
        predictor = leftDistance <= upDistance && leftDistance <= upLeftDistance ? left : upDistance <= upLeftDistance ? up : upLeft;
      } else if (filter !== 0) {
        throw new Error(`${file}: PNG filter ${filter} không được hỗ trợ`);
      }
      row[x] = (source[x] + predictor) & 0xff;
    }
    rows.push(row);
    previous = row;
  }
  return {width, rows};
}

function brandInkCount(file, screenId) {
  const operator = screenId === 'O-008';
  const bounds = operator
    ? {left: 16, right: 210, top: 16, bottom: 92}
    : {left: 14, right: 68, top: 12, bottom: 66};
  const image = decodePngRgb(file, bounds.bottom);
  let count = 0;
  for (let y = bounds.top; y <= bounds.bottom && y < image.rows.length; y += 1) {
    const row = image.rows[y];
    for (let x = bounds.left; x <= bounds.right && x < image.width; x += 1) {
      const offset = x * 3;
      const red = row[offset];
      const green = row[offset + 1];
      const blue = row[offset + 2];
      const range = Math.max(red, green, blue) - Math.min(red, green, blue);
      if (Math.min(red, green, blue) < 218 || range > 28) count += 1;
    }
  }
  return count;
}

function sameJson(left, right) {
  return JSON.stringify(left) === JSON.stringify(right);
}

function parseCsvLine(line) {
  const cells = [];
  let value = '';
  let quoted = false;
  for (let index = 0; index < line.length; index += 1) {
    const character = line[index];
    if (character === '"') {
      if (quoted && line[index + 1] === '"') {
        value += '"';
        index += 1;
      } else {
        quoted = !quoted;
      }
    } else if (character === ',' && !quoted) {
      cells.push(value);
      value = '';
    } else {
      value += character;
    }
  }
  cells.push(value);
  return cells;
}

function validateSchemaValue(value, schema, rootSchema, pointer, output) {
  if (schema.$ref) {
    const target = schema.$ref.slice(2).split('/').reduce((current, part) => current[part.replaceAll('~1', '/').replaceAll('~0', '~')], rootSchema);
    validateSchemaValue(value, target, rootSchema, pointer, output);
    return;
  }
  const trial = candidate => {
    const trialErrors = [];
    validateSchemaValue(value, candidate, rootSchema, pointer, trialErrors);
    return trialErrors.length === 0;
  };
  if (schema.if) {
    const branch = trial(schema.if) ? schema.then : schema.else;
    if (branch) validateSchemaValue(value, branch, rootSchema, pointer, output);
  }
  for (const item of schema.allOf || []) validateSchemaValue(value, item, rootSchema, pointer, output);
  if (schema.anyOf && !schema.anyOf.some(trial)) output.push(`${pointer}: không khớp anyOf`);
  if (schema.not && trial(schema.not)) output.push(`${pointer}: vi phạm not`);

  const types = schema.type ? (Array.isArray(schema.type) ? schema.type : [schema.type]) : [];
  const actualType = value === null ? 'null' : Array.isArray(value) ? 'array' : typeof value;
  if (types.length && !types.includes(actualType)) {
    output.push(`${pointer}: type ${actualType}, expected ${types.join('|')}`);
    return;
  }
  if (schema.const !== undefined && !sameJson(value, schema.const)) output.push(`${pointer}: không khớp const`);
  if (schema.enum && !schema.enum.some(item => sameJson(item, value))) output.push(`${pointer}: không thuộc enum`);

  if (typeof value === 'string') {
    if (schema.minLength !== undefined && value.length < schema.minLength) output.push(`${pointer}: ngắn hơn minLength`);
    if (schema.pattern && !(new RegExp(schema.pattern, 'u')).test(value)) output.push(`${pointer}: không khớp pattern`);
    if (schema.format === 'date-time' && Number.isNaN(Date.parse(value))) output.push(`${pointer}: date-time không hợp lệ`);
  }
  if (Array.isArray(value)) {
    if (schema.minItems !== undefined && value.length < schema.minItems) output.push(`${pointer}: thiếu items`);
    if (schema.maxItems !== undefined && value.length > schema.maxItems) output.push(`${pointer}: vượt maxItems`);
    if (schema.uniqueItems && new Set(value.map(item => JSON.stringify(item))).size !== value.length) output.push(`${pointer}: items không unique`);
    if (schema.items) value.forEach((item, index) => validateSchemaValue(item, schema.items, rootSchema, `${pointer}/${index}`, output));
    if (schema.contains && !value.some(item => {
      const itemErrors = [];
      validateSchemaValue(item, schema.contains, rootSchema, `${pointer}/contains`, itemErrors);
      return itemErrors.length === 0;
    })) output.push(`${pointer}: không có item khớp contains`);
  }
  if (value && typeof value === 'object' && !Array.isArray(value)) {
    for (const required of schema.required || []) {
      if (!Object.prototype.hasOwnProperty.call(value, required)) output.push(`${pointer}: thiếu ${required}`);
    }
    for (const [key, child] of Object.entries(schema.properties || {})) {
      if (Object.prototype.hasOwnProperty.call(value, key)) {
        validateSchemaValue(value[key], child, rootSchema, `${pointer}/${key}`, output);
      }
    }
    if (schema.additionalProperties === false) {
      const allowed = new Set(Object.keys(schema.properties || {}));
      for (const key of Object.keys(value)) if (!allowed.has(key)) output.push(`${pointer}: property không được phép ${key}`);
    }
  }
}

const manifestSchema = JSON.parse(fs.readFileSync(
  path.join(root, '.agents/skills/active-playbook-screen-design/screen-manifest.schema.json'),
  'utf8'
));

for (const [screenId, screen] of Object.entries(screens)) {
  const manifestFile = path.join(visualRoot, screenId, 'screen-manifest.json');
  if (!fs.existsSync(manifestFile)) {
    fail(`${screenId}: thiếu manifest`);
    continue;
  }
  const manifest = JSON.parse(fs.readFileSync(manifestFile, 'utf8'));
  const schemaErrors = [];
  validateSchemaValue(manifest, manifestSchema, manifestSchema, screenId, schemaErrors);
  for (const error of schemaErrors) fail(`${screenId} schema: ${error}`);
  if (manifest.screen_id !== screenId) fail(`${screenId}: screen_id sai`);
  if (manifest.screen_id_authority !== 'PROVISIONAL_PENDING_ODG_009') fail(`${screenId}: authority sai`);
  if (manifest.source?.render_method !== 'STATIC_HTML_PLAYWRIGHT') fail(`${screenId}: render method sai`);
  if (manifest.human_visual_approval?.status !== 'PENDING') fail(`${screenId}: human approval không còn PENDING`);
  if (manifest.human_visual_approval?.reviewer !== null) fail(`${screenId}: reviewer bị tự gán`);
  if ((manifest.human_visual_approval?.approved_baseline_files || []).length) fail(`${screenId}: có baseline chưa được human approve`);
  const stateNames = Object.keys(manifest.states || {});
  if (JSON.stringify(stateNames) !== JSON.stringify(canonicalStates)) fail(`${screenId}: không đúng exact 15-state order`);
  for (const state of canonicalStates) {
    const delivery = manifest.states?.[state];
    if (!delivery) continue;
    const applicable = screen.applicable.includes(state);
    const blocked = screen.blocked.includes(state);
    if (!applicable) {
      if (delivery.delivery_status !== 'NOT_APPLICABLE') fail(`${screenId}/${state}: status N/A sai`);
      if (delivery.prototype_refs.length || delivery.render_files.length) fail(`${screenId}/${state}: có evidence giả`);
      continue;
    }
    if (blocked) {
      if (delivery.delivery_status !== 'RENDER_BLOCKED') fail(`${screenId}/${state}: blocker không trung thực`);
      if (delivery.prototype_refs.length || delivery.render_files.length) fail(`${screenId}/${state}: blocked nhưng có evidence`);
      continue;
    }
    const expectedForState = screen.viewports.length * variantsFor(screen, state).length;
    if (delivery.delivery_status !== 'REVIEW_PENDING') fail(`${screenId}/${state}: chưa review pending`);
    if (delivery.render_files.length !== expectedForState) fail(`${screenId}/${state}: expected ${expectedForState} PNG`);
    for (const relative of delivery.render_files) {
      const absolute = path.join(root, relative);
      if (!fs.existsSync(absolute)) {
        fail(`${screenId}/${state}: thiếu ${relative}`);
        continue;
      }
      const dimensions = pngDimensions(absolute);
      const match = relative.match(/__(\d+)x(\d+)__v\d+\.png$/);
      if (!dimensions || !match) {
        fail(`${relative}: PNG/name không hợp lệ`);
        continue;
      }
      if (dimensions.width !== Number(match[1]) || dimensions.height !== Number(match[2])) {
        fail(`${relative}: ${dimensions.width}x${dimensions.height} không khớp tên`);
      }
      const ink = brandInkCount(absolute, screenId);
      const minimumInk = screenId === 'O-008' ? 450 : 80;
      if (ink < minimumInk) fail(`${relative}: brand asset không hiện đủ (${ink} < ${minimumInk} pixels)`);
      manifestRenderFiles.push(relative);
      pngCount += 1;
    }
  }
  if ((manifest.traceability || []).length < canonicalStates.length) fail(`${screenId}: thiếu traceability state`);
}

if (pngCount !== expectedPng) fail(`Tổng PNG trong manifest ${pngCount}, expected ${expectedPng}`);
const actualPng = fs.existsSync(visualRoot)
  ? fs.readdirSync(visualRoot, {recursive: true}).filter(file => String(file).endsWith('.png')).length
  : 0;
if (actualPng !== expectedPng) fail(`Tổng PNG trên đĩa ${actualPng}, expected ${expectedPng}`);

const visualTraceFile = path.join(root, 'docs/traceability/Scan_Recognition_Linker_Visual_Evidence_Traceability.csv');
if (!fs.existsSync(visualTraceFile)) {
  fail('Thiếu visual evidence traceability CSV');
} else {
  const traceLines = fs.readFileSync(visualTraceFile, 'utf8').trim().split('\n');
  const rows = traceLines.slice(1).map(parseCsvLine);
  if (rows.length !== expectedPng + expectedNotApplicable) {
    fail(`Visual trace có ${rows.length} rows, expected ${expectedPng + expectedNotApplicable}`);
  }
  const screenshotRows = rows.filter(row => row[9] !== 'NOT_APPLICABLE');
  const screenshotSet = new Set(screenshotRows.map(row => row[9]));
  if (screenshotRows.length !== screenshotSet.size) fail('Visual trace có screenshot trùng');
  for (const relative of manifestRenderFiles) {
    if (!screenshotSet.has(relative)) fail(`Visual trace thiếu ${relative}`);
  }
  const notApplicableRows = rows.filter(row => row[12] === 'NOT_APPLICABLE');
  if (notApplicableRows.length !== expectedNotApplicable) {
    fail(`Visual trace có ${notApplicableRows.length} N/A rows, expected ${expectedNotApplicable}`);
  }
}

const textRoots = [
  path.join(root, 'prototypes/scan-recognition-linker'),
  path.join(root, 'docs/requirements/05_scan_recognition_linker'),
  path.join(root, 'docs/reviews'),
  path.join(root, 'docs/design/galleries'),
  path.join(root, 'docs/traceability'),
  path.join(root, 'tests/acceptance/scan_recognition_linker')
];
const mojibake = new RegExp([
  '\\u00e1\\u00ba',
  '\\u00e1\\u00bb',
  'v\\u0102',
  '\\u00c4\\u2018',
  '\\u00c6\\u00b0',
  '\\u00e2\\u20ac\\u201c',
  '\\u00e2\\u2020\\u2019',
  '\\ufffd'
].join('|'), 'u');
let textFilesChecked = 0;
for (const directory of textRoots) {
  if (!fs.existsSync(directory)) continue;
  for (const relative of fs.readdirSync(directory, {recursive: true})) {
    const file = path.join(directory, String(relative));
    if (!fs.statSync(file).isFile() || !/\.(?:md|csv|json|html|css|js|cjs|feature)$/.test(file)) continue;
    const buffer = fs.readFileSync(file);
    if (buffer[0] === 0xef && buffer[1] === 0xbb && buffer[2] === 0xbf) fail(`${file}: UTF-8 BOM`);
    const text = buffer.toString('utf8');
    if (text.includes('\r')) fail(`${file}: không dùng LF thuần`);
    if (mojibake.test(text)) fail(`${file}: có marker mojibake`);
    textFilesChecked += 1;
  }
}

if (errors.length) {
  process.stderr.write(`${JSON.stringify({status: 'FAILED', errors}, null, 2)}\n`);
  process.exit(1);
}

process.stdout.write(`${JSON.stringify({
  status: 'PASSED',
  manifests: Object.keys(screens).length,
  exact_states_per_manifest: canonicalStates.length,
  png: pngCount,
  visual_trace_rows: expectedPng + expectedNotApplicable,
  text_files_checked: textFilesChecked,
  decision_neutral_evidence: [
    'F-029/READ_ONLY_COARSE_UNAVAILABLE',
    'F-030/READ_ONLY_COARSE_PLAY_AVAILABILITY',
    'F-030/CONFIRMATION_NOT_APPLICABLE'
  ],
  human_visual_approval: 'PENDING'
}, null, 2)}\n`);

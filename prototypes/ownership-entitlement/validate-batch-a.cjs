const fs = require('node:fs');
const path = require('node:path');
const { TextDecoder } = require('node:util');

const repo = path.resolve(__dirname, '../..');
const evidenceRoot = path.join(repo, 'design/screens/ownership-entitlement');
const schemaFile = path.join(repo, '.agents/skills/active-playbook-screen-design/screen-manifest.schema.json');
const screens = ['F-018', 'F-019', 'F-020', 'F-021', 'F-022', 'F-023', 'F-025', 'F-045'];
const states = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT',
];
const viewports = ['390x844', '360x800', '430x932', '1024x1366'];
const textTargets = [
  path.join(repo, 'docs/requirements/02_ownership_entitlement/screens'),
  path.join(repo, 'docs/requirements/02_ownership_entitlement/Visual_Batch_A_State_Matrix.csv'),
  path.join(repo, 'docs/design/galleries/OWNERSHIP_ENTITLEMENT_SCREEN_GALLERY.md'),
  path.join(repo, 'docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_REVIEW.md'),
  path.join(repo, 'docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_ACCESSIBILITY.md'),
  path.join(repo, 'docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_REVIEW_CHECKLIST.csv'),
  path.join(repo, 'prototypes/ownership-entitlement/lib/main.dart'),
  path.join(repo, 'prototypes/ownership-entitlement/test/render_batch_a_test.dart'),
  path.join(repo, 'prototypes/ownership-entitlement/pubspec.yaml'),
  path.join(repo, 'prototypes/ownership-entitlement/render-batch-a.cjs'),
  path.join(repo, 'prototypes/ownership-entitlement/audit-visual-layout.cjs'),
  path.join(repo, 'prototypes/ownership-entitlement/sync-batch-a-evidence.cjs'),
  evidenceRoot,
];
const mojibake = /Ä‘|Æ°|áº|á»|â€|â€“|â†’|�/;
const forbiddenCopy = /\b(section|state|actor|fixture|token|screen id|backend|frontend|api|payload|telemetry|session|recovery|fallback|challenge|factor|registry|policy|scope|role)\b|\b(?:BR|ODG?|API|EVT)-[A-Z0-9-]+/i;

function walkFiles(target) {
  if (!fs.existsSync(target)) return [];
  const stat = fs.statSync(target);
  if (stat.isFile()) return [target];
  return fs.readdirSync(target, { withFileTypes: true }).flatMap(entry => walkFiles(path.join(target, entry.name)));
}

function readStrictUtf8(file) {
  const bytes = fs.readFileSync(file);
  if (bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf) throw new Error(`UTF-8 BOM không được phép: ${file}`);
  const text = new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  const mojibakeMatch = text.match(mojibake);
  if (mojibakeMatch) throw new Error(`Phát hiện dấu hiệu mojibake ${JSON.stringify(mojibakeMatch[0])} (U+${mojibakeMatch[0].codePointAt(0).toString(16).toUpperCase()}): ${file}`);
  if (text.includes('\r\n')) throw new Error(`Line ending không phải LF: ${file}`);
  return text;
}

function parseCsv(text) {
  const rows = [];
  let row = [], field = '', quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') { field += '"'; i += 1; }
      else if (char === '"') quoted = false;
      else field += char;
    } else if (char === '"') quoted = true;
    else if (char === ',') { row.push(field); field = ''; }
    else if (char === '\n') { row.push(field.replace(/\r$/, '')); rows.push(row); row = []; field = ''; }
    else field += char;
  }
  if (field.length || row.length) { row.push(field); rows.push(row); }
  return rows.filter(candidate => candidate.some(value => value !== ''));
}

function pngSize(file) {
  const buffer = fs.readFileSync(file);
  if (buffer.toString('ascii', 1, 4) !== 'PNG') throw new Error(`Không phải PNG: ${file}`);
  return [buffer.readUInt32BE(16), buffer.readUInt32BE(20)];
}

function luminance(hex) {
  const rgb = hex.match(/[0-9a-f]{2}/gi).map(value => parseInt(value, 16) / 255).map(value => value <= 0.03928 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4);
  return 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
}

function contrast(foreground, background) {
  const values = [luminance(foreground), luminance(background)].sort((a, b) => b - a);
  return (values[0] + 0.05) / (values[1] + 0.05);
}

function validateUserCopySource(source) {
  const visibleIndicators = /\b(?:Text|semanticLabel|tooltip|label|title|body|eyebrow|lead|primary|secondary|assurance|panelTitle|panelBody)\b/;
  source.split('\n').forEach((line, index) => {
    if (visibleIndicators.test(line) && forbiddenCopy.test(line)) {
      throw new Error(`Copy gate thất bại tại main.dart:${index + 1}: ${line.trim()}`);
    }
  });
}

function schemaValidator(rootSchema) {
  function resolve(ref) {
    if (!ref.startsWith('#/')) throw new Error(`Chỉ hỗ trợ local JSON Schema ref: ${ref}`);
    return ref.slice(2).split('/').reduce((value, part) => value[part.replace(/~1/g, '/').replace(/~0/g, '~')], rootSchema);
  }
  function typeMatches(value, expected) {
    if (expected === 'null') return value === null;
    if (expected === 'array') return Array.isArray(value);
    if (expected === 'object') return value !== null && typeof value === 'object' && !Array.isArray(value);
    if (expected === 'integer') return Number.isInteger(value);
    return typeof value === expected;
  }
  function check(schema, value, location, errors) {
    if (schema.$ref) return check(resolve(schema.$ref), value, location, errors);
    if (schema.allOf) for (const item of schema.allOf) check(item, value, location, errors);
    if (schema.anyOf) {
      const valid = schema.anyOf.some(item => { const probe = []; check(item, value, location, probe); return probe.length === 0; });
      if (!valid) errors.push(`${location}: không khớp anyOf`);
    }
    if (schema.not) {
      const probe = []; check(schema.not, value, location, probe);
      if (probe.length === 0) errors.push(`${location}: khớp schema bị cấm bởi not`);
    }
    if (schema.if) {
      const probe = []; check(schema.if, value, location, probe);
      if (probe.length === 0 && schema.then) check(schema.then, value, location, errors);
      if (probe.length !== 0 && schema.else) check(schema.else, value, location, errors);
    }
    if (schema.type) {
      const types = Array.isArray(schema.type) ? schema.type : [schema.type];
      if (!types.some(type => typeMatches(value, type))) { errors.push(`${location}: sai type, cần ${types.join('|')}`); return; }
    }
    if (schema.const !== undefined && JSON.stringify(value) !== JSON.stringify(schema.const)) errors.push(`${location}: không khớp const`);
    if (schema.enum && !schema.enum.some(item => JSON.stringify(item) === JSON.stringify(value))) errors.push(`${location}: giá trị không thuộc enum`);
    if (typeof value === 'string') {
      if (schema.minLength !== undefined && value.length < schema.minLength) errors.push(`${location}: chuỗi quá ngắn`);
      if (schema.pattern && !(new RegExp(schema.pattern).test(value))) errors.push(`${location}: không khớp pattern`);
      if (schema.format === 'date-time' && Number.isNaN(Date.parse(value))) errors.push(`${location}: date-time không hợp lệ`);
    }
    if (Array.isArray(value)) {
      if (schema.minItems !== undefined && value.length < schema.minItems) errors.push(`${location}: thiếu items`);
      if (schema.maxItems !== undefined && value.length > schema.maxItems) errors.push(`${location}: thừa items`);
      if (schema.uniqueItems && new Set(value.map(item => JSON.stringify(item))).size !== value.length) errors.push(`${location}: items không unique`);
      if (schema.items) value.forEach((item, index) => check(schema.items, item, `${location}[${index}]`, errors));
    }
    if (value !== null && typeof value === 'object' && !Array.isArray(value)) {
      for (const required of schema.required || []) if (!(required in value)) errors.push(`${location}: thiếu property ${required}`);
      for (const [key, propertyValue] of Object.entries(value)) {
        if (schema.properties?.[key]) check(schema.properties[key], propertyValue, `${location}.${key}`, errors);
        else if (schema.additionalProperties === false) errors.push(`${location}: property không được phép ${key}`);
        else if (schema.additionalProperties && typeof schema.additionalProperties === 'object') check(schema.additionalProperties, propertyValue, `${location}.${key}`, errors);
      }
    }
  }
  return value => { const errors = []; check(rootSchema, value, '$', errors); return errors; };
}

function main() {
  if (fs.existsSync(path.join(__dirname, 'index.html'))) throw new Error('Static HTML không được phép trong deliverable đã sửa đổi này.');
  for (const target of textTargets) {
    for (const file of walkFiles(target).filter(item => /\.(?:md|csv|json|dart|yaml|cjs)$/.test(item) && !item.includes(`${path.sep}build${path.sep}`))) readStrictUtf8(file);
  }

  const source = readStrictUtf8(path.join(__dirname, 'lib/main.dart'));
  validateUserCopySource(source);
  const scenarioBlock = source.slice(source.indexOf('const batchAScenarios'), source.indexOf('const surfaceSpecs'));
  const scenarioCount = (scenarioBlock.match(/^\s+RenderScenario\(/gm) || []).length;

  const validateManifest = schemaValidator(JSON.parse(readStrictUtf8(schemaFile)));
  let renderedStates = 0;
  let blockedStates = 0;
  let pngFiles = 0;

  for (const screenId of screens) {
    const directory = path.join(evidenceRoot, screenId);
    const manifestFile = path.join(directory, 'screen-manifest.json');
    const manifest = JSON.parse(readStrictUtf8(manifestFile));
    const manifestErrors = validateManifest(manifest);
    if (manifestErrors.length) throw new Error(`${screenId} manifest không hợp lệ:\n${manifestErrors.join('\n')}`);
    if (manifest.human_visual_approval.status !== 'PENDING' || manifest.human_visual_approval.reviewer !== null) throw new Error(`${screenId}: human approval phải PENDING/UNASSIGNED.`);
    if (Object.keys(manifest.states).join('|') !== states.join('|')) throw new Error(`${screenId}: state inventory/order không đúng.`);
    const requirement = readStrictUtf8(path.join(repo, manifest.source.requirement_file));

    for (const stateId of states) {
      const state = manifest.states[stateId];
      const actual = fs.readdirSync(directory).filter(name => name.startsWith(`${screenId}__${stateId}__`) && name.endsWith('.png'));
      if (state.delivery_status === 'REVIEW_PENDING') {
        renderedStates += 1;
        if (actual.length !== viewports.length || state.render_files.length !== viewports.length) throw new Error(`${screenId}/${stateId}: phải có đúng 4 PNG.`);
        for (const viewport of viewports) {
          const relative = `design/screens/ownership-entitlement/${screenId}/${screenId}__${stateId}__${viewport}__v1.png`;
          const file = path.join(repo, relative);
          const expected = viewport.split('x').map(Number);
          const actualSize = pngSize(file);
          if (expected[0] !== actualSize[0] || expected[1] !== actualSize[1]) throw new Error(`${relative}: kích thước ${actualSize.join('x')} không khớp ${viewport}.`);
          if (!state.render_files.includes(relative)) throw new Error(`${screenId}/${stateId}: manifest thiếu ${relative}.`);
          if (!requirement.includes(relative)) throw new Error(`${screenId}/${stateId}: requirement thiếu link ${relative}.`);
          pngFiles += 1;
        }
      } else {
        if (actual.length) throw new Error(`${screenId}/${stateId}: state không render nhưng có PNG.`);
        if (state.delivery_status === 'RENDER_BLOCKED') blockedStates += 1;
        if (state.applicability === 'NOT APPLICABLE' && state.delivery_status !== 'NOT_APPLICABLE') throw new Error(`${screenId}/${stateId}: NOT APPLICABLE không khớp delivery.`);
      }
    }
  }

  const unexpectedScreenDirs = fs.readdirSync(evidenceRoot, { withFileTypes: true }).filter(entry => entry.isDirectory() && !screens.includes(entry.name));
  if (unexpectedScreenDirs.length) throw new Error(`Có screen directory ngoài scope: ${unexpectedScreenDirs.map(item => item.name).join(', ')}`);
  if (scenarioCount !== renderedStates) throw new Error(`Flutter source có ${scenarioCount} scenarios nhưng manifest có ${renderedStates} rendered states.`);
  if (pngFiles !== renderedStates * viewports.length) throw new Error(`Evidence count không đúng: ${renderedStates} states, ${pngFiles} PNG.`);
  if (blockedStates !== 0) throw new Error(`Visual P0 còn ${blockedStates} state RENDER_BLOCKED.`);

  const matrix = parseCsv(readStrictUtf8(path.join(repo, 'docs/requirements/02_ownership_entitlement/Visual_Batch_A_State_Matrix.csv')));
  if (matrix.length !== 121) throw new Error(`State Matrix phải có header + 120 rows; nhận ${matrix.length}.`);
  for (const screenId of screens) {
    const rows = matrix.slice(1).filter(row => row[0] === screenId);
    if (rows.length !== 15 || rows.map(row => row[3]).join('|') !== states.join('|')) throw new Error(`${screenId}: State Matrix không đủ/đúng thứ tự 15 states.`);
  }

  const ratios = {
    inkOnWhite: contrast('081A36', 'FFFFFF'),
    softOnWhite: contrast('52637B', 'FFFFFF'),
    whiteOnNavy: contrast('FFFFFF', '01235E'),
    eyebrowOnWhite: contrast('007D79', 'FFFFFF'),
  };
  for (const [name, ratio] of Object.entries(ratios)) if (ratio < 4.5) throw new Error(`Contrast ${name} chỉ đạt ${ratio.toFixed(2)}:1.`);

  process.stdout.write(`${JSON.stringify({ manifests: screens.length, stateRows: 120, renderedStates, blockedStates, pngFiles, renderMethod: 'FLUTTER_GOLDEN', staticHtml: 'ABSENT', copyGate: 'PASSED', utf8Gate: 'PASSED', contrastGate: Object.fromEntries(Object.entries(ratios).map(([key, value]) => [key, Number(value.toFixed(2))])), humanVisualApproval: 'PENDING' }, null, 2)}\n`);
}

try { main(); } catch (error) { process.stderr.write(`${error.stack || error.message}\n`); process.exitCode = 1; }

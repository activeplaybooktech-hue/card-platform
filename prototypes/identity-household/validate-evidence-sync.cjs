const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const screenRoot = path.join(root, 'design', 'screens', 'identity-household');
const requiredStates = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE',
  'PERMISSION_REQUIRED', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT',
];
const errors = [];

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let index = 0; index < text.length; index += 1) {
    const char = text[index];
    if (quoted) {
      if (char === '"' && text[index + 1] === '"') {
        field += '"';
        index += 1;
      } else if (char === '"') quoted = false;
      else field += char;
    } else if (char === '"') quoted = true;
    else if (char === ',') {
      row.push(field);
      field = '';
    } else if (char === '\n') {
      row.push(field.replace(/\r$/, ''));
      if (row.some((value) => value !== '')) rows.push(row);
      row = [];
      field = '';
    } else field += char;
  }
  if (field || row.length) {
    row.push(field.replace(/\r$/, ''));
    rows.push(row);
  }
  return rows;
}

function table(relativePath) {
  const rows = parseCsv(fs.readFileSync(path.join(root, relativePath), 'utf8'));
  const header = rows.shift();
  return rows.map((values) => Object.fromEntries(header.map((key, index) => [key, values[index] ?? ''])));
}

function check(condition, message) {
  if (!condition) errors.push(message);
}

const gallery = fs.readFileSync(
  path.join(root, 'docs', 'design', 'galleries', 'IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md'),
  'utf8',
);
const traces = table('docs/traceability/Screen_Visual_Traceability.csv');
const backlog = table('docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv');
const checklist = table('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW_CHECKLIST.csv');
const crosswalk = table('ux/Screen_Catalogue_Crosswalk.csv');
const traceKey = new Map(traces.map((row) => [`${row.screen_id}:${row.state_id}`, row]));

let manifestCount = 0;
let pngCount = 0;
let listedCount = 0;
let applicableCount = 0;
let renderedStateCount = 0;

for (const directory of fs.readdirSync(screenRoot).sort()) {
  if (!/^F-\d{3}$/.test(directory)) continue;
  const directoryPath = path.join(screenRoot, directory);
  const manifestPath = path.join(directoryPath, 'screen-manifest.json');
  if (!fs.existsSync(manifestPath)) continue;
  manifestCount += 1;
  let manifest;
  try {
    manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  } catch (error) {
    errors.push(`${directory}: invalid manifest JSON: ${error.message}`);
    continue;
  }
  check(manifest.screen_id === directory, `${directory}: manifest screen_id mismatch`);
  check(manifest.screen_id_authority === 'CANONICAL_APPROVED', `${directory}: screen authority is not canonical`);
  check(fs.existsSync(path.join(root, manifest.source.requirement_file)), `${directory}: requirement file is missing`);
  check(gallery.includes(`| ${directory} |`), `${directory}: gallery inventory row is missing`);
  check(backlog.filter((row) => row.screen_id === directory).length === 1, `${directory}: backlog row count is not one`);
  check(checklist.filter((row) => row.screen_id === directory).length === 1, `${directory}: checklist row count is not one`);
  check(
    crosswalk.some((row) => String(row.canonical_screen_ids).split(';').includes(directory)),
    `${directory}: crosswalk canonical row is missing`,
  );
  check(Object.keys(manifest.states).length === requiredStates.length, `${directory}: state count is not 15`);
  for (const stateId of requiredStates) {
    const state = manifest.states[stateId];
    if (!state) {
      errors.push(`${directory}: missing state ${stateId}`);
      continue;
    }
    const applicable = String(state.applicability).replace(/_/g, ' ').toUpperCase() === 'APPLICABLE';
    if (applicable) applicableCount += 1;
    if ((state.render_files || []).length > 0) renderedStateCount += 1;
    const trace = traceKey.get(`${directory}:${stateId}`);
    check(Boolean(trace), `${directory}/${stateId}: trace row is missing`);
    const renderFiles = (state.render_files || []).map((file) => file.replace(/\\/g, '/')).sort();
    listedCount += renderFiles.length;
    for (const file of renderFiles) {
      check(fs.existsSync(path.join(root, file)), `${directory}/${stateId}: listed PNG is missing: ${file}`);
    }
    if (trace) {
      const tracedFiles = trace.screenshot_file.endsWith('.png')
        ? trace.screenshot_file.split(';').map((file) => file.replace(/\\/g, '/')).sort()
        : [];
      check(JSON.stringify(tracedFiles) === JSON.stringify(renderFiles), `${directory}/${stateId}: trace PNG set differs from manifest`);
      check(trace.state_applicability === (applicable ? 'APPLICABLE' : 'NOT APPLICABLE'), `${directory}/${stateId}: trace applicability mismatch`);
      check(trace.human_reviewer === '[PENDING HUMAN REVIEW]', `${directory}/${stateId}: trace human status is not pending`);
    }
  }
  const actualPngs = fs.readdirSync(directoryPath).filter((file) => file.endsWith('.png')).sort();
  pngCount += actualPngs.length;
  const manifestPngs = Object.values(manifest.states)
    .flatMap((state) => state.render_files || [])
    .map((file) => path.basename(file))
    .sort();
  check(JSON.stringify(actualPngs) === JSON.stringify(manifestPngs), `${directory}: filesystem PNG set differs from manifest`);
  if (manifest.human_visual_approval.status === 'APPROVED') {
    check(Boolean(manifest.human_visual_approval.reviewer), `${directory}: approved without a human reviewer`);
    check((manifest.human_visual_approval.evidence || []).length > 0, `${directory}: approved without review evidence`);
  } else {
    check(manifest.human_visual_approval.status === 'PENDING', `${directory}: human approval must remain PENDING`);
  }
}

const scopedScreenIds = new Set(
  fs.readdirSync(screenRoot).filter((directory) => fs.existsSync(path.join(screenRoot, directory, 'screen-manifest.json'))),
);
const scopedTraceCount = traces.filter((row) => scopedScreenIds.has(row.screen_id)).length;
check(
  scopedTraceCount === manifestCount * requiredStates.length,
  `scoped trace row count ${scopedTraceCount} does not equal ${manifestCount * requiredStates.length}`,
);
check(pngCount === listedCount, `PNG total ${pngCount} differs from manifest total ${listedCount}`);
check(gallery.includes(`${pngCount} PNG`), `gallery does not report ${pngCount} PNG`);

if (errors.length) {
  console.error(`Evidence validation failed with ${errors.length} error(s):`);
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}

console.log(JSON.stringify({
  status: 'PASS',
  manifests: manifestCount,
  states: manifestCount * requiredStates.length,
  applicableStates: applicableCount,
  renderedStates: renderedStateCount,
  pngFiles: pngCount,
  humanVisualApproval: 'PENDING',
}, null, 2));

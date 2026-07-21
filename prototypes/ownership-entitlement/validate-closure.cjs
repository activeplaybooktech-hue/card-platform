const fs = require('node:fs');
const path = require('node:path');
const { TextDecoder } = require('node:util');

const root = path.resolve(__dirname, '..', '..');
const reqDir = path.join(root, 'docs', 'requirements', '02_ownership_entitlement');
const traceFile = path.join(root, 'docs', 'traceability', 'Ownership_Entitlement_Traceability.csv');
const acceptanceDir = path.join(root, 'tests', 'acceptance', '02_ownership_entitlement');
const eventDir = path.join(root, 'contracts', 'schemas', 'events', 'ownership-entitlement', '1.2');
const openapiFile = path.join(root, 'contracts', 'openapi', 'ownership-entitlement-1.2.yaml');
const evidenceRoot = path.join(root, 'design', 'screens', 'ownership-entitlement');

function fail(message) { throw new Error(message); }
function assert(condition, message) { if (!condition) fail(message); }

function readUtf8(filename) {
  const bytes = fs.readFileSync(filename);
  assert(!(bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf), `UTF-8 BOM không được phép: ${filename}`);
  const text = new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  assert(!text.includes('\r\n'), `Line ending phải là LF: ${filename}`);
  const bad = text.match(/Ä‘|Æ°|áº|á»|â€|â€“|â†’|�/);
  const containsIntentionalDetectionRegex = /validate-(?:batch-a|closure)\.cjs$/.test(filename);
  assert(!bad || containsIntentionalDetectionRegex, `Mojibake ${JSON.stringify(bad?.[0])}: ${filename}`);
  return text;
}

function walk(target) {
  if (!fs.existsSync(target)) return [];
  const stat = fs.statSync(target);
  if (stat.isFile()) return [target];
  return fs.readdirSync(target, { withFileTypes: true }).flatMap((entry) => walk(path.join(target, entry.name)));
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') { field += '"'; i += 1; }
      else if (ch === '"') quoted = false;
      else field += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === ',') { row.push(field); field = ''; }
    else if (ch === '\n') { row.push(field.replace(/\r$/, '')); if (row.some((value) => value !== '')) rows.push(row); row = []; field = ''; }
    else field += ch;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  const headers = rows.shift();
  assert(headers?.length, 'CSV thiếu header.');
  for (const values of rows) assert(values.length === headers.length, `CSV row có ${values.length}/${headers.length} cột.`);
  return rows.map((values) => Object.fromEntries(headers.map((header, index) => [header, values[index] ?? ''])));
}

function csv(name) { return parseCsv(readUtf8(path.join(reqDir, name))); }

function validateGherkin(filename) {
  const text = readUtf8(filename);
  const lines = text.split('\n');
  assert(lines.filter((line) => /^Feature:\s+/.test(line)).length === 1, `${filename}: cần đúng một Feature.`);
  let pendingTags = [];
  let scenario = null;
  const scenarios = [];
  function closeScenario() {
    if (!scenario) return;
    assert(scenario.steps.some((step) => step === 'Given'), `${filename}: ${scenario.name} thiếu Given.`);
    assert(scenario.steps.some((step) => step === 'When'), `${filename}: ${scenario.name} thiếu When.`);
    assert(scenario.steps.some((step) => step === 'Then'), `${filename}: ${scenario.name} thiếu Then.`);
    scenarios.push(scenario);
    scenario = null;
  }
  for (const [index, raw] of lines.entries()) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    if (line.startsWith('@')) { pendingTags = line.split(/\s+/).filter((tag) => tag.startsWith('@')); continue; }
    const scenarioMatch = line.match(/^Scenario(?: Outline)?:\s+(.+)$/);
    if (scenarioMatch) {
      closeScenario();
      scenario = { name: scenarioMatch[1], tags: [...pendingTags], steps: [], line: index + 1 };
      pendingTags = [];
      continue;
    }
    const stepMatch = line.match(/^(Given|When|Then|And|But)\s+.+$/);
    if (stepMatch) {
      assert(scenario, `${filename}:${index + 1}: step nằm ngoài Scenario.`);
      scenario.steps.push(stepMatch[1]);
      continue;
    }
    assert(/^(Feature|Rule|Background|Examples):/.test(line), `${filename}:${index + 1}: cú pháp Gherkin không nhận diện: ${line}`);
  }
  closeScenario();
  assert(scenarios.length > 0, `${filename}: không có Scenario.`);
  return scenarios;
}

function main() {
  const textTargets = [reqDir, path.dirname(traceFile), acceptanceDir, openapiFile, eventDir,
    path.join(root, 'docs', 'decisions', 'OWNERSHIP_ENTITLEMENT_P0_PROVISIONAL_DECISIONS_2026-07-21.md'),
    path.join(root, 'docs', 'adr', 'ADR-002-ownership-entitlement-domain-boundary.md'),
    path.join(root, 'docs', 'reviews', 'OWNERSHIP_ENTITLEMENT_CLOSURE_REVIEW_2026-07-21.md'),
    path.join(root, 'docs', 'reviews', 'OWNERSHIP_ENTITLEMENT_REMEDIATION_STATUS.md'),
    path.join(root, 'prototypes', 'ownership-entitlement')];
  for (const target of textTargets) {
    for (const file of walk(target).filter((item) => /\.(?:md|csv|json|yaml|feature|cjs|dart)$/.test(item) && !item.includes(`${path.sep}build${path.sep}`))) readUtf8(file);
  }

  const decisions = csv('Owner_Decision_Gaps.csv');
  assert(decisions.length === 34, `Owner Decision phải có 34 rows; nhận ${decisions.length}.`);
  assert(new Set(decisions.map((row) => row.decision_id)).size === decisions.length, 'Owner Decision ID bị trùng.');
  const approvedDecisions = decisions.filter((row) => /^APPROVED_PRODUCT_OWNER_/.test(row.status));
  const provisionalDecisions = decisions.filter((row) => row.status === 'PROVISIONAL_PRODUCT_OWNER_SIGNED_2026-07-21');
  const openDecisions = decisions.filter((row) => !/^APPROVED_PRODUCT_OWNER_|^PROVISIONAL_PRODUCT_OWNER_SIGNED_/.test(row.status));
  assert(approvedDecisions.length === 25 && provisionalDecisions.length === 9 && openDecisions.length === 0,
    `Owner Decision expected 25 approved + 9 provisional + 0 open; nhận ${approvedDecisions.length}+${provisionalDecisions.length}+${openDecisions.length}.`);

  const frs = readUtf8(path.join(reqDir, 'Ownership_Entitlement_FRS.md'));
  for (const metadata of [
    '- Status: `APPROVED`', '- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`',
    '- Approved by: `Product Owner`', '- Security reviewer: —', '- BA reviewer: —', '- Approval date: —',
  ]) assert(frs.includes(metadata), `FRS thiếu approval metadata: ${metadata}`);

  const useCaseDir = path.join(reqDir, 'use-cases');
  const useCases = fs.readdirSync(useCaseDir).filter((name) => /^UC-ENT-001__OE-SF-\d{3}_.+\.md$/.test(name)).sort();
  assert(useCases.length === 10, `Use Case coverage cần 10 files; nhận ${useCases.length}.`);
  const expectedSubflows = Array.from({ length: 10 }, (_, index) => `OE-SF-${String(index + 1).padStart(3, '0')}`);
  for (const subflow of expectedSubflows) {
    const file = useCases.find((name) => name.includes(subflow));
    assert(file, `Thiếu use case ${subflow}.`);
    const text = readUtf8(path.join(useCaseDir, file));
    assert(/Status:? `APPROVED`/.test(text) && /[Bb]aseline:? `OWNERSHIP-ENTITLEMENT-1\.0`/.test(text), `${file}: chưa đồng bộ approved baseline 1.0.`);
    for (const section of ['Business Rules', 'Authorization', 'Idempotency', 'Concurrency', 'API mapping', 'Event mapping', 'Error mapping', 'Recovery', 'Gherkin scenarios', 'Traceability', 'Definition of Ready', 'Definition of Done']) {
      assert(text.includes(section), `${file}: thiếu phần ${section}.`);
    }
  }

  const rules = csv('Business_Rules.csv');
  assert(rules.length === 127, `Business Rules phải có 127 rows; nhận ${rules.length}.`);
  assert(new Set(rules.map((row) => row.rule_id)).size === rules.length, 'Business Rule ID bị trùng.');
  for (const row of rules) {
    assert(/^BR-[A-Z]+-\d{3}$/.test(row.rule_id), `Business Rule ID không hợp lệ: ${row.rule_id}`);
    for (const field of ['group', 'title', 'statement', 'rationale', 'severity', 'source', 'status', 'phase']) assert(row[field], `${row.rule_id}: thiếu ${field}.`);
    assert(!/DRAFT|BLOCKED|OPEN|MISSING/.test(row.status), `${row.rule_id}: status chưa đóng ${row.status}.`);
  }

  const events = csv('Event_Matrix.csv');
  const eventNames = new Set(events.map((row) => row.event_name));
  const transitions = csv('State_Transitions.csv');
  assert(transitions.length === 111, `State transitions phải có 111 rows; nhận ${transitions.length}.`);
  const transitionKeys = transitions.map((row) => `${row.state_machine}|${row.from_state}|${row.trigger}|${row.to_state}`);
  assert(new Set(transitionKeys).size === transitionKeys.length, 'State transition tuple bị trùng.');
  for (const row of transitions) {
    const key = `${row.state_machine}/${row.from_state}/${row.trigger}`;
    for (const field of ['to_state', 'authorized_actor', 'guard_condition', 'side_effects', 'event', 'idempotency', 'invalid_transition_behavior', 'status', 'phase']) assert(row[field], `${key}: thiếu ${field}.`);
    assert(row.audit_required === 'YES', `${key}: mutation thiếu mandatory audit.`);
    assert(/^[A-Z][A-Z0-9_]*$/.test(row.from_state) && /^[A-Z][A-Z0-9_]*$/.test(row.to_state), `${key}: state token không hợp lệ.`);
    assert(eventNames.has(row.event), `${key}: event không có schema-matrix mapping: ${row.event}`);
    assert(!/DRAFT|BLOCKED|OPEN|MISSING/.test(row.status), `${key}: status chưa đóng ${row.status}.`);
    assert(/\b(?:4\d\d|5\d\d)\b/.test(row.invalid_transition_behavior), `${key}: invalid transition thiếu recovery error/status.`);
  }
  const terminalStates = {
    OWNERSHIP_RIGHT: new Set(['RETIRED', 'REVOKED']), PACK_INSTANCE: new Set(['RETIRED']),
    HOUSEHOLD_ACCESS_GRANT: new Set(['EXPIRED', 'REVOKED']), SUBSCRIPTION: new Set(['EXPIRED', 'TERMINATED']),
    OFFLINE_LICENSE: new Set(['EXPIRED', 'REPLACED', 'REVOKED']), OWNERSHIP_TRANSFER: new Set(['CANCELLED', 'COMPLETED', 'EXPIRED', 'REJECTED']),
    GIFT_CLAIM: new Set(['CLAIMED', 'DISPUTED', 'EXPIRED', 'REVOKED']), MANDATORY_REMEDY_ADJUSTMENT: new Set(['REJECTED', 'REVERSED']),
    RECALL: new Set(['RETIRED', 'SUPERSEDED']), SUPPORT_ADJUSTMENT: new Set(['APPLIED', 'CANCELLED', 'EXPIRED', 'REJECTED']),
  };
  for (const machine of new Set(transitions.map((row) => row.state_machine))) {
    const machineRows = transitions.filter((row) => row.state_machine === machine);
    const fromStates = new Set(machineRows.map((row) => row.from_state));
    const deadEnds = [...new Set(machineRows.map((row) => row.to_state))].filter((state) => !fromStates.has(state));
    assert(deadEnds.every((state) => terminalStates[machine]?.has(state)), `${machine}: dead-end không khai báo terminal: ${deadEnds.join(',')}`);
  }

  const errors = csv('Error_Catalogue.csv');
  assert(errors.length === 67, `Error Catalogue phải có 67 rows; nhận ${errors.length}.`);
  assert(new Set(errors.map((row) => row.error_code)).size === errors.length, 'Error code bị trùng.');
  for (const row of errors) {
    for (const field of ['domain', 'http_status_proposed', 'title', 'trigger_condition', 'user_message_vi', 'operator_or_system_action', 'retryable', 'audit_required', 'privacy_note', 'status', 'phase']) assert(row[field], `${row.error_code}: thiếu recovery field ${field}.`);
    assert(/^[A-Z][A-Z0-9_]+$/.test(row.error_code), `Error code không hợp lệ: ${row.error_code}`);
    assert(/^[245]\d\d$/.test(row.http_status_proposed), `${row.error_code}: HTTP/outcome status không hợp lệ.`);
    assert(['YES', 'NO'].includes(row.retryable), `${row.error_code}: retryable không deterministic.`);
    assert(row.audit_required === 'YES', `${row.error_code}: audit_required phải YES.`);
    assert(!/DRAFT|BLOCKED|OPEN|MISSING/.test(row.status), `${row.error_code}: status chưa đóng ${row.status}.`);
  }

  const apiRows = csv('API_Gap_Matrix.csv');
  assert(apiRows.length === 30 && apiRows.every((row) => row.status === 'CANDIDATE_CONTRACT_1_2'), 'API matrix chưa đủ 30 candidate rows hoặc còn gap status.');
  const openapi = JSON.parse(readUtf8(openapiFile));
  assert(openapi.openapi === '3.1.1' && openapi.info.version === '1.2.0-rc.1', 'OpenAPI candidate version không đúng.');
  const operations = Object.entries(openapi.paths).flatMap(([route, methods]) => Object.entries(methods).map(([method, operation]) => ({ route, method, operation })));
  assert(operations.length === 50, `OpenAPI phải có 50 operations; nhận ${operations.length}.`);
  const mappedCapabilities = new Set(operations.map(({ operation }) => operation['x-capability-id']));
  assert(apiRows.every((row) => mappedCapabilities.has(row.api_capability_id)), 'Có API capability chưa map vào OpenAPI operation.');
  for (const { route, method, operation } of operations.filter((item) => item.method !== 'get')) {
    const refs = operation.parameters.map((parameter) => parameter.$ref || '');
    assert(refs.includes('#/components/parameters/CorrelationId') && refs.includes('#/components/parameters/IdempotencyKey'), `${method.toUpperCase()} ${route}: thiếu correlation/idempotency.`);
  }
  assert(!Object.values(openapi.components.schemas).some((schema) => schema.properties?.account_id), 'OpenAPI request schema còn account_id property.');
  assert(!operations.some(({ operation }) => operation.parameters.some((parameter) => parameter.name === 'account_id')), 'OpenAPI operation còn account_id parameter.');
  assert(!Object.keys(openapi.paths).some((route) => /refund/i.test(route)), 'OpenAPI candidate chứa voluntary refund path.');

  assert(events.length === 31 && events.every((row) => row.schema_status === 'CANDIDATE_SCHEMA_1_2'), 'Event matrix chưa đủ 31 candidate schemas.');
  const manifest = JSON.parse(readUtf8(path.join(eventDir, 'manifest.json')));
  assert(manifest.events.length === 31, 'Event manifest phải có 31 entries.');
  for (const row of events) {
    const schemaFile = path.join(eventDir, `${row.event_name}.payload.schema.json`);
    assert(fs.existsSync(schemaFile), `Thiếu event schema ${row.event_name}.`);
    const schema = JSON.parse(readUtf8(schemaFile));
    assert(schema.type === 'object' && schema.additionalProperties === false && schema.required.length > 0, `${row.event_name}: schema không đóng/thiếu required.`);
  }

  const featureFiles = walk(acceptanceDir).filter((file) => file.endsWith('.feature')).sort();
  const scenarios = featureFiles.flatMap((file) => validateGherkin(file).map((scenario) => ({ ...scenario, file })));
  assert(scenarios.length === 56, `Gherkin phải có 56 scenarios; nhận ${scenarios.length}.`);
  const functional = scenarios.filter((scenario) => !scenario.file.includes(`${path.sep}ui${path.sep}`));
  for (const subflow of expectedSubflows) {
    const related = functional.filter((scenario) => scenario.tags.includes(`@${subflow}`));
    assert(related.length >= 4, `${subflow}: cần ít nhất 4 functional scenarios.`);
    for (const category of ['@happy', '@alternative', '@negative', '@security']) assert(related.some((scenario) => scenario.tags.includes(category)), `${subflow}: thiếu ${category} scenario.`);
  }

  const screenIds = ['F-018', 'F-019', 'F-020', 'F-021', 'F-022', 'F-023', 'F-025', 'F-045'];
  let stateRows = 0;
  let renderedStates = 0;
  let blockedStates = 0;
  let pngFiles = 0;
  for (const screenId of screenIds) {
    const manifestFile = path.join(evidenceRoot, screenId, 'screen-manifest.json');
    const screen = JSON.parse(readUtf8(manifestFile));
    assert(screen.human_visual_approval.status === 'PENDING' && screen.human_visual_approval.reviewer === null, `${screenId}: human gate không PENDING/unassigned.`);
    const states = Object.entries(screen.states);
    assert(states.length === 15, `${screenId}: thiếu 15 states.`);
    stateRows += states.length;
    for (const [stateId, state] of states) {
      if (state.delivery_status === 'RENDER_BLOCKED') blockedStates += 1;
      if (state.delivery_status === 'REVIEW_PENDING') {
        renderedStates += 1;
        assert(state.render_files.length === 4, `${screenId}/${stateId}: cần 4 PNG.`);
        for (const relative of state.render_files) { assert(fs.existsSync(path.join(root, relative)), `Thiếu ${relative}.`); pngFiles += 1; }
      }
    }
  }
  assert(stateRows === 120 && renderedStates === 59 && blockedStates === 0 && pngFiles === 236,
    `Visual expected 120 rows/59 rendered/0 blocked/236 PNG; nhận ${stateRows}/${renderedStates}/${blockedStates}/${pngFiles}.`);

  const trace = parseCsv(readUtf8(traceFile));
  assert(trace.length === 13 && new Set(trace.map((row) => row.trace_id)).size === 13, 'Traceability phải có 13 unique rows.');
  for (const subflow of expectedSubflows) assert(trace.some((row) => row.subflow_id === subflow), `Traceability thiếu ${subflow}.`);
  for (const row of trace) {
    assert(fs.existsSync(path.join(root, row.requirement_file)), `${row.trace_id}: requirement file không tồn tại.`);
    assert(fs.existsSync(path.join(root, row.gherkin_status)), `${row.trace_id}: Gherkin file không tồn tại.`);
    assert(row.implementation_status === 'READY_FOR_IMPLEMENTATION;PRODUCTION_RUNTIME_NOT_PRESENT', `${row.trace_id}: implementation status không rõ boundary.`);
    assert(row.coverage_status === 'REQUIREMENT_CONTRACT_ACCEPTANCE_COVERED', `${row.trace_id}: coverage chưa complete.`);
    assert(!/BLOCKED|MISSING|NOT_AUTHORIZED|PLANNED_PHASE|DRAFT/.test(row.visual_status + row.implementation_status + row.coverage_status), `${row.trace_id}: còn closure token.`);
  }

  const moduleText = walk(reqDir).filter((file) => /\.(?:md|csv)$/.test(file)).map((file) => readUtf8(file)).join('\n');
  assert(!/\[OWNER DECISION REQUIRED\]|BLOCKED_OWNER_DECISION|OPEN_OWNER_DECISION|PLANNED_PHASE_6|MISSING_SCHEMA|MISSING_BLOCKED|RENDER_BLOCKED/.test(moduleText), 'Module còn active owner-decision/gap/render blocker marker.');

  const summary = {
    blocker: 0, majorUnresolved: 0,
    ownerDecisions: { approved: approvedDecisions.length, provisionalSigned: provisionalDecisions.length, openP0: 0 },
    useCaseCoverage: `${useCases.length}/10`, businessRuleIds: `${rules.length}/${rules.length}`,
    stateTransitions: { rows: transitions.length, invalidOrDeadEnd: 0 },
    errorRecovery: `${errors.length}/${errors.length}`,
    apiCapabilities: `${apiRows.length}/${apiRows.length}`, openapiOperations: operations.length,
    eventSchemas: `${events.length}/${events.length}`,
    gherkin: { scenarios: scenarios.length, subflowsWithHappyAlternativeNegativeSecurity: '10/10', syntax: 'VALID' },
    visualP0: { screens: screenIds.length, stateRows, renderedStates, blockedStates, pngFiles, humanVisualReview: 'PENDING_EXPLICIT_GATE' },
    traceability: `${trace.length}/${trace.length}`,
    runtimeBoundary: 'READY_FOR_IMPLEMENTATION;PRODUCTION_RUNTIME_NOT_PRESENT',
  };
  process.stdout.write(`${JSON.stringify(summary, null, 2)}\n`);
}

try { main(); } catch (error) { process.stderr.write(`${error.stack || error.message}\n`); process.exitCode = 1; }

const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const screenRoot = path.join(root, 'design', 'screens', 'identity-household');
const stateOrder = [
  'DEFAULT',
  'LOADING',
  'EMPTY',
  'SUCCESS',
  'ERROR_RECOVERABLE',
  'ERROR_BLOCKING',
  'OFFLINE',
  'PERMISSION_REQUIRED',
  'PERMISSION_DENIED',
  'SESSION_EXPIRED',
  'READ_ONLY',
  'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION',
  'REDUCED_MOTION',
  'LARGE_TEXT',
];

const taskByScreen = new Map();
for (const id of ['F-001', 'F-003', 'F-004', 'F-005', 'F-006', 'F-043', 'F-051', 'F-053']) {
  taskByScreen.set(id, 'TASK-IH-MOB-001');
}
for (const id of ['F-007', 'F-008', 'F-009', 'F-010', 'F-037', 'F-038', 'F-039', 'F-040', 'F-054']) {
  taskByScreen.set(id, 'TASK-IH-MOB-002');
}
for (const id of ['F-041', 'F-042', 'F-044', 'F-055']) {
  taskByScreen.set(id, 'TASK-IH-MOB-003');
}

function parseCsv(text) {
  text = text.replace(/^\uFEFF/u, '').replace(/^"\uFEFF/u, '"');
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
      } else if (char === '"') {
        quoted = false;
      } else {
        field += char;
      }
    } else if (char === '"') {
      quoted = true;
    } else if (char === ',') {
      row.push(field);
      field = '';
    } else if (char === '\n') {
      row.push(field.replace(/\r$/, ''));
      if (row.some((value) => value !== '')) rows.push(row);
      row = [];
      field = '';
    } else {
      field += char;
    }
  }
  if (field !== '' || row.length > 0) {
    row.push(field.replace(/\r$/, ''));
    rows.push(row);
  }
  return rows;
}

function csvText(rows) {
  return `${rows
    .map((row) => row.map((value) => `"${String(value ?? '').replace(/"/g, '""')}"`).join(','))
    .join('\n')}\n`;
}

function readTable(relativePath) {
  const absolutePath = path.join(root, relativePath);
  const rows = parseCsv(fs.readFileSync(absolutePath, 'utf8'));
  const header = rows.shift();
  return {
    absolutePath,
    header,
    records: rows.map((values) => Object.fromEntries(header.map((key, index) => [key, values[index] ?? '']))),
  };
}

function writeTable(table) {
  const rows = [table.header, ...table.records.map((record) => table.header.map((key) => record[key] ?? ''))];
  fs.writeFileSync(table.absolutePath, csvText(rows), 'utf8');
}

function normalizedApplicability(value) {
  return String(value).replace(/_/g, ' ').toUpperCase();
}

function manifestEntries() {
  return fs
    .readdirSync(screenRoot)
    .filter((directory) => /^F-\d{3}$/.test(directory))
    .sort((left, right) => Number(left.slice(2)) - Number(right.slice(2)))
    .map((directory) => {
      const manifestPath = path.join(screenRoot, directory, 'screen-manifest.json');
      if (!fs.existsSync(manifestPath)) return null;
      const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
      return { directory, manifestPath, manifest };
    })
    .filter(Boolean);
}

const entries = manifestEntries();
const byScreen = new Map(entries.map((entry) => [entry.manifest.screen_id, entry]));
const renderedFileCount = entries.reduce(
  (total, entry) =>
    total +
    Object.values(entry.manifest.states).reduce(
      (screenTotal, state) => screenTotal + (state.render_files?.length || 0),
      0,
    ),
  0,
);
const renderedStateCount = entries.reduce(
  (total, entry) =>
    total +
    Object.values(entry.manifest.states).filter(
      (state) => (state.render_files?.length || 0) > 0,
    ).length,
  0,
);
const rendererPendingScreens = entries
  .filter((entry) =>
    Object.values(entry.manifest.states).some(
      (state) =>
        normalizedApplicability(state.applicability) === 'APPLICABLE' &&
        (state.render_files?.length || 0) === 0,
    ),
  )
  .map((entry) => entry.manifest.screen_id);
const visualCoverageSummary =
  `${renderedFileCount} PNG across ${renderedStateCount} rendered states; ` +
  `${rendererPendingScreens.join('/')} renderer pending; ` +
  'human visual approval PENDING';

for (const entry of entries) {
  const { manifest, manifestPath } = entry;
  const task = taskByScreen.get(manifest.screen_id);
  if (!task) throw new Error(`No implementation task mapping for ${manifest.screen_id}`);
  for (const stateId of stateOrder) {
    const state = manifest.states[stateId];
    if (!state) throw new Error(`${manifest.screen_id} is missing ${stateId}`);
    state.codex_task_refs = [task];
  }
  if (Array.isArray(manifest.traceability)) {
    for (const trace of manifest.traceability) {
      const state = manifest.states[trace.state_id];
      if (!state) continue;
      const applicable = normalizedApplicability(state.applicability) === 'APPLICABLE';
      trace.prototype_source = applicable
        ? state.prototype_refs?.[0] || '[NOT STARTED: DEDICATED RENDERER REQUIRED]'
        : '[NOT APPLICABLE]';
      trace.screenshot = applicable
        ? state.render_files?.join(';') || '[NOT STARTED: DEDICATED RENDERER REQUIRED]'
        : '[NOT APPLICABLE]';
      trace.codex_task = task;
      trace.status = applicable ? (state.render_files?.length ? 'READY_FOR_REVIEW' : 'NOT_STARTED') : 'NOT_APPLICABLE';
    }
  }
  fs.writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
}

const traceTable = readTable('docs/traceability/Screen_Visual_Traceability.csv');
for (const record of traceTable.records) {
  if (record.screen_id === 'CHILD-EDIT-ARCHIVE-ID-REQUIRED') record.screen_id = 'F-054';
  const entry = byScreen.get(record.screen_id);
  if (!entry) {
    if (record.screen_id === 'F-050') {
      record.owner_decisions = 'OD-041..OD-043;OD-065;ODG-009';
      record.blocker = 'OD-041..OD-043 privacy behavior remains open; dedicated renderer and human visual review are not started.';
      record.human_reviewer = '[PENDING HUMAN REVIEW]';
    }
    continue;
  }
  const { manifest } = entry;
  const state = manifest.states[record.state_id];
  if (!state) throw new Error(`Trace row ${record.trace_id} has unknown state ${record.state_id}`);
  const applicable = normalizedApplicability(state.applicability) === 'APPLICABLE';
  record.feature_id = manifest.feature_ids.join(';');
  record.use_case_id = manifest.use_case_ids.join(';');
  record.business_rule_ids = manifest.business_rule_ids.join(';');
  record.screen_name = manifest.name;
  record.state_applicability = applicable ? 'APPLICABLE' : 'NOT APPLICABLE';
  record.state_rationale = state.reason;
  record.requirement_file = manifest.source.requirement_file;
  record.prototype_source = applicable
    ? state.prototype_refs?.join(';') || '[NOT STARTED: DEDICATED RENDERER REQUIRED]'
    : '[NOT APPLICABLE]';
  record.render_method = applicable ? manifest.source.render_method : 'NOT_APPLICABLE';
  record.screenshot_file = applicable
    ? state.render_files?.join(';') || '[NOT STARTED: DEDICATED RENDERER REQUIRED]'
    : '[NOT APPLICABLE]';
  record.gherkin_file = state.acceptance_test_refs?.join(';') || '';
  record.acceptance_test = applicable
    ? `Screen Requirement and Gherkin acceptance for ${manifest.screen_id}/${record.state_id}`
    : `State Matrix reason review for ${manifest.screen_id}/${record.state_id}`;
  record.codex_task = taskByScreen.get(manifest.screen_id);
  record.visual_status = applicable ? (state.render_files?.length ? 'PENDING_HUMAN_REVIEW' : 'NOT_STARTED') : 'NOT_APPLICABLE';
  record.owner_decisions = manifest.owner_decisions.join(';');
  record.blocker = manifest.blockers.join('; ');
  record.human_reviewer = '[PENDING HUMAN REVIEW]';
  record.source_reference = [
    'docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv',
    'ux/Screen_Spec_Catalogue.csv',
    'ux/Screen_Catalogue_Crosswalk.csv',
    'docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md',
    `design/screens/identity-household/${manifest.screen_id}/screen-manifest.json`,
  ].join(';');
}
writeTable(traceTable);

const backlog = readTable('docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv');
for (const record of backlog.records) {
  const entry = byScreen.get(record.screen_id);
  if (!entry) {
    if (record.screen_id === 'F-050') {
      record.blocker = 'OD-041..OD-043 privacy behavior remains open; dedicated renderer and human visual review are not started.';
      record.human_reviewer = '[PENDING HUMAN REVIEW]';
    }
    continue;
  }
  const { manifest } = entry;
  const renderedFiles = Object.values(manifest.states).flatMap((state) => state.render_files || []);
  const renderedStates = Object.values(manifest.states).filter((state) => (state.render_files || []).length > 0).length;
  record.plane = `${manifest.plane} / ${manifest.layer === 'TRUST' ? 'Trust Layer' : manifest.layer}`;
  record.module = manifest.module;
  record.actor = manifest.actor;
  record.feature_id = manifest.feature_ids.join(';');
  record.use_case_id = manifest.use_case_ids.join(';');
  record.priority = 'P0';
  record.required_states = stateOrder
    .map((stateId) => `${stateId}=${normalizedApplicability(manifest.states[stateId].applicability)}`)
    .join(';');
  record.requirement_file = manifest.source.requirement_file;
  record.prototype_source = manifest.source.prototype_source;
  record.render_method = manifest.source.render_method;
  record.render_files = `${renderedFiles.length} PNG across ${renderedStates} rendered states; manifest/filesystem exact-match required`;
  record.logo_variant = manifest.brand_assets.join(';');
  record.token_version = manifest.token_version;
  record.visual_status = manifest.status;
  record.owner_decisions = manifest.owner_decisions.join(';');
  record.blocker = manifest.blockers.join('; ');
  record.codex_task = taskByScreen.get(manifest.screen_id);
  record.human_reviewer = '[PENDING HUMAN REVIEW]';
}
writeTable(backlog);

const checklist = readTable('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW_CHECKLIST.csv');
for (const record of checklist.records) {
  const entry = byScreen.get(record.screen_id);
  if (!entry) continue;
  const { manifest } = entry;
  const allFiles = Object.values(manifest.states).flatMap((state) => state.render_files || []);
  record.scope = manifest.use_case_ids.join(';');
  record.screen_requirement = 'READY';
  record.prototype = allFiles.length > 0 ? 'READY' : 'NOT_STARTED';
  record.manifest = 'READY';
  for (const viewport of ['360x800', '390x844', '430x932', '1024x1366']) {
    const column = viewport === '1024x1366' ? 'tablet_1024x1366' : `mobile_${viewport}`;
    record[column] = allFiles.some((file) => file.includes(`__${viewport}__`)) ? 'READY_FOR_REVIEW' : 'NOT_STARTED';
  }
  record.accessibility_review = manifest.review_evidence.accessibility.status;
  record.trust_review = manifest.review_evidence.trust.status;
  record.child_safety_review = manifest.review_evidence.child_safety.status;
  record.ethical_conversion_review = manifest.review_evidence.ethical_conversion.status;
  record.human_visual_approval = manifest.human_visual_approval.status;
  record.blocker = manifest.blockers.join('; ');
}
writeTable(checklist);

const initialTrace = readTable('docs/traceability/Initial_Traceability_Matrix.csv');
const initialTraceUpdates = {
  'TR-001': {
    tac_nhan_chinh: 'ADULT_PUBLIC;ADULT_AUTHENTICATED',
    role_va_quyen: 'ADULT_PUBLIC:challenge/recovery purpose-bound;ADULT_AUTHENTICATED:own identity/factor/session commands;all resource guards deny-by-default',
    screen: 'F-001;F-003;F-004;F-005;F-006;F-043;F-051;F-053',
    may_trang_thai: 'AUTH_SESSION;RECOVERY',
    muc_bao_phu_api: 'RELEASED_1_1',
    api_hien_co_hoac_khoang_trong: 'OpenAPI 1.1 publishes me, challenge/verify, step-up, recovery, factor and session commands; application code pending',
    schema: 'platform-api-1.1.yaml components; identity/factor/recovery/session event schemas',
    event: 'IdentityAccountChanged;AuthenticationFactorChanged;RecoveryChanged;SessionRevoked',
    de_bai_codex_du_kien: 'TASK-IH-BE-001;TASK-IH-API-001;TASK-IH-DB-001;TASK-IH-EVT-001;TASK-IH-MOB-001',
    trang_thai_trace: 'CONTRACT_DATA_RELEASED_CODE_PENDING',
    khoang_trong: 'Application implementation, runtime DB/RLS tests and human visual approval pending',
    bao_phu_trang_thai_visual: '120 state rows inventoried across 8 canonical screens; rendered evidence recorded in Screen Visual Traceability',
    trang_thai_visual: 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING',
    nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
    khoang_trong_visual: 'F-053 renderer/PNG and human visual approval pending; unrelated OD-043/070 still govern F-051 details',
  },
  'TR-002': {
    tac_nhan_chinh: 'R-OWNER;R-COADMIN;R-CAREGIVER;INVITED_ADULT',
    role_va_quyen: 'Canonical IH_HOUSEHOLD/IH_INVITE/IH_MEMBER/IH_OWNER_TRANSFER/IH_CHILD commands; exact ALLOW/LIMITED/DENY guards in command matrix',
    screen: 'F-007;F-008;F-009;F-010;F-037;F-038;F-039;F-040;F-054',
    may_trang_thai: 'HOUSEHOLD_INVITE;MEMBERSHIP;OWNER_TRANSFER;CHILD_PROFILE',
    muc_bao_phu_api: 'RELEASED_1_1',
    api_hien_co_hoac_khoang_trong: 'OpenAPI 1.1 publishes Household, invite, membership, ownership-transfer and child-profile commands; application code pending',
    schema: 'platform-api-1.1.yaml components; migration 004 logical model and constraints',
    event: 'HouseholdChanged;HouseholdInviteChanged;MembershipChanged;ChildProfileChanged',
    de_bai_codex_du_kien: 'TASK-IH-BE-002..004;TASK-IH-API-002;TASK-IH-DB-002;TASK-IH-EVT-002;TASK-IH-MOB-002',
    trang_thai_trace: 'CONTRACT_DATA_RELEASED_CODE_PENDING',
    khoang_trong: 'Application implementation, runtime DB/RLS tests and human visual approval pending',
    bao_phu_trang_thai_visual: '135 state rows inventoried across 9 canonical screens; rendered evidence recorded in Screen Visual Traceability',
    trang_thai_visual: 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING',
    nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
    khoang_trong_visual: 'F-054 has 52 Flutter candidates; canonical production route, OD-036/041 expansion and human visual approval remain pending',
  },
  'TR-022': {
    tac_nhan_chinh: 'R-SECURITY;R-PLATFORM',
    role_va_quyen: 'Code-native policy and command matrix; R-AGENT denied approvals/publish/grants; break-glass dual-control scoped to command/resource/ticket for at most 30 minutes',
    screen: 'F-004;F-041;F-042;F-043;F-044;F-053',
    may_trang_thai: 'AUTH_SESSION;RECOVERY;DEVICE;ADULT_SESSION;BREAK_GLASS',
    muc_bao_phu_api: 'RELEASED_1_1_DEPENDENCY',
    api_hien_co_hoac_khoang_trong: 'OpenAPI 1.1 publishes effective permissions and break-glass request boundary; no operator UI approved in this slice',
    schema: 'platform-api-1.1.yaml authorization components; domain-event-envelope.schema.json; Identity/Household event schemas',
    event: 'Identity/Household audit plus nine published committed-change events; no unapproved access-review event invented',
    de_bai_codex_du_kien: 'TASK-IH-SEC-001;TASK-IH-TEST-004;TASK-IH-OPS-001 discovery only',
    trang_thai_trace: 'DEPENDENCY_APPROVED_CODE_PENDING',
    khoang_trong: 'Runtime policy enforcement, DB/RLS execution and unrelated security/operator use cases remain pending',
    bao_phu_trang_thai_visual: 'Identity/Household family surfaces inventoried; no operator UI approved in baseline 1.1',
    trang_thai_visual: 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING',
    nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
    khoang_trong_visual: 'Human visual approval pending; future operator UI requires a separate approved use case and canonical O-* Screen Requirement',
  },
  'TR-025': {
    tac_nhan_chinh: 'ADULT_AUTHENTICATED',
    role_va_quyen: 'Own-account IH_DEVICE/IH_SESSION commands; Household role does not broaden scope; support/security denied direct access',
    screen: 'F-041;F-042;F-044;F-055',
    may_trang_thai: 'DEVICE;ADULT_SESSION',
    muc_bao_phu_api: 'RELEASED_1_1',
    api_hien_co_hoac_khoang_trong: 'OpenAPI 1.1 publishes device/session list, register and revoke commands with authorization-version guards',
    schema: 'platform-api-1.1.yaml DeviceResponse/SessionResponse; migration 004 device/session model',
    event: 'DeviceTrustChanged;SessionRevoked',
    quyet_dinh_chu_so_huu: 'OD-002;OD-003;ODG-007;ODG-009;ODG-013;ODG-015',
    de_bai_codex_du_kien: 'TASK-IH-BE-005;TASK-IH-API-003;TASK-IH-DB-003;TASK-IH-EVT-003;TASK-IH-MOB-003',
    trang_thai_trace: 'CONTRACT_DATA_RELEASED_CODE_PENDING',
    khoang_trong: 'Application implementation, runtime revocation/offline/RLS tests and human visual approval pending; OD-016 only affects offline grace details',
    bao_phu_trang_thai_visual: '60 state rows inventoried; F-041/F-042/F-044 have 160 PNG; F-055 renderer pending',
    trang_thai_visual: 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING',
    nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
    khoang_trong_visual: 'F-055 renderer/PNG and human visual approval pending; OD-068/069 govern alert-specific F-044 details',
  },
};
for (const record of initialTrace.records) {
  const update = initialTraceUpdates[record.ma_trace];
  if (!update) continue;
  Object.assign(record, update);
  record.tep_trace_visual = 'docs/traceability/Screen_Visual_Traceability.csv';
}
for (const record of initialTrace.records) {
  record.quyet_dinh_chu_so_huu = String(record.quyet_dinh_chu_so_huu || '').replace(
    '[OWNER DECISION REQUIRED] ODG-007',
    'ODG-007 DEFERRED',
  );
  if (record.ma_trace === 'TR-014') {
    record.khoang_trong_visual = 'F-050 is canonical; prototype/PNG and human visual review remain pending under OD-041..043.';
  }
  if (record.ma_trace === 'TR-028') {
    record.khoang_trong = 'DEFERRED_BY_ODG_007; actor/permission/action/state/event/owner remain outside baseline 1.1';
    record.khoang_trong_visual = 'OD-068/069 and risk taxonomy/action/operator screens remain open; F-044 human visual review is pending; canonical ID is resolved.';
  }
}
writeTable(initialTrace);

const coverage = readTable('docs/requirements/00_programme/Requirement_Coverage_Matrix.csv');
const coverageUpdates = {
  'COV-001': ['REQUIREMENT_APPROVED', '', 'Baseline Identity/Household 1.1 approved; contract/data released; code and human visual review pending.'],
  'COV-014': ['REQUIREMENT_APPROVED', 'OD-041..OD-043', 'Identity authentication/security decisions are approved; unrelated privacy decisions remain separate.'],
  'COV-015': ['REQUIREMENT_APPROVED', '', 'Caregiver, Owner/Co-admin and ownership-transfer rules are approved.'],
  'COV-016': ['REQUIREMENT_APPROVED', 'OD-016;OD-068;OD-069', 'FAM-003 is P0 with approved device/session contract; unrelated offline/alert details remain separate.'],
  'COV-033': ['REQUIREMENT_APPROVED', '', 'UC-FAM-001 requirement and baseline 1.1 decisions are approved.'],
  'COV-034': ['REQUIREMENT_APPROVED', '', 'UC-FAM-002 requirement and baseline 1.1 decisions are approved.'],
  'COV-050': ['COVERED', 'OD-041..OD-043;OD-062..OD-064;OD-068..OD-070', 'UC-SEC-001 Identity/Household dependency is approved; unrelated privacy/incident/observability decisions remain separate.'],
  'COV-055': ['REQUIREMENT_APPROVED', 'OD-016;OD-068;OD-069', 'FAM-003 is approved P0; OpenAPI, event and state contracts are released.'],
  'COV-060': ['REQUIREMENT_APPROVED', '', 'Requirement and acceptance feature approved; application code remains pending.'],
  'COV-061': ['REQUIREMENT_APPROVED', '', 'Requirement and acceptance feature approved; application code remains pending.'],
  'COV-081': ['REQUIREMENT_APPROVED', 'OD-068..OD-070', 'UC-SEC-001 requirement and Identity/Household dependency contract approved.'],
  'COV-084': ['REQUIREMENT_APPROVED', '', 'UC-FAM-003 accepted at P0 by ODG-007/015; application code remains pending.'],
  'COV-098': ['DIRECT', '', 'UC-FAM-003 is approved P0 and maps directly to the device/session journey.'],
  'COV-099': ['DIRECT', '', 'Mapped to approved UC-FAM-001, UC-FAM-003 and UC-SEC-001 baseline.'],
  'COV-100': ['DIRECT', '', 'Mapped directly to approved UC-FAM-003 and UC-SEC-001 device/session revocation commands.'],
  'COV-157': ['COVERED', '', 'F-* and O-* are canonical; FA-*/OP-* are legacy aliases resolved by the Screen Catalogue Crosswalk.'],
};
for (const record of coverage.records) {
  const update = coverageUpdates[record.ma_bao_phu];
  if (!update) continue;
  [record.trang_thai_bao_phu, record.ma_gap, record.ghi_chu] = update;
  record.trang_thai_visual = 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING';
  record.khoang_trong_visual = visualCoverageSummary;
}
for (const record of coverage.records) {
  record.ma_gap = String(record.ma_gap || '').replace('[OWNER DECISION REQUIRED] ODG-007', 'ODG-007 DEFERRED');
}
for (const record of coverage.records) {
  const screenIds = String(record.ma_man_hinh_visual || '').split(';').filter(Boolean);
  if (!screenIds.some((screenId) => byScreen.has(screenId))) continue;
  record.bao_phu_trang_thai_visual = 'EVALUATED_15_STATES';
  record.tep_trace_visual = 'docs/traceability/Screen_Visual_Traceability.csv';
  record.trang_thai_visual = 'EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING';
  record.khoang_trong_visual = visualCoverageSummary;
}
for (const record of coverage.records) {
  if (!String(record.ma_man_hinh_visual || '').split(';').includes('F-050')) continue;
  record.trang_thai_visual = 'NOT_STARTED_HUMAN_REVIEW_PENDING';
  record.khoang_trong_visual = 'F-050 is canonical; dedicated renderer/PNG and human visual review remain pending under separate privacy decisions.';
}
writeTable(coverage);

const scopedTraceRows = traceTable.records.filter((record) => byScreen.has(record.screen_id)).length;
console.log(`Synchronized ${entries.length} manifests, ${scopedTraceRows} scoped trace rows; preserved ${traceTable.records.length - scopedTraceRows} out-of-scope trace rows.`);

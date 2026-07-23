const fs = require("node:fs");
const path = require("node:path");
const crypto = require("node:crypto");

const root = path.resolve(__dirname, "..", "..", "..");
const req = path.join(root, "docs", "requirements", "04_offline_content_licensing");
const failures = [];
const checks = [];

function check(condition, id, detail) {
  if (!condition) failures.push(`${id}: ${detail}`);
  else checks.push(id);
}

function text(relative) {
  return fs.readFileSync(path.join(root, relative), "utf8").replace(/^\uFEFF/u, "");
}

function parseCsv(source) {
  const rows = [];
  let row = [];
  let field = "";
  let quoted = false;
  for (let index = 0; index < source.length; index += 1) {
    const character = source[index];
    if (quoted) {
      if (character === '"') {
        if (source[index + 1] === '"') {
          field += '"';
          index += 1;
        } else quoted = false;
      } else field += character;
    } else if (character === '"') quoted = true;
    else if (character === ",") {
      row.push(field);
      field = "";
    } else if (character === "\n") {
      row.push(field.replace(/\r$/u, ""));
      if (row.some(value => value.length)) rows.push(row);
      row = [];
      field = "";
    } else field += character;
  }
  if (field.length || row.length) {
    row.push(field.replace(/\r$/u, ""));
    rows.push(row);
  }
  const [header, ...body] = rows;
  return body.map((values, rowIndex) => {
    const record = {};
    header.forEach((name, index) => { record[name] = values[index] ?? ""; });
    record.__row = rowIndex + 2;
    return record;
  });
}

function csv(relative) {
  return parseCsv(text(relative));
}

function unique(values) {
  return new Set(values).size === values.length;
}

function validateJsonSchema(document, schemaRoot) {
  const resolveRef = reference => {
    if (!reference.startsWith("#/")) throw new Error(`Unsupported external schema reference: ${reference}`);
    return reference.slice(2).split("/").reduce((value, segment) => value[segment.replace(/~1/gu, "/").replace(/~0/gu, "~")], schemaRoot);
  };
  const validate = (value, schema, location = "$") => {
    if (schema === true) return [];
    if (schema === false) return [`${location}: false schema`];
    if (schema.$ref) return validate(value, resolveRef(schema.$ref), location);
    const errors = [];
    const actualType = value === null ? "null" : Array.isArray(value) ? "array" : typeof value;
    const allowedTypes = schema.type === undefined ? null : Array.isArray(schema.type) ? schema.type : [schema.type];
    if (allowedTypes && !allowedTypes.includes(actualType)) {
      return [`${location}: expected ${allowedTypes.join("|")}, got ${actualType}`];
    }
    if (Object.hasOwn(schema, "const") && JSON.stringify(value) !== JSON.stringify(schema.const)) {
      errors.push(`${location}: does not equal const`);
    }
    if (schema.enum && !schema.enum.some(candidate => JSON.stringify(candidate) === JSON.stringify(value))) {
      errors.push(`${location}: is not in enum`);
    }
    if (schema.not && validate(value, schema.not, location).length === 0) errors.push(`${location}: matches forbidden schema`);
    if (schema.anyOf && !schema.anyOf.some(candidate => validate(value, candidate, location).length === 0)) {
      errors.push(`${location}: does not match anyOf`);
    }
    if (schema.allOf) {
      for (const candidate of schema.allOf) errors.push(...validate(value, candidate, location));
    }
    if (schema.if) {
      const branch = validate(value, schema.if, location).length === 0 ? schema.then : schema.else;
      if (branch) errors.push(...validate(value, branch, location));
    }
    if (actualType === "object") {
      for (const required of schema.required || []) {
        if (!Object.hasOwn(value, required)) errors.push(`${location}: missing required property ${required}`);
      }
      for (const [key, child] of Object.entries(schema.properties || {})) {
        if (Object.hasOwn(value, key)) errors.push(...validate(value[key], child, `${location}.${key}`));
      }
      if (schema.additionalProperties === false) {
        const allowed = new Set(Object.keys(schema.properties || {}));
        for (const key of Object.keys(value)) if (!allowed.has(key)) errors.push(`${location}: additional property ${key}`);
      }
    }
    if (actualType === "array") {
      if (schema.minItems !== undefined && value.length < schema.minItems) errors.push(`${location}: fewer than ${schema.minItems} items`);
      if (schema.maxItems !== undefined && value.length > schema.maxItems) errors.push(`${location}: more than ${schema.maxItems} items`);
      if (schema.uniqueItems && new Set(value.map(item => JSON.stringify(item))).size !== value.length) errors.push(`${location}: duplicate items`);
      if (schema.items) value.forEach((item, index) => errors.push(...validate(item, schema.items, `${location}[${index}]`)));
      if (schema.contains && !value.some((item, index) => validate(item, schema.contains, `${location}[${index}]`).length === 0)) {
        errors.push(`${location}: contains condition not met`);
      }
    }
    if (actualType === "string") {
      if (schema.minLength !== undefined && value.length < schema.minLength) errors.push(`${location}: shorter than ${schema.minLength}`);
      if (schema.pattern && !new RegExp(schema.pattern, "u").test(value)) errors.push(`${location}: pattern mismatch`);
      if (schema.format === "date-time" && Number.isNaN(Date.parse(value))) errors.push(`${location}: invalid date-time`);
    }
    return errors;
  };
  return validate(document, schemaRoot);
}

const decisions = csv("docs/requirements/04_offline_content_licensing/P0_Decision_Status.csv");
const p0Decisions = decisions.filter(row => row.priority === "P0");
check(p0Decisions.length === 24, "DECISION-P0-COUNT", `expected 24 P0 decisions, got ${p0Decisions.length}`);
check(p0Decisions.every(row => /^(?:CLOSED_|PROVISIONAL_PRODUCT_OWNER_SIGNED)/u.test(row.status)),
  "DECISION-P0-CLOSED", "every P0 decision must be CLOSED or PROVISIONAL_PRODUCT_OWNER_SIGNED");
check(p0Decisions.every(row => row.authority && row.effective_baseline === "OFFLINE-CONTENT-LICENSING-1.0"),
  "DECISION-P0-AUTHORITY", "every P0 decision needs signed authority and baseline");

const rules = csv("docs/requirements/04_offline_content_licensing/Business_Rules.csv");
const ruleIds = rules.map(row => row.rule_id);
check(rules.length > 0 && rules.every(row => /^BR-[A-Z]+-[0-9]{3}$/u.test(row.rule_id)),
  "BR-ID-100", "all business rules must have a canonical ID");
check(unique(ruleIds), "BR-ID-UNIQUE", "business-rule IDs must be unique");
check(rules.every(row => row.statement && row.rationale && row.severity && row.source),
  "BR-CONTENT-100", "every rule needs statement, rationale, severity and source");
check(rules.every(row => !/DRAFT|OWNER_DECISION_REQUIRED|PROPOSED_DELTA/u.test(row.status)),
  "BR-STATUS-P0", "no P0 rule may remain draft or owner-decision-required");

const coverage = csv("docs/requirements/04_offline_content_licensing/Use_Case_Coverage_Matrix.csv");
check(coverage.length === 210, "REQ-COVERAGE-COUNT", `expected 210 requirement rows, got ${coverage.length}`);
check(coverage.every(row => row.coverage_status === "COVERED"), "REQ-COVERAGE-100", "every requirement must be COVERED");
check(unique(coverage.map(row => row.requirement_id)), "REQ-COVERAGE-UNIQUE", "requirement IDs must be unique");
const requirementNumbers = coverage.map(row => Number(row.requirement_id.replace("OCL-REQ-", ""))).sort((a, b) => a - b);
check(requirementNumbers.every((value, index) => value === index + 1), "REQ-COVERAGE-CONTIGUOUS", "OCL-REQ-001..210 must be contiguous");
const coveredUseCases = new Set(coverage.map(row => row.primary_use_case));
check(Array.from({ length: 12 }, (_, index) => `OCL-SF-${String(index + 1).padStart(3, "0")}`).every(id => coveredUseCases.has(id)),
  "USE-CASE-P0-100", "all twelve P0 subflows must be covered");
const useCaseDirectory = path.join(req, "use-cases");
const useCaseFiles = fs.readdirSync(useCaseDirectory).filter(name => name.endsWith(".md"));
check(useCaseFiles.length === 12, "USE-CASE-FILE-COUNT", `expected 12 use-case files, got ${useCaseFiles.length}`);
check(useCaseFiles.every(name => {
  const source = fs.readFileSync(path.join(useCaseDirectory, name), "utf8");
  return /- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED;/u.test(source) && !/- Status: `DRAFT/u.test(source);
}), "USE-CASE-STATUS-P0", "all use-case files must carry P0 signed/reviewed status");

const transitions = csv("docs/requirements/04_offline_content_licensing/State_Transitions.csv");
const requiredAggregates = [
  "OFFLINE_PACK_RELEASE", "DOWNLOAD_JOB", "INTEGRITY_VERIFICATION", "INSTALLED_PACK_VERSION",
  "INSTALLED_PACK_SLOT", "OFFLINE_LICENSE", "PACK_UPDATE_PLAN", "PACK_ROLLBACK_PLAN",
  "SIGNING_KEY", "INTEGRITY_INCIDENT"
];
const transitionAggregates = new Set(transitions.map(row => row.aggregate));
check(requiredAggregates.every(value => transitionAggregates.has(value)), "STATE-AGGREGATES", "all ten authoritative state machines must exist");
check(transitions.every(row => row.aggregate && row.from_state && row.trigger && row.to_state && row.guard && row.side_effect && row.rule_ids),
  "STATE-ROWS-COMPLETE", "every transition needs states, trigger, guard, effect and rule IDs");
check(transitions.every(row => row.rule_ids.split(";").every(id => ruleIds.includes(id))),
  "STATE-RULE-REFERENCES", "every transition rule reference must resolve");
check(!transitions.some(row => row.aggregate === "DOWNLOAD_JOB" && /COMPLETED/u.test(`${row.from_state}|${row.to_state}`)),
  "STATE-DOWNLOAD-NOT-COMPLETED", "DownloadJob must use DOWNLOADED, not COMPLETED");
check(transitions.some(row => row.aggregate === "DOWNLOAD_JOB" && row.to_state === "DOWNLOADED"),
  "STATE-DOWNLOAD-TERMINAL", "DownloadJob needs a transport-only DOWNLOADED terminal");
check(transitions.some(row => row.aggregate === "DOWNLOAD_JOB" && row.to_state === "WAITING_FOR_PERMISSION"),
  "STATE-PERMISSION-WAIT", "DownloadJob needs explicit permission waiting state");
check(transitions.some(row => row.aggregate === "INSTALLED_PACK_VERSION" && row.trigger === "atomic_commit" && row.guard.includes("atomically")),
  "STATE-ATOMIC-ACTIVATION", "activation must have an atomic commit transition");
check(transitions.some(row => row.aggregate === "INSTALLED_PACK_VERSION" && row.trigger === "recovery_before_commit") &&
      transitions.some(row => row.aggregate === "INSTALLED_PACK_VERSION" && row.trigger === "recovery_after_commit"),
  "STATE-CRASH-RECOVERY", "activation needs before/after commit recovery");
check(transitions.some(row => row.aggregate === "INSTALLED_PACK_VERSION" && row.trigger === "newer_recall_or_revoke_before_commit"),
  "STATE-RECALL-RACE", "new recall/revocation must win before activation commit");

for (const aggregate of requiredAggregates) {
  const rows = transitions.filter(row => row.aggregate === aggregate);
  const starts = rows.filter(row => row.from_state.split("|").includes("NONE")).map(row => row.to_state);
  check(starts.length > 0, `STATE-START-${aggregate}`, `${aggregate} needs a NONE start transition`);
  const reachable = new Set(starts);
  let changed = true;
  while (changed) {
    changed = false;
    for (const row of rows) {
      const from = row.from_state.split("|");
      if (from.some(value => value === "NONE" || reachable.has(value)) && !reachable.has(row.to_state)) {
        reachable.add(row.to_state);
        changed = true;
      }
    }
  }
  const declared = new Set(rows.flatMap(row => [...row.from_state.split("|").filter(value => value !== "NONE"), row.to_state]));
  check([...declared].every(value => reachable.has(value)), `STATE-REACHABLE-${aggregate}`, `${aggregate} contains an unreachable state`);
}

const permission = csv("docs/requirements/04_offline_content_licensing/Permission_Matrix_Delta.csv");
check(permission.every(row => !/OWNER_DECISION_REQUIRED|PROPOSED_DELTA/u.test(row.status)),
  "PERMISSION-DECISIONS", "permission rows may not remain proposed or decision-required");
for (const nonCanonical of ["PACK_OPERATOR", "INDEPENDENT_PACK_APPROVER"]) {
  const row = permission.find(value => value.actor_or_role === nonCanonical);
  const permissionFields = Object.keys(row || {}).filter(key => !["actor_or_role", "notes", "status", "__row"].includes(key));
  check(row && permissionFields.every(key => row[key] === "DENY"), `PERMISSION-${nonCanonical}`, `${nonCanonical} must have no P0 authority`);
}
const agent = permission.find(row => row.actor_or_role === "R-AGENT");
check(agent && ["approve_distribution", "publish_distribution", "revoke_pack", "issue_recall", "rotate_key"].every(key => agent[key] === "DENY"),
  "PERMISSION-AGENT-LEAST", "Agent cannot approve, publish, revoke, recall or rotate keys");
const validatorService = permission.find(row => row.actor_or_role === "PACK_VALIDATION_SERVICE");
check(validatorService && validatorService.validate_pack === "SERVICE" && validatorService.approve_distribution === "DENY",
  "PERMISSION-VALIDATOR-SERVICE", "validation service must be exact-purpose and non-approving");

const errors = csv("docs/requirements/04_offline_content_licensing/Error_Catalogue.csv");
check(unique(errors.map(row => row.error_id)), "ERROR-ID-UNIQUE", "error IDs must be unique");
check(errors.every(row => row.parent_message && row.child_safe_behavior && row.parent_action && row.recovery_path),
  "ERROR-RECOVERY-100", "every error needs parent copy, child-safe behavior, action and recovery");
check(errors.find(row => row.error_id === "DOWNLOAD_CANCELLED")?.retryable === "NO",
  "ERROR-CANCEL-TERMINAL", "cancelled job must not retry in place");
check(errors.find(row => row.error_id === "MANIFEST_SCHEMA_INVALID")?.retryable === "NO",
  "ERROR-SCHEMA-NONRETRY", "schema-invalid manifest must require corrected version, not byte retry");
for (const id of ["SIGNING_KEY_UNKNOWN", "SIGNING_KEY_COMPROMISED", "TRUST_BUNDLE_STALE", "DOWNLOAD_RESUME_IDENTITY_MISMATCH", "DEVICE_CONTENT_RECONCILIATION_FAILED"]) {
  check(errors.some(row => row.error_id === id), `ERROR-${id}`, `${id} must exist`);
}

const data = csv("docs/requirements/04_offline_content_licensing/Data_Impact_Matrix.csv");
for (const concept of [
  "OfflinePackManifest", "DownloadJob", "InstalledPack", "InstalledPackVersion", "OfflineLicense",
  "SessionContentLease", "SigningKeyMetadata", "TrustBundle", "ReleasedLinkerProjectionRef", "MediaAssetBinding"
]) {
  check(data.some(row => row.concept === concept), `DATA-${concept}`, `${concept} must be modeled`);
}
check(data.find(row => row.concept === "OfflineLicense")?.external_relationship.includes("no ChildProfile PII"),
  "DATA-LICENSE-NO-CHILD-PII", "OfflineLicense data model must forbid ChildProfile PII");

const apiGaps = csv("docs/requirements/04_offline_content_licensing/API_Gap_Matrix.csv");
const contractGaps = csv("docs/requirements/04_offline_content_licensing/Contract_Gap_Matrix.csv");
const events = csv("docs/requirements/04_offline_content_licensing/Event_Matrix.csv");
check(apiGaps.length >= 34 && apiGaps.every(row => row.capability_id && row.authorization && row.owner_decisions && row.status),
  "CONTRACT-API-GAPS", "API gap inventory must be explicit, authorized and statused");
check(contractGaps.length >= 10 && contractGaps.every(row => row.status === "ACCEPTED_VERSIONED_CONTRACT_TASK"),
  "CONTRACT-SCHEMA-GAPS", "schema gaps must be accepted versioned contract tasks");
check(unique(events.map(row => row.event_id)) && events.every(row => row.event_type && row.producer && row.consumers && row.ordering && row.idempotency),
  "CONTRACT-EVENTS", "event catalogue needs unique IDs and delivery semantics");
for (const eventType of ["OfflineLicenseReplaced", "OfflineLicenseStateChanged", "PackActivationRecovered", "SigningKeyCompromised", "TrustBundleStateChanged", "DeviceContentReconciliationFailed"]) {
  check(events.some(row => row.event_type === eventType), `EVENT-${eventType}`, `${eventType} must exist`);
}

const boundary = text("docs/requirements/04_offline_content_licensing/Cross_Module_Contract_Boundaries.md");
for (const concept of ["ReleaseManifest", "OfflinePackManifest", "DownloadJob", "InstalledPack", "OfflineLicense", "EffectiveEntitlementDecision"]) {
  check(boundary.includes(`\`${concept}\``), `BOUNDARY-${concept}`, `${concept} must be explicitly distinguished`);
}
check(boundary.includes("never creates `OwnershipRight`") && boundary.includes("never computes or overrides `EffectiveEntitlementDecision`"),
  "BOUNDARY-AUTHORITY", "offline module must neither create ownership nor decide entitlement");
check(boundary.includes("per-asset objects") && boundary.includes("released Linker projection"),
  "BOUNDARY-MEDIA-LINKER", "Media and Linker release bindings must be explicit");

const integrity = text("docs/requirements/04_offline_content_licensing/Integrity_and_Signing_Requirements.md");
check(["Ed25519", "RFC 8785", "SHA-256", "signature value is excluded"].every(value => integrity.includes(value)),
  "INTEGRITY-SIGNING-PROFILE", "algorithm, canonicalization, digest and envelope rules must be explicit");
check(integrity.includes("COMPROMISED") && integrity.includes("VERIFY_ONLY") && integrity.includes("dual control"),
  "INTEGRITY-KEY-WORKFLOW", "rotation and compromise workflow must be explicit");

const nfr = text("docs/requirements/04_offline_content_licensing/NFR_Measurement_Plan.md");
const nfrIds = [...nfr.matchAll(/\|\s*(OCL-NFR-\d{3})\s*\|/gu)].map(match => match[1]);
check(nfrIds.length === 18 && unique(nfrIds), "NFR-COUNT-18", "NFR catalogue must contain 18 unique metrics");
check(!nfr.includes("[OWNER DECISION REQUIRED]"), "NFR-NO-OPEN-P0", "NFR plan must not retain an unresolved P0 owner-decision marker");
check(nfrIds.every(id => {
  const row = nfr.split(/\r?\n/u).find(line => line.includes(`| ${id} |`));
  return /\[(?:MEASUREMENT REQUIRED|PROPOSED PILOT TARGET)\]/u.test(row || "");
}), "NFR-LABELS-100", "every NFR must be labelled measurement-required or proposed-pilot-target");

const p0Trace = csv("docs/traceability/OFFLINE_CONTENT_LICENSING_P0_TRACEABILITY.csv");
check(p0Trace.length === 12 && p0Trace.every(row => row.status === "COMPLETE_P0"),
  "TRACE-P0-100", "all twelve P0 use cases must have COMPLETE_P0 trace rows");
check(p0Trace.every(row => row.business_rules && row.authoritative_state_machine && row.data_concepts &&
  row.api_contracts && row.event_contracts && row.error_contracts && row.acceptance_evidence && row.decision_authority),
  "TRACE-LINKS-100", "every trace row needs rules, states, data, API, event, error, acceptance and decision links");

const featureRoot = path.join(root, "tests", "acceptance", "offline_content_licensing");
const featureFiles = [];
function collectFeatures(directory) {
  for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
    const absolute = path.join(directory, entry.name);
    if (entry.isDirectory()) collectFeatures(absolute);
    else if (entry.name.endsWith(".feature")) featureFiles.push(absolute);
  }
}
collectFeatures(featureRoot);
let scenarioCount = 0;
const acceptanceTags = new Set();
for (const file of featureFiles) {
  const lines = fs.readFileSync(file, "utf8").split(/\r?\n/u);
  check(lines.filter(line => /^\s*Feature:/u.test(line)).length === 1,
    `GHERKIN-FEATURE-${path.basename(file)}`, `${path.basename(file)} must contain exactly one Feature`);
  let current = null;
  let outlineExamples = false;
  const flush = () => {
    if (!current) return;
    check(current.steps.some(step => step === "When"), `GHERKIN-WHEN-${path.basename(file)}-${current.line}`, `${current.name} needs When`);
    check(current.steps.some(step => step === "Then"), `GHERKIN-THEN-${path.basename(file)}-${current.line}`, `${current.name} needs Then`);
    if (current.outline) check(outlineExamples, `GHERKIN-EXAMPLES-${path.basename(file)}-${current.line}`, `${current.name} needs Examples`);
  };
  for (let index = 0; index < lines.length; index += 1) {
    const trimmed = lines[index].trim();
    for (const tag of trimmed.split(/\s+/u).filter(value => /^@OCL-AC-/u.test(value))) {
      check(!acceptanceTags.has(tag), `GHERKIN-TAG-UNIQUE-${tag}`, `${tag} must be unique`);
      acceptanceTags.add(tag);
    }
    const scenario = trimmed.match(/^Scenario( Outline)?:\s*(.+)$/u);
    if (scenario) {
      flush();
      current = { name: scenario[2], line: index + 1, outline: Boolean(scenario[1]), steps: [] };
      outlineExamples = false;
      scenarioCount += 1;
      continue;
    }
    if (current && /^Examples:/u.test(trimmed)) outlineExamples = true;
    const step = trimmed.match(/^(Given|When|Then|And|But)\b/u);
    if (current && step) current.steps.push(step[1]);
  }
  flush();
}
check(featureFiles.length >= 18, "GHERKIN-FILE-COUNT", `expected at least 18 feature files, got ${featureFiles.length}`);
check(scenarioCount >= 100, "GHERKIN-SCENARIO-COUNT", `expected at least 100 scenarios, got ${scenarioCount}`);
for (const tag of [
  "@OCL-AC-KEY-001", "@OCL-AC-KEY-006", "@OCL-AC-LIC-001", "@OCL-AC-LIC-005",
  "@OCL-AC-DL-001", "@OCL-AC-DL-006", "@OCL-AC-ACT-001", "@OCL-AC-ACT-006",
  "@OCL-AC-UI-001", "@OCL-AC-UI-006"
]) {
  check(acceptanceTags.has(tag), `GHERKIN-REQUIRED-${tag}`, `${tag} is required`);
}
check(!featureFiles.some(file => fs.readFileSync(file, "utf8").includes("Download Job becomes COMPLETED")),
  "GHERKIN-DOWNLOAD-STATE", "Gherkin must use DOWNLOADED for transport completion");

const manifestPath = path.join(root, "design", "screens", "offline-content-licensing", "F-026", "screen-manifest.json");
const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
const manifestSchema = JSON.parse(text(".agents/skills/active-playbook-screen-design/screen-manifest.schema.json"));
const manifestSchemaErrors = validateJsonSchema(manifest, manifestSchema);
check(manifestSchemaErrors.length === 0, "VISUAL-MANIFEST-SCHEMA",
  manifestSchemaErrors.length ? manifestSchemaErrors.slice(0, 8).join("; ") : "manifest must validate against the canonical screen schema");
const requiredStates = [
  "DEFAULT", "LOADING", "EMPTY", "SUCCESS", "ERROR_RECOVERABLE", "ERROR_BLOCKING",
  "OFFLINE", "PERMISSION_REQUIRED", "PERMISSION_DENIED", "SESSION_EXPIRED", "READ_ONLY",
  "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION", "REDUCED_MOTION", "LARGE_TEXT"
];
check(manifest.screen_id === "F-026" && manifest.screen_id_authority === "CANONICAL_APPROVED",
  "VISUAL-MANIFEST-ID", "manifest must use canonical F-026");
check(requiredStates.every(state => manifest.states[state]?.applicability === "APPLICABLE"),
  "VISUAL-STATE-15", "all 15 F-026 states must be applicable");
check(manifest.traceability.length === 15 && unique(manifest.traceability.map(row => row.state_id)),
  "VISUAL-TRACE-15", "manifest needs one trace row per state");
let renderCount = 0;
for (const state of requiredStates) {
  const record = manifest.states[state];
  check(record.viewports.length === 4 && record.render_files.length === 4,
    `VISUAL-${state}-FOUR`, `${state} needs four viewport renders`);
  for (const relative of record.render_files) {
    const absolute = path.join(root, relative);
    check(fs.existsSync(absolute), `VISUAL-FILE-${path.basename(relative)}`, `${relative} must exist`);
    if (!fs.existsSync(absolute)) continue;
    const png = fs.readFileSync(absolute);
    const match = path.basename(relative).match(/__(\d+)x(\d+)__v1\.png$/u);
    check(png.subarray(1, 4).toString("ascii") === "PNG" && match &&
      png.readUInt32BE(16) === Number(match[1]) && png.readUInt32BE(20) === Number(match[2]),
      `VISUAL-PNG-${path.basename(relative)}`, `${relative} must be a PNG with declared dimensions`);
    renderCount += 1;
  }
}
check(renderCount === 60, "VISUAL-RENDER-60", `expected 60 valid renders, got ${renderCount}`);
const inventory = csv("design/screens/offline-content-licensing/F-026/F-026_RENDER_INVENTORY.csv");
check(inventory.length === 60 && inventory.every(row => row.status === "VALID"),
  "VISUAL-INVENTORY-60", "render inventory must contain 60 VALID records");
check(inventory.every(row => {
  const absolute = path.join(root, row.file);
  if (!fs.existsSync(absolute)) return false;
  const digest = crypto.createHash("sha256").update(fs.readFileSync(absolute)).digest("hex");
  return digest === row.sha256;
}), "VISUAL-INVENTORY-DIGESTS", "every render inventory SHA-256 must match its PNG");
const screenMapping = csv("docs/requirements/04_offline_content_licensing/P0_Screen_State_Mapping.csv");
check(screenMapping.length === 15 && requiredStates.every(state =>
  screenMapping.some(row => row.screen_id === "F-026" && row.state_id === state && row.render_count === "4")),
  "VISUAL-P0-MAPPING", "P0 screen mapping must cover all 15 states with four renders");
check(Object.values(manifest.review_evidence).every(review => review.status === "PASSED" && review.reviewer?.startsWith("Codex — independent")),
  "VISUAL-TECHNICAL-REVIEWS", "accessibility, trust, child-safety and ethics reviews must pass with truthful reviewer attribution");
check(manifest.human_visual_approval.status === "PENDING" && manifest.human_visual_approval.reviewer === null &&
  manifest.human_visual_approval.approved_baseline_files.length === 0 && manifest.status === "PENDING_HUMAN_REVIEW",
  "VISUAL-HUMAN-GATE", "human visual approval must remain pending until a real reviewer approves");
check(Array.isArray(manifest.blockers) && manifest.blockers.length === 0,
  "VISUAL-TECHNICAL-BLOCKERS", "screen manifest must have zero technical blockers");

const frs = text("docs/requirements/04_offline_content_licensing/Offline_Content_Licensing_FRS.md");
if (manifest.human_visual_approval.status !== "APPROVED") {
  check(!/^- Status: `APPROVED`$/mu.test(frs), "APPROVAL-NO-SELF-APPROVE", "FRS cannot be APPROVED while human visual approval is pending");
}
for (const phrase of [
  "OfflineLicense", "OwnershipRight", "EffectiveEntitlementDecision", "Published Release",
  "Installed Pack", "atomic", "recall", "device clock", "generative AI", "SCREEN_HANDOFF"
]) {
  check(frs.includes(phrase), `FRS-ASSERT-${phrase}`, `FRS must explicitly cover ${phrase}`);
}

if (failures.length) {
  process.stderr.write(`OFFLINE-CONTENT-LICENSING validation FAILED (${failures.length} failures)\n`);
  for (const failure of failures) process.stderr.write(`- ${failure}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write(`OFFLINE-CONTENT-LICENSING validation PASSED\n`);
  process.stdout.write(`Checks: ${checks.length}\n`);
  process.stdout.write(`Business rules: ${rules.length}; requirements covered: ${coverage.length}; use cases: 12\n`);
  process.stdout.write(`State transitions: ${transitions.length}; API gaps: ${apiGaps.length}; events: ${events.length}\n`);
  process.stdout.write(`Gherkin: ${featureFiles.length} files, ${scenarioCount} scenarios; visual evidence: ${renderCount} PNGs\n`);
  process.stdout.write(`Human visual approval: ${manifest.human_visual_approval.status}\n`);
}

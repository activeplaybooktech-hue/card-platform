const fs = require("node:fs");
const path = require("node:path");

const root = process.cwd();
const implementationRoot = path.join(
  root,
  "docs",
  "requirements",
  "04_offline_content_licensing",
  "implementation",
);
const taskCataloguePath = path.join(
  implementationRoot,
  "IMPLEMENTATION_TASK_CATALOGUE.csv",
);
const tracePackPath = path.join(implementationRoot, "TRACE_PACK_CATALOGUE.csv");
const traceabilityPath = path.join(
  root,
  "docs",
  "traceability",
  "OFFLINE_CONTENT_LICENSING_IMPLEMENTATION_TRACEABILITY.csv",
);
const reviewPath = path.join(
  root,
  "docs",
  "reviews",
  "OFFLINE_CONTENT_LICENSING_IMPLEMENTATION_PACKAGE_REVIEW.md",
);

let checks = 0;
const failures = [];

function check(condition, message) {
  checks += 1;
  if (!condition) failures.push(message);
}

function read(relativeOrAbsolute) {
  const target = path.isAbsolute(relativeOrAbsolute)
    ? relativeOrAbsolute
    : path.join(root, relativeOrAbsolute);
  check(fs.existsSync(target), `Missing file: ${path.relative(root, target)}`);
  return fs.existsSync(target) ? fs.readFileSync(target, "utf8") : "";
}

function parseCsv(text, source) {
  const rows = [];
  let row = [];
  let field = "";
  let quoted = false;

  for (let index = 0; index < text.length; index += 1) {
    const character = text[index];
    if (quoted) {
      if (character === '"' && text[index + 1] === '"') {
        field += '"';
        index += 1;
      } else if (character === '"') {
        quoted = false;
      } else {
        field += character;
      }
    } else if (character === '"') {
      quoted = true;
    } else if (character === ",") {
      row.push(field);
      field = "";
    } else if (character === "\n") {
      row.push(field.replace(/\r$/, ""));
      if (row.some((value) => value.length > 0)) rows.push(row);
      row = [];
      field = "";
    } else {
      field += character;
    }
  }

  if (field.length > 0 || row.length > 0) {
    row.push(field.replace(/\r$/, ""));
    rows.push(row);
  }

  check(!quoted, `${source}: unterminated quoted field`);
  check(rows.length >= 2, `${source}: expected header and data`);
  if (rows.length < 2) return [];
  const headers = rows[0];
  const result = rows.slice(1).map((values, rowIndex) => {
    check(
      values.length === headers.length,
      `${source}: row ${rowIndex + 2} has ${values.length} columns; expected ${headers.length}`,
    );
    return Object.fromEntries(headers.map((header, index) => [header, values[index] ?? ""]));
  });
  return result;
}

const expectedTaskIds = [
  "OCL-IMP-CON-01",
  "OCL-IMP-CON-02",
  "OCL-IMP-DAT-01",
  "OCL-IMP-AUTH-01",
  "OCL-IMP-API-01",
  "OCL-IMP-API-02",
  "OCL-IMP-API-03",
  "OCL-IMP-API-04",
  "OCL-IMP-API-05",
  "OCL-IMP-WRK-01",
  "OCL-IMP-WRK-02",
  "OCL-IMP-WEB-01",
  "OCL-IMP-WEB-02",
  "OCL-IMP-FLT-01",
  "OCL-IMP-FLT-02",
  "OCL-IMP-FLT-03",
  "OCL-IMP-FLT-04",
  "OCL-IMP-FLT-05",
  "OCL-IMP-FLT-06",
  "OCL-IMP-FLT-07",
  "OCL-IMP-FLT-08",
  "OCL-IMP-FLT-09",
  "OCL-IMP-FLT-10",
  "OCL-IMP-TST-01",
  "OCL-IMP-TST-02",
  "OCL-IMP-TST-03",
  "OCL-IMP-TST-04",
  "OCL-IMP-OBS-01",
  "OCL-IMP-REL-01",
  "OCL-IMP-TRC-01",
];

const requiredTaskColumns = [
  "task_id",
  "title",
  "workstream",
  "status",
  "capability_id",
  "feature_id",
  "use_case_ids",
  "business_rule_ids",
  "screen_id",
  "state_ids",
  "api_ids",
  "error_ids",
  "event_ids",
  "entity_state_transitions",
  "gherkin_scenarios",
  "screenshot_golden_baseline",
  "security_controls",
  "nfr_measurements",
  "definition_of_ready",
  "definition_of_done",
  "dependencies",
  "change_requests",
  "future_target_paths",
  "notes",
];

const taskRows = parseCsv(read(taskCataloguePath), "IMPLEMENTATION_TASK_CATALOGUE.csv");
check(taskRows.length === 30, `Expected 30 tasks; found ${taskRows.length}`);
const taskIds = taskRows.map((row) => row.task_id);
check(new Set(taskIds).size === taskIds.length, "Task IDs must be unique");

for (const expected of expectedTaskIds) {
  check(taskIds.includes(expected), `Missing task catalogue row: ${expected}`);
}

for (const row of taskRows) {
  for (const column of requiredTaskColumns) {
    check(
      typeof row[column] === "string" && row[column].trim().length > 0,
      `${row.task_id || "UNKNOWN"}: empty required field ${column}`,
    );
  }
  check(row.capability_id === "CAP-08", `${row.task_id}: capability must be CAP-08`);
  check(row.feature_id === "PACK-001", `${row.task_id}: feature must be PACK-001`);
  check(row.use_case_ids.includes("UC-PACK-001"), `${row.task_id}: missing UC-PACK-001`);
  check(!/APPROVED|DONE/.test(row.status), `${row.task_id}: task status cannot self-approve`);
  check(
    row.definition_of_ready.includes("DOR-BASE"),
    `${row.task_id}: DoR must reference DOR-BASE`,
  );
  check(
    row.definition_of_done.includes("DOD-BASE"),
    `${row.task_id}: DoD must reference DOD-BASE`,
  );

  const taskFile = path.join(implementationRoot, "tasks", `${row.task_id}.md`);
  const taskText = read(taskFile);
  for (const marker of [
    "Capability / Feature",
    "Business Rules:",
    "APIs:",
    "Errors:",
    "Events:",
    "Entities/transitions:",
    "Gherkin:",
    "Screenshot/golden:",
    "Security:",
    "NFR:",
    "## Definition of Ready",
    "## Definition of Done",
  ]) {
    check(taskText.includes(marker), `${row.task_id}: missing task marker ${marker}`);
  }
  check(
    taskText.includes("Screen / State:") ||
      (taskText.includes("Screen:") && taskText.includes("States:")),
    `${row.task_id}: missing Screen/State reference`,
  );
}

const tracePackRows = parseCsv(read(tracePackPath), "TRACE_PACK_CATALOGUE.csv");
check(tracePackRows.length === 12, `Expected 12 trace packs; found ${tracePackRows.length}`);
for (let index = 1; index <= 12; index += 1) {
  const id = `TP-${String(index).padStart(2, "0")}`;
  check(tracePackRows.some((row) => row.trace_pack_id === id), `Missing trace pack ${id}`);
}
for (const row of tracePackRows) {
  for (const column of [
    "capability_id",
    "feature_id",
    "use_case_ids",
    "business_rule_ids",
    "screen_id",
    "state_ids",
    "api_ids",
    "error_ids",
    "event_ids",
    "entity_state_transitions",
    "gherkin_scenarios",
    "screenshot_golden_baseline",
    "security_controls",
    "nfr_measurements",
  ]) {
    check(row[column]?.trim().length > 0, `${row.trace_pack_id}: empty ${column}`);
  }
}

const traceRows = parseCsv(read(traceabilityPath), "IMPLEMENTATION_TRACEABILITY.csv");
check(traceRows.length === 30, `Expected 30 implementation trace rows; found ${traceRows.length}`);
const tracedTaskIds = traceRows.map((row) => row.task_id);
check(new Set(tracedTaskIds).size === tracedTaskIds.length, "Trace task IDs must be unique");
for (const id of expectedTaskIds) {
  check(tracedTaskIds.includes(id), `Missing implementation trace for ${id}`);
}

for (let index = 1; index <= 8; index += 1) {
  const id = `CR-OCL-IMP-${String(index).padStart(3, "0")}`;
  const crText = read(path.join(implementationRoot, "change-requests", `${id}.md`));
  check(crText.includes("Status: `OPEN_"), `${id}: must remain open`);
  check(crText.includes("## Acceptance"), `${id}: missing acceptance`);
}

for (const requiredFile of [
  "README.md",
  "DEPENDENCY_GRAPH.md",
  "CONTRACT_CHANGE_PLAN.md",
  "DATA_MIGRATION_AUTHORIZATION_RLS_PLAN.md",
  "FLUTTER_LOCAL_STORAGE_DOWNLOAD_ARCHITECTURE.md",
  "LICENSE_SIGNATURE_INTEGRITY_ARCHITECTURE.md",
  "SECURITY_TEST_OBSERVABILITY_ROLLBACK_GATES.md",
]) {
  read(path.join(implementationRoot, requiredFile));
}

const reviewText = read(reviewPath);
for (const marker of [
  "Review status: `READY_FOR_HUMAN_REVIEW`",
  "Package decision: `NOT_SELF_APPROVED`",
  "| `BLOCKER` | 0 |",
  "| `MAJOR` | 0 |",
  "CR-OCL-IMP-001",
  "CR-OCL-IMP-008",
  "Human visual approval: `PENDING`",
  "Production Flutter golden: `NOT_CREATED`",
]) {
  check(reviewText.includes(marker), `Implementation review missing marker: ${marker}`);
}

const packageText = [
  read(path.join(implementationRoot, "README.md")),
  read(path.join(implementationRoot, "FLUTTER_LOCAL_STORAGE_DOWNLOAD_ARCHITECTURE.md")),
  read(path.join(implementationRoot, "LICENSE_SIGNATURE_INTEGRITY_ARCHITECTURE.md")),
  ...taskRows.map((row) =>
    read(path.join(implementationRoot, "tasks", `${row.task_id}.md`)),
  ),
].join("\n");

for (const invariant of [
  "OwnershipRight",
  "Effective Entitlement",
  "PENDING_HUMAN_REVIEW",
  "NOT_CREATED",
  "SCREEN_HANDOFF",
]) {
  check(packageText.includes(invariant), `Package missing invariant marker: ${invariant}`);
}
check(
  packageText.includes("DOWNLOADED") &&
    packageText.includes("never produces verification or activation"),
  "Package must preserve transport-only download completion",
);
check(
  !/production golden:\s*`?APPROVED/i.test(packageText),
  "Package must not self-approve a production golden",
);

if (failures.length > 0) {
  console.error("OFFLINE IMPLEMENTATION PACKAGE validation FAILED");
  for (const failure of failures) console.error(`- ${failure}`);
  console.error(`Checks: ${checks}; failures: ${failures.length}`);
  process.exit(1);
}

console.log("OFFLINE IMPLEMENTATION PACKAGE validation PASSED");
console.log(`Checks: ${checks}`);
console.log(`Tasks: ${taskRows.length}; trace packs: ${tracePackRows.length}; CRs: 8`);
console.log(`Implementation trace rows: ${traceRows.length}`);
console.log("Human visual approval: PENDING; production golden: NOT_CREATED");

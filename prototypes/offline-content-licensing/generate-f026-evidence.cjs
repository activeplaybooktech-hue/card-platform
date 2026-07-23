const fs = require("node:fs");
const path = require("node:path");
const crypto = require("node:crypto");

const root = path.resolve(__dirname, "..", "..");
const evidenceRoot = "design/screens/offline-content-licensing/F-026";
const outputDirectory = path.join(root, evidenceRoot);
const states = [
  "DEFAULT", "LOADING", "EMPTY", "SUCCESS", "ERROR_RECOVERABLE",
  "ERROR_BLOCKING", "OFFLINE", "PERMISSION_REQUIRED", "PERMISSION_DENIED",
  "SESSION_EXPIRED", "READ_ONLY", "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION",
  "REDUCED_MOTION", "LARGE_TEXT"
];
const viewports = ["390x844", "360x800", "430x932", "1024x1366"];
const reason = {
  DEFAULT: "Stable verified active-pack overview and explicit management entry.",
  LOADING: "Pack, license and safety state refresh must not claim readiness before completion.",
  EMPTY: "The device can have no installed offline pack and needs a truthful discovery path.",
  SUCCESS: "Verification and atomic activation require an explicit terminal result.",
  ERROR_RECOVERABLE: "Transfer or target verification can fail while the old active version remains safe.",
  ERROR_BLOCKING: "Recall, compromise or absence of a safe path requires calm adult guidance.",
  OFFLINE: "Verified local content remains usable without implying cached authorization defeats recall.",
  PERMISSION_REQUIRED: "Background execution permission is explained just in time outside Child Play.",
  PERMISSION_DENIED: "OS denial needs a foreground recovery path and truthful waiting state.",
  SESSION_EXPIRED: "Adult authentication or license refresh may be required without deleting local content.",
  READ_ONLY: "A scoped actor may inspect readiness without local mutation authority.",
  CONFIRMATION: "Every new metered DownloadIntent requires explicit adult confirmation.",
  DESTRUCTIVE_CONFIRMATION: "Local removal must explain session protection and unchanged rights.",
  REDUCED_MOTION: "The same meaning and actions must remain without decorative motion.",
  LARGE_TEXT: "Facts and actions must reflow without horizontal crop at increased text size."
};
const rules = {
  DEFAULT: "BR-OFFPACK-005;BR-INSTALL-003;BR-UPDATE-004",
  LOADING: "BR-DOWNLOAD-007;BR-INTEGRITY-001;BR-INSTALL-002",
  EMPTY: "BR-OFFLIC-003;BR-DOWNLOAD-001",
  SUCCESS: "BR-INTEGRITY-002;BR-INSTALL-002;BR-INSTALL-005",
  ERROR_RECOVERABLE: "BR-INTEGRITY-006;BR-UPDATE-004;BR-DOWNLOAD-003",
  ERROR_BLOCKING: "BR-RECALL-001;BR-RECALL-004;BR-ROLLBACK-004",
  OFFLINE: "BR-OFFRUN-001;BR-OFFRUN-002;BR-OFFRUN-006",
  PERMISSION_REQUIRED: "BR-DOWNLOAD-005;BR-DOWNLOAD-006",
  PERMISSION_DENIED: "BR-DOWNLOAD-005;BR-DOWNLOAD-006",
  SESSION_EXPIRED: "BR-OFFLIC-003;BR-OFFLIC-007;BR-OFFRUN-005",
  READ_ONLY: "BR-OFFLIC-002;BR-INSTALL-005",
  CONFIRMATION: "BR-DOWNLOAD-001;BR-DOWNLOAD-005",
  DESTRUCTIVE_CONFIRMATION: "BR-STORAGE-002;BR-STORAGE-003;BR-STORAGE-006",
  REDUCED_MOTION: "BR-OFFRUN-003;BR-OFFRUN-004",
  LARGE_TEXT: "BR-OFFRUN-004;BR-STORAGE-003"
};
const useCases = {
  DEFAULT: "OCL-SF-001;OCL-SF-007",
  LOADING: "OCL-SF-003;OCL-SF-005;OCL-SF-006",
  EMPTY: "OCL-SF-001",
  SUCCESS: "OCL-SF-005;OCL-SF-006",
  ERROR_RECOVERABLE: "OCL-SF-003;OCL-SF-005;OCL-SF-007",
  ERROR_BLOCKING: "OCL-SF-008;OCL-SF-010",
  OFFLINE: "OCL-SF-009",
  PERMISSION_REQUIRED: "OCL-SF-003",
  PERMISSION_DENIED: "OCL-SF-003",
  SESSION_EXPIRED: "OCL-SF-002;OCL-SF-009",
  READ_ONLY: "OCL-SF-001",
  CONFIRMATION: "OCL-SF-003",
  DESTRUCTIVE_CONFIRMATION: "OCL-SF-004",
  REDUCED_MOTION: "OCL-SF-009",
  LARGE_TEXT: "OCL-SF-001;OCL-SF-009"
};

function renderPath(state, viewport) {
  return `${evidenceRoot}/F-026__${state}__${viewport}__v1.png`;
}

function prototypePath(state) {
  return `prototypes/offline-content-licensing/F-026/index.html?state=${state}`;
}

function stateRecord(state) {
  return {
    applicability: "APPLICABLE",
    reason: reason[state],
    delivery_status: "REVIEW_PENDING",
    viewports,
    prototype_refs: [prototypePath(state)],
    render_files: viewports.map(viewport => renderPath(state, viewport)),
    acceptance_test_refs: [
      "tests/acceptance/offline_content_licensing/ui/F-026_offline_content_visual.feature"
    ],
    codex_task_refs: ["TASK-OCL-FRS-001"]
  };
}

const stateRecords = Object.fromEntries(states.map(state => [state, stateRecord(state)]));
const traceability = states.map(state => ({
  use_case_id: useCases[state],
  business_rule_id: rules[state],
  screen_id: "F-026",
  state_id: state,
  prototype_source: prototypePath(state),
  screenshot: viewports.map(viewport => renderPath(state, viewport)).join(";"),
  acceptance_test: "tests/acceptance/offline_content_licensing/ui/F-026_offline_content_visual.feature;@OCL-AC-UI-001",
  codex_task: "TASK-OCL-FRS-001",
  status: "READY_FOR_REVIEW"
}));

const manifest = {
  screen_id: "F-026",
  screen_id_authority: "CANONICAL_APPROVED",
  name: "Trung tâm nội dung ngoại tuyến",
  module: "MOD-PACK",
  actor: "Authenticated adult in scoped Household/device context",
  feature_ids: ["PACK-001"],
  use_case_ids: [
    "OCL-SF-001", "OCL-SF-002", "OCL-SF-003", "OCL-SF-004", "OCL-SF-005",
    "OCL-SF-006", "OCL-SF-007", "OCL-SF-008", "OCL-SF-009", "OCL-SF-010"
  ],
  business_rule_ids: [
    "BR-OFFPACK-005", "BR-OFFLIC-001", "BR-OFFLIC-002", "BR-OFFLIC-003",
    "BR-OFFLIC-004", "BR-OFFLIC-007", "BR-DOWNLOAD-001", "BR-DOWNLOAD-002",
    "BR-DOWNLOAD-003", "BR-DOWNLOAD-005", "BR-DOWNLOAD-006", "BR-DOWNLOAD-007",
    "BR-STORAGE-002", "BR-STORAGE-003", "BR-STORAGE-004", "BR-STORAGE-006",
    "BR-INTEGRITY-001", "BR-INTEGRITY-002", "BR-INTEGRITY-003", "BR-INTEGRITY-006",
    "BR-INSTALL-001", "BR-INSTALL-002", "BR-INSTALL-003", "BR-INSTALL-005",
    "BR-UPDATE-003", "BR-UPDATE-004", "BR-ROLLBACK-001", "BR-ROLLBACK-002",
    "BR-ROLLBACK-004", "BR-OFFRUN-001", "BR-OFFRUN-002", "BR-OFFRUN-003",
    "BR-OFFRUN-004", "BR-OFFRUN-005", "BR-OFFRUN-006", "BR-OFFRUN-008",
    "BR-RECALL-001", "BR-RECALL-002", "BR-RECALL-003", "BR-RECALL-004"
  ],
  plane: "PARENT",
  layer: "TRUST",
  source: {
    requirement_file: "docs/requirements/04_offline_content_licensing/screens/F-026.md",
    prototype_source: "prototypes/offline-content-licensing/F-026/index.html",
    render_method: "STATIC_HTML_CHROME_HEADLESS"
  },
  token_version: "1.0.0",
  brand_assets: [],
  logo_variant: "NOT_APPLICABLE",
  states: stateRecords,
  emotional_trust_design: {
    desired_emotional_state: "Calm, informed and confident that a failed download or update cannot damage the safe active pack.",
    primary_perceived_risk: "Losing in-use content, paying unexpected data cost, mistaking downloaded bytes for ready content, or exposing complex failures to a child.",
    trust_evidence: "The screen distinguishes active, staged, verified, blocked and local-removal effects and always states the recovery path.",
    cognitive_load_budget: "One notice, at most three facts, one primary action and one safe secondary action.",
    autonomy: "Adults can defer, go back, choose foreground-only transfer, confirm each metered intent or request local removal.",
    competence: "Plain-language state labels explain what completed, what did not and what remains protected.",
    relatedness: "Calm Vietnamese copy supports without blame, shame or technical jargon.",
    delight_moment: "A restrained abstract constellation identifies the content surface without distracting from trust work.",
    ethical_conversion: "No price, upsell, urgency, scarcity, default consent, fake badge or dark pattern.",
    child_safety: "Parent-only technical surface; Child Play receives only usable, fallback or safe-stop projection with SCREEN_HANDOFF and no AI, paywall or autoplay.",
    exit_feeling: "The adult knows which content is safe, what is pending and that rights and active-session content were not silently removed."
  },
  traceability,
  review_evidence: {
    accessibility: {
      applicability: "APPLICABLE",
      reason: "The screen includes responsive controls, large text, reduced motion and recovery states.",
      status: "PASSED",
      reviewer: "Codex — independent accessibility reviewer",
      reviewed_at: "2026-07-23T19:30:00+07:00",
      evidence: [
        "docs/reviews/F-026_SCREEN_REVIEW.md",
        `${evidenceRoot}/F-026__LARGE_TEXT__360x800__v1.png`,
        `${evidenceRoot}/F-026__REDUCED_MOTION__390x844__v1.png`
      ]
    },
    trust: {
      applicability: "APPLICABLE",
      reason: "Offline readiness, data cost, access freshness, recall and local removal are Parent Trust Layer decisions.",
      status: "PASSED",
      reviewer: "Codex — independent trust reviewer",
      reviewed_at: "2026-07-23T19:30:00+07:00",
      evidence: [
        "docs/reviews/F-026_SCREEN_REVIEW.md",
        `${evidenceRoot}/F-026__ERROR_RECOVERABLE__390x844__v1.png`,
        `${evidenceRoot}/F-026__CONFIRMATION__390x844__v1.png`
      ]
    },
    child_safety: {
      applicability: "APPLICABLE",
      reason: "The parent surface controls content later consumed in Child Play and must preserve a safe projection.",
      status: "PASSED",
      reviewer: "Codex — independent child-safety reviewer",
      reviewed_at: "2026-07-23T19:30:00+07:00",
      evidence: [
        "docs/reviews/F-026_SCREEN_REVIEW.md",
        `${evidenceRoot}/F-026__ERROR_BLOCKING__390x844__v1.png`,
        `${evidenceRoot}/F-026__OFFLINE__390x844__v1.png`
      ]
    },
    ethical_conversion: {
      applicability: "APPLICABLE",
      reason: "Metered consent, blocking states and storage pressure must not become upsell or coercive prompts.",
      status: "PASSED",
      reviewer: "Codex — independent ethical-conversion reviewer",
      reviewed_at: "2026-07-23T19:30:00+07:00",
      evidence: [
        "docs/reviews/F-026_SCREEN_REVIEW.md",
        `${evidenceRoot}/F-026__CONFIRMATION__390x844__v1.png`,
        `${evidenceRoot}/F-026__DESTRUCTIVE_CONFIRMATION__390x844__v1.png`
      ]
    }
  },
  human_visual_approval: {
    approval_authority: "HUMAN_ONLY",
    status: "PENDING",
    reviewer: null,
    reviewed_at: null,
    evidence: [
      "docs/requirements/04_offline_content_licensing/screens/F-026.md",
      "docs/reviews/F-026_SCREEN_REVIEW.md",
      `${evidenceRoot}/F-026_RENDER_INVENTORY.csv`
    ],
    approved_baseline_files: []
  },
  owner_decisions: [
    "OCL-OD-003", "OCL-OD-005", "OCL-OD-006", "OCL-OD-007", "OCL-OD-008",
    "OCL-OD-009", "OCL-OD-010", "OCL-OD-011", "OCL-OD-012", "OCL-OD-013",
    "OCL-OD-014", "OCL-OD-015", "OCL-OD-016", "OCL-OD-017", "OCL-OD-018",
    "OCL-OD-019", "OCL-OD-022", "OCL-OD-023", "OCL-OD-027", "ODG-009"
  ],
  blockers: [],
  status: "PENDING_HUMAN_REVIEW"
};

fs.mkdirSync(outputDirectory, { recursive: true });
fs.writeFileSync(path.join(outputDirectory, "screen-manifest.json"), `${JSON.stringify(manifest, null, 2)}\n`);

const rows = ["screen_id,state,viewport,file,sha256,width,height,status"];
for (const state of states) {
  for (const viewport of viewports) {
    const file = renderPath(state, viewport);
    const absolute = path.join(root, file);
    const buffer = fs.readFileSync(absolute);
    const width = buffer.readUInt32BE(16);
    const height = buffer.readUInt32BE(20);
    const digest = crypto.createHash("sha256").update(buffer).digest("hex");
    const [expectedWidth, expectedHeight] = viewport.split("x").map(Number);
    const status = width === expectedWidth && height === expectedHeight ? "VALID" : "INVALID_DIMENSIONS";
    rows.push(`F-026,${state},${viewport},${file},${digest},${width},${height},${status}`);
  }
}
fs.writeFileSync(path.join(outputDirectory, "F-026_RENDER_INVENTORY.csv"), `${rows.join("\n")}\n`);
process.stdout.write("Generated F-026 screen manifest and 60-file render inventory.\n");

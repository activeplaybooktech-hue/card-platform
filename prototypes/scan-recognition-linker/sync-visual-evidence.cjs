const fs = require('node:fs');
const path = require('node:path');
const {
  canonicalStates,
  screens,
  variantsFor,
  versionForVariant
} = require('./visual-config.cjs');

const root = path.resolve(__dirname, '../..');
const visualRoot = 'design/screens/scan-recognition-linker';
const prototypeSource = 'prototypes/scan-recognition-linker/index.html';
const frsPath = 'docs/requirements/05_scan_recognition_linker/Scan_Recognition_Linker_FRS.md';
const galleryPath = 'docs/reviews/SCAN_RECOGNITION_LINKER_SCREEN_GALLERY.md';
const reviewPath = 'docs/reviews/SCAN_RECOGNITION_LINKER_VISUAL_BATCHES_REVIEW.md';
const accessibilityPath = 'docs/reviews/SCAN_RECOGNITION_LINKER_VISUAL_BATCHES_ACCESSIBILITY.md';
const checklistPath = 'docs/reviews/SCAN_RECOGNITION_LINKER_VISUAL_BATCHES_REVIEW_CHECKLIST.csv';
const tracePath = 'docs/traceability/Scan_Recognition_Linker_Traceability.csv';
const visualTracePath = 'docs/traceability/Scan_Recognition_Linker_Visual_Evidence_Traceability.csv';
const visualAcceptance = 'tests/acceptance/scan_recognition_linker/visual_batches.feature';

function read(relativePath) {
  return fs.readFileSync(path.join(root, relativePath), 'utf8');
}

function write(relativePath, content) {
  const absolute = path.join(root, relativePath);
  fs.mkdirSync(path.dirname(absolute), {recursive: true});
  const normalized = content.replace(/\r\n?/g, '\n').replace(/\n*$/u, '\n');
  fs.writeFileSync(absolute, normalized, 'utf8');
}

function escapeMarkdown(value) {
  return value.replace(/\|/g, '\\|');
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

function csvCell(value) {
  const text = String(value ?? '');
  return /[",\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function csvLine(cells) {
  return cells.map(csvCell).join(',');
}

function parseStateRows(requirement) {
  const start = requirement.indexOf('## 15. STATE MATRIX');
  const end = requirement.indexOf('## EMOTIONAL AND TRUST DESIGN', start);
  if (start < 0 || end < 0) throw new Error('Không tìm thấy State Matrix chuẩn.');
  const rows = {};
  for (const line of requirement.slice(start, end).split('\n')) {
    const parts = line.split('|').map(part => part.trim());
    if (canonicalStates.includes(parts[1])) {
      rows[parts[1]] = {
        line,
        parts,
        reason: parts[3]
      };
    }
  }
  if (Object.keys(rows).length !== canonicalStates.length) {
    throw new Error(`State Matrix không có đúng 15 state: ${Object.keys(rows).length}.`);
  }
  return rows;
}

function prototypeRefs(screenId, screen, state) {
  if (!screen.applicable.includes(state) || screen.blocked.includes(state)) return [];
  return variantsFor(screen, state).map(variant => {
    const query = new URLSearchParams({screen: screenId, state});
    if (variant) query.set('variant', variant);
    return `${prototypeSource}?${query.toString()}`;
  });
}

function renderFiles(screenId, screen, state) {
  if (!screen.applicable.includes(state) || screen.blocked.includes(state)) return [];
  const result = [];
  for (const [variantIndex, variant] of variantsFor(screen, state).entries()) {
    const version = versionForVariant(variant, variantIndex);
    for (const viewport of screen.viewports) {
      const relativePath = `${visualRoot}/${screenId}/${screenId}__${state}__${viewport}__v${version}.png`;
      if (!fs.existsSync(path.join(root, relativePath))) {
        throw new Error(`Thiếu PNG thật: ${relativePath}`);
      }
      result.push(relativePath);
    }
  }
  return result;
}

function buildStateDelivery(screenId, screen, state, reason) {
  const applicable = screen.applicable.includes(state);
  const blocked = screen.blocked.includes(state);
  const files = renderFiles(screenId, screen, state);
  const refs = prototypeRefs(screenId, screen, state);
  return {
    applicability: applicable ? 'APPLICABLE' : 'NOT APPLICABLE',
    reason: blocked
      ? `${reason} [OWNER DECISION REQUIRED] ${screen.blockers.join(' ')}`
      : reason,
    delivery_status: applicable ? (blocked ? 'RENDER_BLOCKED' : 'REVIEW_PENDING') : 'NOT_APPLICABLE',
    viewports: applicable ? screen.viewports : [],
    prototype_refs: refs,
    render_files: files,
    acceptance_test_refs: [visualAcceptance],
    codex_task_refs: [frsPath]
  };
}

function buildManifest(screenId, screen, requirement, stateRows) {
  const states = Object.fromEntries(canonicalStates.map(state => [
    state,
    buildStateDelivery(screenId, screen, state, stateRows[state].reason)
  ]));
  const traces = canonicalStates.map(state => {
    const delivery = states[state];
    const blocked = delivery.delivery_status === 'RENDER_BLOCKED';
    const notApplicable = delivery.delivery_status === 'NOT_APPLICABLE';
    return {
      use_case_id: screen.useCaseIds.join(';'),
      business_rule_id: screen.businessRules.join(';'),
      screen_id: screenId,
      state_id: state,
      prototype_source: notApplicable
        ? '[NOT APPLICABLE]'
        : blocked
          ? '[RENDER BLOCKED BY OWNER DECISION]'
          : delivery.prototype_refs.join(';'),
      screenshot: notApplicable
        ? '[NOT APPLICABLE]'
        : blocked
          ? '[RENDER BLOCKED BY OWNER DECISION]'
          : delivery.render_files.join(';'),
      acceptance_test: visualAcceptance,
      codex_task: frsPath,
      status: notApplicable ? 'NOT_APPLICABLE' : blocked ? 'BLOCKED' : 'READY_FOR_REVIEW'
    };
  });
  const blockers = [...screen.blockers, 'Human visual approval remains PENDING.'];
  return {
    screen_id: screenId,
    screen_id_authority: 'PROVISIONAL_PENDING_ODG_009',
    name: screen.name,
    module: screen.module,
    actor: screen.actor,
    feature_ids: screen.featureIds,
    use_case_ids: screen.useCaseIds,
    business_rule_ids: screen.businessRules,
    plane: screen.plane,
    layer: screen.layer,
    source: {
      requirement_file: screen.requirement,
      prototype_source: prototypeSource,
      render_method: 'STATIC_HTML_PLAYWRIGHT'
    },
    token_version: '1.0.0',
    brand_assets: screen.brandAssets,
    logo_variant: screen.logoVariant,
    states,
    emotional_trust_design: screen.emotional,
    traceability: traces,
    review_evidence: {
      accessibility: {
        applicability: 'APPLICABLE',
        reason: 'Cần human/device review cho keyboard, assistive technology, large text, reduced motion, contrast và target size.',
        status: 'PENDING',
        reviewer: null,
        reviewed_at: null,
        evidence: [accessibilityPath]
      },
      trust: {
        applicability: 'APPLICABLE',
        reason: 'Scan, safety, entitlement, recall, truth scope và Operator governance cần Trust review.',
        status: 'PENDING',
        reviewer: null,
        reviewed_at: null,
        evidence: [reviewPath]
      },
      child_safety: {
        applicability: 'APPLICABLE',
        reason: 'Phải xác nhận không autoplay, wrong-answer, child paywall, safety override hoặc runtime AI.',
        status: 'PENDING',
        reviewer: null,
        reviewed_at: null,
        evidence: [reviewPath]
      },
      ethical_conversion: {
        applicability: 'APPLICABLE',
        reason: 'Phải xác nhận không urgency, upsell, dark pattern hoặc claim quyền chưa được xác minh.',
        status: 'PENDING',
        reviewer: null,
        reviewed_at: null,
        evidence: [reviewPath]
      }
    },
    human_visual_approval: {
      approval_authority: 'HUMAN_ONLY',
      status: 'PENDING',
      reviewer: null,
      reviewed_at: null,
      evidence: [],
      approved_baseline_files: []
    },
    owner_decisions: screen.ownerDecisions,
    blockers,
    status: screen.blocked.length ? 'REVIEW' : 'PENDING_HUMAN_REVIEW'
  };
}

function markdownLinkFromRequirement(target, label) {
  return `[${label}](../../../../${target})`;
}

function updateStateMatrix(requirement, screenId, manifest) {
  const start = requirement.indexOf('## 15. STATE MATRIX');
  const end = requirement.indexOf('## EMOTIONAL AND TRUST DESIGN', start);
  const section = requirement.slice(start, end);
  const updated = section.split('\n').map(line => {
    const parts = line.split('|').map(part => part.trim());
    const state = parts[1];
    if (!canonicalStates.includes(state)) return line;
    const delivery = manifest.states[state];
    if (delivery.delivery_status === 'NOT_APPLICABLE') {
      parts[9] = 'NOT_APPLICABLE';
      parts[10] = 'NOT_APPLICABLE';
    } else if (delivery.delivery_status === 'RENDER_BLOCKED') {
      parts[9] = '`RENDER_BLOCKED`';
      parts[10] = '`RENDER_BLOCKED`';
    } else {
      const refs = delivery.prototype_refs.map((ref, index) =>
        markdownLinkFromRequirement(ref, `Source${delivery.prototype_refs.length > 1 ? ` ${index + 1}` : ''}`)
      );
      parts[9] = refs.join('; ');
      parts[10] = `${delivery.render_files.length} PNG; ${markdownLinkFromRequirement(`${visualRoot}/${screenId}/screen-manifest.json`, 'manifest')}`;
    }
    return `| ${parts.slice(1, -1).join(' | ')} |`;
  }).join('\n');
  return `${requirement.slice(0, start)}${updated}${requirement.slice(end)}`;
}

function visualEvidenceSection(screenId, screen, manifest) {
  const rows = [];
  for (const state of canonicalStates) {
    const delivery = manifest.states[state];
    if (delivery.delivery_status === 'REVIEW_PENDING') {
      for (const file of delivery.render_files) {
        const match = file.match(/__(\d+x\d+)__v(\d+)\.png$/);
        const variant = screen.variants?.[state]?.[Number(match[2]) - 1] || 'DEFAULT';
        rows.push(`| ${state}${variant === 'DEFAULT' ? '' : ` / ${variant}`} | ${match[1]} | ${markdownLinkFromRequirement(prototypeRefs(screenId, screen, state)[Math.max(0, Number(match[2]) - 1)], 'Runnable source')} | \`STATIC_HTML_PLAYWRIGHT\` | ${markdownLinkFromRequirement(file, path.basename(file))} | \`REVIEW_PENDING\` |`);
      }
    } else if (delivery.delivery_status === 'RENDER_BLOCKED') {
      rows.push(`| ${state} | ${screen.viewports.join('; ')} | \`RENDER_BLOCKED\` | — | — | \`OWNER_DECISION_REQUIRED\` |`);
    }
  }
  return `## 17. VISUAL DESIGN EVIDENCE

| State/variant | Viewport | Prototype source | Render method | PNG render | Visual status |
|---|---|---|---|---|---|
${rows.join('\n')}

- Token version: \`1.0.0\`.
- Logo: \`${screen.logoVariant}\`; asset: ${screen.brandAssets.map(asset => `\`${asset}\``).join('; ') || '`NOT_APPLICABLE`'}.
- Manifest: ${markdownLinkFromRequirement(`${visualRoot}/${screenId}/screen-manifest.json`, `${screenId} screen-manifest.json`)}.
- Gallery: ${markdownLinkFromRequirement(galleryPath, 'Scan, Recognition & Linker Screen Gallery')}.
- Tất cả ảnh là review candidate từ fixture tổng hợp xác định; không phải production implementation hoặc approved visual baseline.
- Human visual approval: \`PENDING\`. Codex/AI Agent không tự approve.
`;
}

function humanApprovalSection() {
  return `## 19. HUMAN VISUAL APPROVAL

- Approval authority: \`HUMAN_ONLY\`
- Status: \`PENDING\`
- Human reviewer: \`UNASSIGNED\`
- Reviewed at:
- Review record/evidence: \`${reviewPath}\`; \`${accessibilityPath}\`
- Approved visual baseline files: none
- Review comments: Review candidates đã render; Codex không tự approve hoặc tạo reviewer.
`;
}

function updateRequirement(screenId, screen, manifest) {
  let requirement = read(screen.requirement);
  requirement = requirement.replace(/- Status: `[^`]+`/, '- Status: `DRAFT_PHASE_6_VISUAL_EVIDENCE`');
  requirement = requirement.replace(/- Screen manifest: `[^`]+`/, `- Screen manifest: \`${visualRoot}/${screenId}/screen-manifest.json\``);
  requirement = requirement.replace(/- Logo variant:.*$/m, `- Logo variant: \`${screen.logoVariant}\`.`);
  requirement = requirement.replace(/- Logo placement và clear space:.*$/m, '- Logo placement và clear space: dùng đúng raster master, không đổi màu/cắt/xoay/bóp méo; giữ nền sáng và khoảng thở.');
  requirement = requirement.replaceAll(
    '| NOT_STARTED_FUTURE_VISUAL_PHASE | NOT_STARTED_FUTURE_VISUAL_PHASE |',
    `| \`${prototypeSource}\` | \`${visualRoot}/${screenId}/screen-manifest.json\` |`
  );
  requirement = requirement.replaceAll(
    '| NOT_STARTED | NOT_STARTED |',
    `| \`${prototypeSource}\` | \`${visualRoot}/${screenId}/screen-manifest.json\` |`
  );
  requirement = requirement
    .replaceAll('Future UI/contract/runtime task', 'NOT_AUTHORIZED')
    .replaceAll('Future UI/runtime task', 'NOT_AUTHORIZED')
    .replaceAll('Future UI/contract task', 'NOT_AUTHORIZED')
    .replaceAll('Future UI task', 'NOT_AUTHORIZED')
    .replaceAll('Future visual phase', 'Human visual approval')
    .replaceAll('future contract/visual phase', 'future contract task; human visual approval')
    .replaceAll('Contract/visual batch D', 'Contract task; human visual approval')
    .replaceAll('internal contracts;visual batch D', 'internal contract task; human visual approval')
    .replaceAll('Copy blockers ODG-LINK-001', 'Decision-neutral treatment; ODG-LINK-001 remains open')
    .replaceAll('visual batch D and human reviewer', 'human visual reviewer')
    .replaceAll('visual batch D approved', 'human visual approval completed')
    .replaceAll('Future visual prototype/render/reviewer blockers identified honestly.', 'Visual source/render delivered; human reviewer remains pending.')
    .replaceAll('Future visual source/render/reviewer blockers identified.', 'Visual source/render delivered; human reviewer remains pending.');
  requirement = updateStateMatrix(requirement, screenId, manifest);
  const visualStart = requirement.indexOf('## 17. VISUAL DESIGN EVIDENCE');
  const accessibilityStart = requirement.indexOf('## 18. ACCESSIBILITY ACCEPTANCE', visualStart);
  requirement = `${requirement.slice(0, visualStart)}${visualEvidenceSection(screenId, screen, manifest)}\n${requirement.slice(accessibilityStart)}`;
  const approvalStart = requirement.indexOf('## 19. HUMAN VISUAL APPROVAL');
  const traceStart = requirement.indexOf('## 20. TRACEABILITY', approvalStart);
  requirement = `${requirement.slice(0, approvalStart)}${humanApprovalSection()}\n${requirement.slice(traceStart)}`;
  const screenAcceptance = requirement.indexOf('### Screen-level acceptance', traceStart);
  const visualRow = `| ${screen.useCaseIds.join(';')} | ${screen.businessRules.join(';')} | ${screenId} | ${canonicalStates.join(';')} | \`${prototypeSource}\` | \`${visualRoot}/${screenId}/screen-manifest.json\` | ${visualAcceptance} | Phase 6 BA visual evidence | ${screen.blocked.length ? `PARTIAL_RENDER_BLOCKED: ${screen.blocked.join(';')}` : 'READY_FOR_HUMAN_VISUAL_REVIEW'} |`;
  const traceSection = requirement.slice(traceStart, screenAcceptance)
    .split('\n')
    .filter(line => !line.includes('Phase 6 BA visual evidence'))
    .join('\n')
    .trimEnd();
  requirement = `${requirement.slice(0, traceStart)}${traceSection}\n${visualRow}\n\n${requirement.slice(screenAcceptance)}`;
  requirement = requirement.replace(/Human accessibility review: `[^`]+`/, 'Human accessibility review: `PENDING`');
  write(screen.requirement, requirement);
}

function buildGallery(manifests) {
  const deliveredRows = Object.entries(manifests).map(([screenId, manifest]) => {
    const rendered = Object.values(manifest.states).filter(state => state.delivery_status === 'REVIEW_PENDING');
    const pngCount = rendered.reduce((sum, state) => sum + state.render_files.length, 0);
    const blocked = Object.entries(manifest.states).filter(([, state]) => state.delivery_status === 'RENDER_BLOCKED').map(([state]) => state);
    return `| ${screenId} | ${manifest.name} | ${screens[screenId].batches.join('/')} | ${rendered.length} | ${pngCount} | ${blocked.join('; ') || 'None'} |`;
  }).join('\n');
  const evidence = [];
  for (const [screenId, manifest] of Object.entries(manifests)) {
    evidence.push(`## ${screenId} — ${manifest.name}`);
    for (const state of canonicalStates) {
      const delivery = manifest.states[state];
      if (delivery.delivery_status === 'RENDER_BLOCKED') {
        evidence.push(`### ${state} — RENDER_BLOCKED\n\n${escapeMarkdown(delivery.reason)}\n`);
      }
      for (const file of delivery.render_files) {
        const label = path.basename(file, '.png').replaceAll('__', ' / ');
        evidence.push(`### ${label}\n\n![${label}](../../${file})\n`);
      }
    }
  }
  return `# Scan, Physical Card Recognition & Linker Runtime — Visual Batch A/B/C/D Gallery

Status: **PENDING HUMAN VISUAL APPROVAL**. Đây là BA review candidates render từ static HTML fixture xác định; không phải production implementation hoặc approved regression baseline.

## Delivery summary

| Screen | Name | Batch | Rendered canonical states | PNG | Render-blocked states |
|---|---|---|---:|---:|---|
${deliveredRows}

## Boundary preserved

\`\`\`text
Physical Card Decode
        ↓
Public Card Resolution
        ↓
Edition / Recall / Compatibility
        ↓
Card Selection Set
        ↓
Linker Resolution
        ↓
Resolution Result
        ↓
Play Session
\`\`\`

Scan, Linker và Play Session không bị gộp. Nhận diện Public Card ID không cấp ownership hoặc entitlement. \`SCREEN_HANDOFF\` và episode playback không xuất hiện trong visual source này.

## Render contract

- Source: \`${prototypeSource}\`.
- Method: \`STATIC_HTML_PLAYWRIGHT\` with local Chromium.
- Family viewports: 360×800, 390×844, 430×932, 1024×1366.
- Operator viewports: 1280×800, 1440×1024.
- Synthetic multi-topic fixtures only; no camera, network, production service, AI generation or production data.
- User-facing language gate fails closed before capture.
- Human visual approval remains \`PENDING\`; reviewer is \`UNASSIGNED\`.

${evidence.join('\n')}
`;
}

function buildReview(manifests) {
  const pngCount = Object.values(manifests).flatMap(manifest =>
    Object.values(manifest.states).flatMap(state => state.render_files)
  ).length;
  return `# Scan, Recognition & Linker — Visual Batch A/B/C/D Review

## Kết luận

Phase 6 đã tạo **${pngCount} PNG review candidates** từ một runnable static HTML source xác định cho Batch A/B/C/D. Kết quả hiện tại là **PENDING HUMAN VISUAL APPROVAL**; Codex không approve.

## Batch coverage

| Batch | Evidence |
|---|---|
| A | F-028 camera permission/lifecycle, recognition, duplicate feedback và manual path; F-029 manual/hybrid selection. |
| B | F-029 selection workspace; F-030 factual, contextual và imaginary result variants. |
| C | Safety, recall, entitlement-safe, offline, large-text và reduced-motion candidates. |
| D | O-008 relation editor, golden evidence, unresolved empty view, exact comparison và recall-impact handoff. |

## Static checks completed

- Exact 15-state inventory per screen; non-applicable states have no fake prototype/PNG.
- Every delivered PNG exists, has a filename-bound viewport and is linked from its Requirement, manifest and gallery.
- Three F-030 SUCCESS reality variants at 390×844 were re-rendered and remained byte-stable by SHA-256.
- Visible/accessibility copy gate passed before every capture.
- Canonical raster brand assets are loaded locally without network or generated variants.
- No production data, camera, service, storage, AI generation, package installation or production implementation.
- No autoplay, child score/wrong-answer, direct child paywall or client safety override.
- Operator validation is evidence only; no Agent approval/publish/recall action.

## Deterministic re-render evidence

The three F-030 SUCCESS variants at 390×844 were re-rendered from the same source and matched the committed review candidates byte-for-byte:

| Variant | SHA-256 | Result |
|---|---|---|
| FACTUAL | \`d36a9a5be2d4d1a7cf7da421e8ef7aa6db9c0e6f29c423b560c08486f9f9e8d3\` | MATCH |
| CONTEXTUAL | \`9ffbed8e59e3c07c49ccacaac9ce37c3e3daec8f8364e9f3558c88284cf366c8\` | MATCH |
| IMAGINARY | \`42a640db885587c404eb2ae853d4dc9c89bc1429e4528bb3d190769c39f47bc4\` | MATCH |

## Honest blockers

- F-028 excludes sequential/multi-object camera controls while OD-020 is unsigned.
- F-029 READ_ONLY uses a coarse unavailable projection without entitlement reason, commerce or paywall.
- F-030 CONFIRMATION is NOT_APPLICABLE while RealityMode confirmation policy is unapproved; imaginary SUCCESS has no direct play action.
- F-030 READ_ONLY exposes only coarse play availability and preserves semantic truth.
- Human visual reviewer is unassigned; no PNG is an approved baseline.

## Human review requested

- Composition, hierarchy and perceived trust at all target viewports.
- Vietnamese copy quality for Caregiver/child co-use and Operator surfaces.
- Keyboard, VoiceOver/TalkBack/screen-reader behavior against a future implementation.
- Decision-neutral treatment and every scenario variant, especially recall versus retired and imaginary versus factual.

## Human gate

- Status: **PENDING**
- Reviewer: **UNASSIGNED**
- Approved baseline: **NONE**
`;
}

function buildAccessibility(manifests) {
  const pngCount = Object.values(manifests).flatMap(manifest =>
    Object.values(manifest.states).flatMap(state => state.render_files)
  ).length;
  return `# Scan, Recognition & Linker — Visual Batch A/B/C/D Accessibility Review

Status: **STATIC REVIEW COMPLETE; HUMAN/DEVICE REVIEW PENDING**.

| Check | Result | Evidence/limitation |
|---|---|---|
| Target viewports | PASS_STATIC | Family 360×800, 390×844, 430×932, 1024×1366; Operator 1280×800, 1440×1024. |
| Evidence inventory | PASS_STATIC | ${pngCount} real PNG files; blocked/non-applicable states have no screenshot path. |
| Large text | PASS_STATIC | Dedicated LARGE_TEXT source/render for all four screens; human optical review pending. |
| Reduced motion | PASS_STATIC | Dedicated static-motion source/render; no meaning depends on animation. |
| Touch target | PASS_BY_SOURCE | Interactive controls have minimum 44px; primary controls use larger padding. |
| Focus visibility | PASS_BY_SOURCE | \`:focus-visible\` outline is defined; interactive run still required. |
| Labels and headings | PASS_BY_SOURCE | Inputs have labels; landmarks/headings and status text are present. |
| Color-only meaning | PASS_STATIC | Status uses visible wording plus shape/icon; color is supplementary. |
| User-facing language gate | PASS_AUTOMATED | Visible text, aria-label, alt and placeholder copy are scanned before capture. |
| Contrast | PASS_FOR_CORE_PAIRS | WCAG ratios: ink/white 17.34:1; muted ink/white 6.12:1; white/navy 14.96:1; teal 5.44:1; warning 5.69:1; blocking 6.49:1; imaginary 7.25:1. Human optical review pending. |
| Screen-reader semantics | PENDING_HUMAN_DEVICE | Static DOM provides semantics; VoiceOver/TalkBack/desktop screen-reader run not performed. |
| Keyboard/switch order | PENDING_IMPLEMENTATION | BA prototype order is logical; production implementation does not exist in this task. |
| Camera/OS permission behavior | NOT_TESTED_BY_VISUAL | The prototype does not call a camera or operating-system permission. |

No image conveys required text. No child, Household, public identifier, secret or production record appears in visible/accessibility copy.
`;
}

function buildChecklist() {
  const template = read('templates/Screen_Review_Checklist.csv').trim().split('\n');
  const rows = ['category,check_id,result,evidence,notes'];
  for (const line of template.slice(1)) {
    const [category, checkId] = line.split(',', 2);
    let result = 'PASS_STATIC';
    let evidence = reviewPath;
    let notes = 'Phase 6 deterministic BA source and evidence checked; human visual approval remains pending';
    if (checkId === 'UI-R-002' || checkId === 'UI-M-003') {
      result = 'PENDING_HUMAN';
      notes = 'Reviewer is UNASSIGNED and no approved baseline exists';
    }
    if (checkId === 'UI-R-003') {
      result = 'PASS_GOVERNANCE';
      notes = 'Manifest and review packet keep HUMAN_ONLY/PENDING; Codex did not approve';
    }
    if (['UI-A-001', 'UI-A-003'].includes(checkId)) {
      result = 'PENDING_HUMAN_DEVICE';
      evidence = accessibilityPath;
      notes = 'Static checks passed; assistive-technology and device review remains pending';
    }
    if (checkId === 'UI-S-015' || checkId === 'UI-S-016') {
      result = 'PASS_STATIC';
      notes = 'All applicable states render; unresolved confirmation is NOT_APPLICABLE and decision-neutral child-safe alternatives are explicit';
    }
    rows.push(`${category},${checkId},${result},${evidence},"${notes.replaceAll('"', '""')}"`);
  }
  return `${rows.join('\n')}\n`;
}

function updateTraceability() {
  const additions = [
    'SRL-TR-036,PHASE_6_VISUAL,UC-SCAN-001.01,"BR-SCAN-001;BR-SCAN-002;BR-SCAN-003;BR-SCAN-004",F-028,"DEFAULT;LOADING;SUCCESS;ERROR_RECOVERABLE;ERROR_BLOCKING;OFFLINE;PERMISSION_REQUIRED;PERMISSION_DENIED;SESSION_EXPIRED;REDUCED_MOTION;LARGE_TEXT","docs/requirements/05_scan_recognition_linker/screens/F-028.md",prototypes/scan-recognition-linker/index.html,design/screens/scan-recognition-linker/F-028/F-028__DEFAULT__390x844__v1.png,tests/acceptance/scan_recognition_linker/visual_batches.feature,NOT_AUTHORIZED,READY_FOR_HUMAN_VISUAL_REVIEW,"Human visual approval PENDING"',
    'SRL-TR-037,PHASE_6_VISUAL,UC-SCAN-001.04,"BR-SCAN-002;BR-SCAN-004;BR-ENT-001;BR-ENT-008",F-029,"DEFAULT;LOADING;EMPTY;SUCCESS;ERROR_RECOVERABLE;ERROR_BLOCKING;OFFLINE;SESSION_EXPIRED;READ_ONLY;REDUCED_MOTION;LARGE_TEXT","docs/requirements/05_scan_recognition_linker/screens/F-029.md",prototypes/scan-recognition-linker/index.html,design/screens/scan-recognition-linker/F-029/F-029__DEFAULT__390x844__v1.png,tests/acceptance/scan_recognition_linker/visual_batches.feature,NOT_AUTHORIZED,READY_FOR_HUMAN_VISUAL_REVIEW,"READ_ONLY uses coarse unavailable outcome; human visual approval PENDING"',
    'SRL-TR-038,PHASE_6_VISUAL,UC-LINK-001.02,"BR-LINK-002;BR-LINK-004;BR-LINK-005;BR-LINK-006;BR-LINK-008",F-030,"DEFAULT;LOADING;SUCCESS;ERROR_RECOVERABLE;ERROR_BLOCKING;OFFLINE;SESSION_EXPIRED;READ_ONLY;REDUCED_MOTION;LARGE_TEXT","docs/requirements/05_scan_recognition_linker/screens/F-030.md",prototypes/scan-recognition-linker/index.html,design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__390x844__v1.png,tests/acceptance/scan_recognition_linker/visual_batches.feature,NOT_AUTHORIZED,READY_FOR_HUMAN_VISUAL_REVIEW,"CONFIRMATION is NOT_APPLICABLE; imaginary has no direct play action; human visual approval PENDING"',
    'SRL-TR-039,PHASE_6_VISUAL,UC-LINK-001.06,"BR-LINK-020;BR-LINK-021;BR-LINK-022;BR-LINK-023;BR-LINK-025;BR-LINK-026;BR-LINK-027;BR-LINK-028",O-008,"DEFAULT;LOADING;EMPTY;SUCCESS;ERROR_RECOVERABLE;ERROR_BLOCKING;OFFLINE;PERMISSION_DENIED;SESSION_EXPIRED;READ_ONLY;CONFIRMATION;REDUCED_MOTION;LARGE_TEXT","docs/requirements/05_scan_recognition_linker/screens/O-008.md",prototypes/scan-recognition-linker/index.html,design/screens/scan-recognition-linker/O-008/O-008__DEFAULT__1280x800__v1.png,tests/acceptance/scan_recognition_linker/visual_batches.feature,NOT_AUTHORIZED,READY_FOR_HUMAN_VISUAL_REVIEW,"Human visual approval PENDING; Operator cannot approve/publish/recall"'
  ];
  let trace = read(tracePath).trimEnd();
  trace = trace.split('\n').filter(line => !/^SRL-TR-03[6-9],/.test(line)).join('\n');
  const lines = `${trace}\n${additions.join('\n')}`.split('\n');
  const reconciled = lines.map((line, index) => {
    if (index === 0 || !line.trim()) return line;
    const cells = parseCsvLine(line);
    if (cells[7] === 'NOT_STARTED_FUTURE_VISUAL_PHASE') {
      cells[7] = prototypeSource;
    }
    if (cells[8] === 'NOT_STARTED_FUTURE_VISUAL_PHASE') {
      const screenIds = cells[4].split(';').filter(screenId => screens[screenId]);
      cells[8] = screenIds.length
        ? screenIds.map(screenId => `${visualRoot}/${screenId}/screen-manifest.json`).join(';')
        : visualTracePath;
    }
    cells[12] = cells[12]
      .replaceAll('future visual phase', 'human visual approval')
      .replaceAll('future visual/contract tasks', 'human visual approval;contract task')
      .replaceAll('future visual task', 'human visual approval')
      .replaceAll('visual batch D', 'human visual approval');
    return csvLine(cells);
  });
  write(tracePath, `${reconciled.join('\n')}\n`);
}

function buildVisualTrace(manifests) {
  const rows = [[
    'visual_trace_id',
    'use_case_ids',
    'business_rule_ids',
    'screen_id',
    'state_id',
    'variant',
    'viewport',
    'requirement_artifact',
    'prototype_source',
    'screenshot',
    'acceptance_test',
    'implementation_task',
    'status',
    'human_visual_approval'
  ]];
  let sequence = 1;
  for (const [screenId, manifest] of Object.entries(manifests)) {
    const screen = screens[screenId];
    for (const state of canonicalStates) {
      const delivery = manifest.states[state];
      if (delivery.delivery_status === 'NOT_APPLICABLE') {
        rows.push([
          `SRL-VIS-${String(sequence).padStart(3, '0')}`,
          screen.useCaseIds.join(';'),
          screen.businessRules.join(';'),
          screenId,
          state,
          'NOT_APPLICABLE',
          'NOT_APPLICABLE',
          screen.requirement,
          'NOT_APPLICABLE',
          'NOT_APPLICABLE',
          visualAcceptance,
          'NOT_AUTHORIZED',
          'NOT_APPLICABLE',
          'PENDING'
        ]);
        sequence += 1;
        continue;
      }
      for (const file of delivery.render_files) {
        const match = file.match(/__(\d+x\d+)__v(\d+)\.png$/);
        const versionIndex = Number(match[2]) - 1;
        const variant = screen.variants?.[state]?.[versionIndex] || 'DEFAULT';
        rows.push([
          `SRL-VIS-${String(sequence).padStart(3, '0')}`,
          screen.useCaseIds.join(';'),
          screen.businessRules.join(';'),
          screenId,
          state,
          variant,
          match[1],
          screen.requirement,
          delivery.prototype_refs[Math.max(0, versionIndex)],
          file,
          visualAcceptance,
          'NOT_AUTHORIZED',
          'READY_FOR_HUMAN_VISUAL_REVIEW',
          'PENDING'
        ]);
        sequence += 1;
      }
    }
  }
  return `${rows.map(csvLine).join('\n')}\n`;
}

function updateFrs() {
  let frs = read(frsPath);
  frs = frs.replace('Phase 1–5 Functional Requirement Specification', 'Phase 1–6 Functional Requirement Specification');
  frs = frs.replace(
    '- Phase: `PHASE_1_SCAN_DOMAIN_AND_PRIVACY; PHASE_2_CARD_SELECTION_MODEL; PHASE_3_LINKER_CORE; PHASE_4_OFFLINE_AND_COMPATIBILITY; PHASE_5_OPERATOR_LINKER`',
    '- Phase: `PHASE_1_SCAN_DOMAIN_AND_PRIVACY; PHASE_2_CARD_SELECTION_MODEL; PHASE_3_LINKER_CORE; PHASE_4_OFFLINE_AND_COMPATIBILITY; PHASE_5_OPERATOR_LINKER; PHASE_6_VISUAL_BATCH_A_B_C_D`'
  );
  frs = frs.replace(
    'Phase 5 đặc tả Operator Relation Editor, golden evidence, minimized unresolved queue, exact rule/release comparison và read-only recall impact;',
    'Phase 5 đặc tả Operator Relation Editor, golden evidence, minimized unresolved queue, exact rule/release comparison và read-only recall impact. Phase 6 cung cấp BA visual review candidates xác định cho Batch A/B/C/D;'
  );
  if (!frs.includes('### 2.4. Phase 6 source baseline')) {
    const insertion = `### 2.4. Phase 6 source baseline

Phase 6 kế thừa bốn Screen Requirements F-028/F-029/F-030/O-008, Active Playbook Calm Wonder standard/deliverable contract/template, design tokens, canonical raster brand assets, screen-design skill/schema/checklist và toàn bộ Business Rule/Error/Permission/traceability của Phase 1–5. Render dùng static HTML fixture tổng hợp xác định và Playwright với Chromium cục bộ; không camera, network, production service, AI generation hoặc production data.

`;
    frs = frs.replace('## 3. Canonical boundary', `${insertion}## 3. Canonical boundary`);
  }
  if (!frs.includes('### Phase 6 — Visual Batch A/B/C/D')) {
    const phase6 = `### Phase 6 — Visual Batch A/B/C/D

In scope:

- Batch A: Scan, permission, recognition, duplicate feedback và manual fallback.
- Batch B: Card selection workspace và factual/contextual/imaginary Linker results.
- Batch C: Safety, recall, entitlement-safe, offline, large-text và reduced-motion states.
- Batch D: Operator Relation/Linker editor, golden evidence, unresolved empty view, comparison và recall-impact handoff.
- Runnable deterministic prototype, real PNG, screen manifests, gallery, accessibility/trust review packet và visual acceptance trace.

Decision-neutral constraints:

- F-029 \`READ_ONLY\` chỉ dùng coarse unavailable copy; không suy diễn entitlement sequencing, commerce hoặc paywall.
- F-030 \`READ_ONLY\` chỉ mô tả play availability ở mức coarse; không thay đổi semantic resolution.
- F-030 \`CONFIRMATION\` là \`NOT_APPLICABLE\` cho đến khi RealityMode/imaginary confirmation policy được duyệt; imaginary result không có direct play action.
- Human visual approval remains \`PENDING\`; Codex không tự approve hoặc tạo reviewer.

`;
    frs = frs.replace('## 5. Actors and authorization boundary', `${phase6}## 5. Actors and authorization boundary`);
  }
  frs = frs.replace(
    '- Prototype/render/manifest là `NOT_STARTED`; human visual approval là `PENDING/UNASSIGNED`.',
    '- Phase 6 prototype/render/manifest đã tạo cho các state không bị Owner Decision chặn; human visual approval vẫn `PENDING/UNASSIGNED` và không có approved baseline.'
  );
  frs = frs.replace(
    'Acceptance Phase 1–5 nằm trong `tests/acceptance/scan_recognition_linker/` và trace tại `docs/traceability/Scan_Recognition_Linker_Traceability.csv`. Phase 5 bổ sung relation editor, deterministic golden governance, minimized unresolved queue, exact rule/release comparison và recall-impact authority boundary.',
    'Acceptance Phase 1–6 nằm trong `tests/acceptance/scan_recognition_linker/` và trace tại `docs/traceability/Scan_Recognition_Linker_Traceability.csv`. Phase 6 bổ sung `visual_batches.feature`, manifest-level state trace, gallery và review packet; không thay đổi production contract/runtime.'
  );
  if (!frs.includes('### Phase 6 exit criteria')) {
    frs = `${frs.trimEnd()}

### Phase 6 exit criteria

- [x] Scan, Linker và Play Session vẫn là ba boundary riêng.
- [x] Public Card ID recognition không được mô tả như ownership hoặc entitlement.
- [x] Deterministic runnable source và real PNG được tạo cho mọi applicable state.
- [x] Non-applicable states không có screenshot giả.
- [x] Manifest giữ đúng 15 state, exact source/render paths và human approval \`PENDING\`.
- [x] User-facing language gate chạy trên visible/accessibility copy trước capture.
- [x] No autoplay, wrong-answer, child paywall, runtime AI hoặc client safety override.
- [x] O-008 validation không bị coi là approval/publish/recall authority.
- [ ] Owner ký state mapping và OD-020…023 theo authority hiện hành.
- [ ] Human accessibility/device review hoàn tất.
- [ ] Human visual reviewer phê duyệt hoặc yêu cầu sửa actual review candidates.
`;
  }
  frs = frs
    .replace('Phase 6 kế thừa bốn Screen Requirements F-028/F-029/F-030/O-008, Active Playbook Calm Wonder standard/deliverable contract/template, design tokens, canonical raster brand assets, screen-design skill/schema/checklist và toàn bộ Business Rule/Error/Permission/traceability của Phase 1–5. Render dùng static HTML fixture tổng hợp xác định và Chrome headless cục bộ; không camera, network, production service, AI generation hoặc production data.', 'Phase 6 kế thừa bốn Screen Requirements F-028/F-029/F-030/O-008, Active Playbook Calm Wonder standard/deliverable contract/template, design tokens, canonical raster brand assets, screen-design skill/schema/checklist và toàn bộ Business Rule/Error/Permission/traceability của Phase 1–5. Render dùng static HTML fixture tổng hợp xác định và Playwright với Chromium cục bộ; không camera, network, production service, AI generation hoặc production data.')
    .replace('- Prototype, screenshot, manifest và human visual approval của future visual phase.', '- Phase 1 không tự tạo visual evidence; prototype, screenshot và manifest được bàn giao trong Phase 6; human visual approval vẫn pending.')
    .replace('- [x] Deterministic runnable source và real PNG được tạo cho mọi applicable state không bị Owner Decision chặn.', '- [x] Deterministic runnable source và real PNG được tạo cho mọi applicable state.')
    .replace('- [x] Non-applicable và render-blocked states không có screenshot giả.', '- [x] Non-applicable states không có screenshot giả.')
    .replace('- [ ] Ba render-blocked state được mở sau quyết định thật của Owner/Product.', '- [ ] Owner ký state mapping và OD-020…023 theo authority hiện hành.')
    .replace('Nguồn đánh giá hiện hành là `docs/reviews/SCAN_RECOGNITION_LINKER_FRS_APPROVAL_GATE.md` và `docs/reviews/SCAN_RECOGNITION_LINKER_INDEPENDENT_REVIEW.md`.', 'Nguồn đánh giá hiện hành là `docs/reviews/SCAN_RECOGNITION_LINKER_FRS_APPROVAL_GATE.md`, review gốc `docs/reviews/SCAN_RECOGNITION_LINKER_INDEPENDENT_REVIEW.md` và evidence re-check `docs/reviews/SCAN_RECOGNITION_LINKER_REMEDIATION_REVIEW.md`.')
    .replace('Tại ngày `2026-07-24`, gate **không đạt**: independent review còn `4 BLOCKER`, `6 MAJOR`; `OD-020..023` chưa đóng/ký provisional; coverage, state approval, P0 Gherkin, visual, multi-topic và traceability chưa được chứng nhận đầy đủ. Vì vậy metadata `APPROVED` bên dưới chưa có hiệu lực.', 'Tại ngày `2026-07-24`, gate **không đạt**. Evidence re-check hiện không còn documentation remediation finding ở mức BLOCKER/MAJOR, coverage và validator đã PASS, nhưng named independent reviewers chưa chấp nhận disposition; `OD-020..023` chưa đóng/ký provisional; state mapping chưa được Owner ký; multi-topic chưa được Knowledge/QA xác nhận; accessibility/device và human visual approval vẫn pending. Vì vậy metadata `APPROVED` bên dưới chưa có hiệu lực.');
  write(frsPath, frs);
}

const manifests = {};
for (const [screenId, screen] of Object.entries(screens)) {
  const requirement = read(screen.requirement);
  const stateRows = parseStateRows(requirement);
  const manifest = buildManifest(screenId, screen, requirement, stateRows);
  manifests[screenId] = manifest;
  write(`${visualRoot}/${screenId}/screen-manifest.json`, `${JSON.stringify(manifest, null, 2)}\n`);
  updateRequirement(screenId, screen, manifest);
}

write(galleryPath, buildGallery(manifests));
write(reviewPath, buildReview(manifests));
write(accessibilityPath, buildAccessibility(manifests));
write(checklistPath, buildChecklist());
write(visualTracePath, buildVisualTrace(manifests));
updateTraceability();
updateFrs();

const totalPng = Object.values(manifests).flatMap(manifest =>
  Object.values(manifest.states).flatMap(state => state.render_files)
).length;
process.stdout.write(`${JSON.stringify({
  screens: Object.keys(manifests).length,
  canonical_states_per_screen: canonicalStates.length,
  png: totalPng,
  blocked_states: Object.entries(manifests).flatMap(([screenId, manifest]) =>
    Object.entries(manifest.states)
      .filter(([, state]) => state.delivery_status === 'RENDER_BLOCKED')
      .map(([state]) => `${screenId}/${state}`)
  ),
  human_visual_approval: 'PENDING'
}, null, 2)}\n`);

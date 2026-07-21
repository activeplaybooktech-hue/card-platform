const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..', '..');
const reqDir = path.join(root, 'docs', 'requirements', '02_ownership_entitlement');

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') {
        field += '"';
        i += 1;
      } else if (ch === '"') {
        quoted = false;
      } else {
        field += ch;
      }
    } else if (ch === '"') {
      quoted = true;
    } else if (ch === ',') {
      row.push(field);
      field = '';
    } else if (ch === '\n') {
      row.push(field.replace(/\r$/, ''));
      if (row.some((value) => value !== '')) rows.push(row);
      row = [];
      field = '';
    } else {
      field += ch;
    }
  }
  if (field !== '' || row.length > 0) {
    row.push(field);
    rows.push(row);
  }
  const headers = rows.shift();
  return { headers, records: rows.map((values) => Object.fromEntries(headers.map((header, index) => [header, values[index] ?? '']))) };
}

function writeCsv(filename, headers, records) {
  const quote = (value) => `"${String(value ?? '').replaceAll('"', '""')}"`;
  const output = [headers.join(','), ...records.map((record) => headers.map((header) => quote(record[header])).join(','))].join('\n') + '\n';
  fs.writeFileSync(filename, output, { encoding: 'utf8' });
}

function updateCsv(name, transform) {
  const filename = path.join(reqDir, name);
  const parsed = parseCsv(fs.readFileSync(filename, 'utf8'));
  const records = parsed.records.map((record) => transform({ ...record }));
  writeCsv(filename, parsed.headers, records);
  return records.length;
}

const ownerReferenceReplacements = new Map([
  ['Recall workflow and compensation deferred Phase 2', 'OE-ODG-019 approved; OE-ODG-021 provisional signed'],
  ['Future API response contract', 'OE-ODG-011 approved'],
  ['Phase 2 transition policies', 'OE-ODG-003;OE-ODG-008;OD-016 approved'],
  ['Support workflow deferred Phase 2', 'OE-ODG-020 approved'],
  ['Transfer/support deferred Phase 2', 'OD-015;OE-ODG-020 approved'],
  ['OD-016; Phase 2', 'OD-016;OE-ODG-012;OE-ODG-013 approved'],
  ['Recall workflow deferred Phase 2', 'OE-ODG-019;OE-ODG-021 signed'],
  ['Implementation and OD-016 details', 'OD-016 approved; ownership-entitlement-1.2 candidate'],
  ['Clock/tamper action decision', 'OD-016;OE-ODG-013 approved'],
  ['Recall approval authority', 'OE-ODG-021 provisional signed'],
  ['Replacement policy', 'OE-ODG-019;OE-ODG-020 approved'],
  ['Gift expiry/revoke policy Phase 2', 'OE-ODG-015 approved'],
  ['OE-ODG-003 approved no silent auto-grant; OE-ODG-004 credential policy open', 'OE-ODG-003;OE-ODG-004 approved'],
  ['OE-ODG-003 approved; OE-ODG-008 open', 'OE-ODG-003;OE-ODG-008 approved'],
  ['Support/source policy Phase 2', 'OE-ODG-020 approved'],
  ['OE-ODG-008 Co-admin denied while open; OD-016 offline propagation', 'OE-ODG-008;OD-016 approved; Co-admin read/propose only and owner confirms'],
  ['Recall authority/severity decision', 'OE-ODG-019 approved; OE-ODG-021 provisional signed'],
  ['Chargeback/fraud behavior Phase 2', 'OE-ODG-018 approved'],
  ['Support adjustment policy Phase 2', 'OE-ODG-020 approved'],
  ['Refund/fraud policy Phase 2', 'OD-012;OE-ODG-017;OE-ODG-018 approved'],
  ['Chargeback/fraud/support policy Phase 2', 'OE-ODG-018;OE-ODG-020 approved'],
  ['OD-012; refund policy Phase 2', 'OD-012;OE-ODG-017 approved'],
  ['OD-012; refund after activation Phase 2', 'OD-012;OE-ODG-017 approved'],
  ['Recall replacement policy', 'OE-ODG-019;OE-ODG-021 provisional signed'],
  ['retention', 'OD-041;OE-ODG-006 signed'],
]);

function normalizeOwnerReference(value) {
  let result = ownerReferenceReplacements.get(value) ?? value;
  result = result
    .replace(/(?:OE-)+ODG-/g, 'OE-ODG-')
    .replace(/(^|[;, ])ODG-/g, '$1OE-ODG-')
    .replaceAll('policy unresolved', 'policy approved')
    .replaceAll('decision pending', 'decision signed')
    .replaceAll('pending module contract', 'versioned candidate contract')
    .replaceAll('pending', 'signed');
  return result;
}

const provisionalIds = new Set(['OD-007', 'OD-008', 'OD-009', 'OD-010', 'OD-011', 'OD-013', 'OD-038', 'OD-041', 'OE-ODG-021']);
function signedStatus(ownerDecision, approved = 'APPROVED_REQUIREMENT_BASELINE') {
  const tokens = String(ownerDecision).split(/[;, ]+/).map((token) => token.trim());
  return tokens.some((token) => provisionalIds.has(token)) ? 'PROVISIONAL_SIGNED_DEPENDENCY' : approved;
}

const refundRulePatches = {
  'BR-SUB-009': {
    title: 'Biện pháp khắc phục là adjustment',
    statement: 'Biện pháp khắc phục hoặc correction bắt buộc đối với subscription tạo MandatoryRemedyAdjustment và ledger mới; không có voluntary-refund command và không update đè source.',
    rationale: 'Giữ audit tài chính và bảo toàn owned core ngoài exact approved effect.',
  },
  'BR-REFUND-001': {
    group: 'MandatoryRemedy', title: 'Chỉ trusted source tạo adjustment',
    statement: 'Entitlement effect của biện pháp khắc phục, correction hoặc chargeback chỉ đến từ Commerce/Legal/reconciliation source đã xác minh; report hoặc client redirect không thay quyền.',
  },
  'BR-REFUND-002': {
    group: 'MandatoryRemedy', title: 'Financial fact idempotent',
    statement: 'Verified source/adjustment áp dụng đúng một lần và replay trả committed outcome; không double money hoặc right effect.',
  },
  'BR-REFUND-003': {
    group: 'MandatoryRemedy', title: 'Không có voluntary refund',
    statement: 'Consumer v1 không cung cấp voluntary/change-of-mind refund. Biện pháp khắc phục bắt buộc trước hoặc sau activation chỉ áp dụng exact effect từ quyết định Commerce/Legal đã xác minh.',
  },
  'BR-REFUND-004': {
    group: 'MandatoryRemedy', title: 'Adjustment append-only',
    statement: 'Mandatory remedy, reversal, chargeback và correction tạo MandatoryRemedyAdjustment/ledger entry mới; không sửa lịch sử.',
  },
  'BR-REFUND-005': {
    group: 'MandatoryRemedy', title: 'Pending verified remedy chặn conflict',
    statement: 'Verified remedy hoặc chargeback pending phải chặn transfer/adjustment xung đột theo state/version matrix; customer report đơn thuần không chặn quyền.',
  },
  'BR-REFUND-006': { group: 'MandatoryRemedy', title: 'Chargeback có review và appeal' },
  'BR-REFUND-007': {
    group: 'MandatoryRemedy', title: 'Không xóa ownership history',
    statement: 'Mandatory remedy hoặc chargeback không xóa OwnershipRight provenance, ledger hoặc audit; exact state/effect đến từ verified decision.',
  },
  'BR-REFUND-008': {
    group: 'MandatoryRemedy', title: 'Agent và Support không trực tiếp áp dụng',
    statement: 'Agent không đề xuất như người thật, phê duyệt hoặc áp dụng; Support chỉ proposal/escalation và không tự áp dụng financial/right effect.',
  },
  'BR-REFUND-009': { group: 'MandatoryRemedy', title: 'Effect và audit atomic' },
  'BR-REFUND-010': { group: 'MandatoryRemedy', title: 'Correction là entry mới' },
};

const counts = {};
counts.businessRules = updateCsv('Business_Rules.csv', (row) => {
  if (refundRulePatches[row.rule_id]) Object.assign(row, refundRulePatches[row.rule_id]);
  row.owner_decision = normalizeOwnerReference(row.owner_decision);
  if (row.status.startsWith('INHERITED')) row.status = 'INHERITED_CANONICAL';
  else row.status = signedStatus(row.owner_decision);
  return row;
});

const eventByMachine = {
  OWNERSHIP_RIGHT: 'OwnershipRightStateChanged',
  PACK_INSTANCE: 'PackActivationCredentialStateChanged',
  HOUSEHOLD_ACCESS_GRANT: 'HouseholdAccessGrantStateChanged',
  SUBSCRIPTION: 'SubscriptionStateChanged',
  OFFLINE_LICENSE: 'OfflineLicenseStateChanged',
  OWNERSHIP_TRANSFER: 'OwnershipTransferStateChanged',
  GIFT_CLAIM: 'GiftStateChanged',
  MANDATORY_REMEDY_ADJUSTMENT: 'MandatoryRemedyAdjustmentRecorded',
  RECALL: 'RecallSuperseded',
  SUPPORT_ADJUSTMENT: 'SupportAdjustmentStateChanged',
};

function transformMandatoryRemedyTransition(row) {
  row.state_machine = 'MANDATORY_REMEDY_ADJUSTMENT';
  const transitionKey = `${row.from_state}:${row.trigger}:${row.to_state}`;
  const patches = {
    'NONE:request_refund:REQUESTED': {
      from_state: 'NONE', trigger: 'register_verified_remedy', to_state: 'VERIFIED',
      authorized_actor: 'ALLOWLISTED_COMMERCE_WORKFLOW|ALLOWLISTED_LEGAL_WORKFLOW',
      guard_condition: 'Signed mandatory-remedy decision or reconciled financial correction; exact order/source/effect and approval versions verified; customer report alone is insufficient',
      side_effects: 'Create append-only MandatoryRemedyAdjustment; record verified source and approvals; no effect until apply; append audit',
      invalid_transition_behavior: '403 MANDATORY_REMEDY_NOT_VERIFIED; no right or money effect',
    },
    'REQUESTED:verify_financial_source:VERIFIED': {
      from_state: 'NONE', trigger: 'register_verified_chargeback', to_state: 'PENDING',
      authorized_actor: 'ALLOWLISTED_COMMERCE_WORKFLOW',
      guard_condition: 'Authentic provider chargeback fact; amount/currency/order match; replay and signature verified',
      side_effects: 'Open bounded chargeback review; append audit; apply no irreversible entitlement effect',
      invalid_transition_behavior: '403 MANDATORY_REMEDY_SOURCE_UNVERIFIED; reject and alert reconciliation',
    },
    'VERIFIED:submit_provider_refund:PENDING': {
      trigger: 'submit_approved_financial_correction',
      guard_condition: 'Verified mandatory decision and external correction accepted; exact effect and approvals fixed',
      side_effects: 'Record pending trusted workflow; block conflicting transfer; append audit',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; return current authorized state',
    },
    'REQUESTED:reject_refund:REJECTED': {
      from_state: 'VERIFIED', trigger: 'decline_entitlement_effect',
      authorized_actor: 'ALLOWLISTED_DUAL_CONTROL_WORKFLOW',
      guard_condition: 'Verified financial correction requires no entitlement mutation or approval denies the proposed effect',
      side_effects: 'Record reason and appeal path; no right effect; append audit',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; return current authorized state',
    },
    'VERIFIED:reject_refund:REJECTED': {
      from_state: 'PENDING', trigger: 'confirm_no_entitlement_effect',
      authorized_actor: 'ALLOWLISTED_COMMERCE_WORKFLOW|ALLOWLISTED_DUAL_CONTROL_WORKFLOW',
      guard_condition: 'Reconciliation or approved review confirms no entitlement effect',
      side_effects: 'Close pending adjustment without changing rights; append audit',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; no duplicate close',
    },
    'PENDING:complete_refund:COMPLETED': {
      trigger: 'apply_verified_remedy',
      authorized_actor: 'ALLOWLISTED_ENTITLEMENT_SERVICE',
      guard_condition: 'Authentic completed correction; exact approved entitlement effect and current resource versions verified',
      side_effects: 'Apply exact MandatoryRemedyAdjustment and source/right effects; append ledger/audit/outbox atomically',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; no partial effect',
    },
    'PENDING:reject_or_fail_refund:REJECTED': {
      trigger: 'fail_external_correction',
      guard_condition: 'Provider/reconciliation confirms terminal failure or approved cancellation',
      side_effects: 'Record terminal outcome; keep rights unchanged; append audit',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; return current state',
    },
    'COMPLETED:reverse_adjustment:REVERSED': {
      guard_condition: 'Verified reversal/correction and approved exact right effect; original entry immutable',
      side_effects: 'Append linked correction; apply exact approved source effect; append ledger/audit/outbox',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; no history rewrite',
    },
  };
  Object.assign(row, patches[transitionKey]);
  return row;
}

counts.transitions = updateCsv('State_Transitions.csv', (row) => {
  if (row.state_machine === 'REFUND_ADJUSTMENT') row = transformMandatoryRemedyTransition(row);
  if (row.state_machine === 'GIFT_CLAIM' && row.trigger === 'open_exposed_secret_dispute') {
    row.guard_condition = 'Privacy-safe case intake; the gift claim is contested and no terminal claim outcome has committed.';
  }
  if (row.event === 'PackActivated existing event requires compatibility review') row.event = 'PackActivated';
  if (row.state_machine === 'OWNERSHIP_RIGHT' && row.trigger === 'complete_refund_before_activation') {
    Object.assign(row, {
      trigger: 'cancel_unconsumed_source_by_mandatory_remedy', to_state: 'REVOKED',
      authorized_actor: 'ALLOWLISTED_ENTITLEMENT_SERVICE',
      guard_condition: 'Verified mandatory remedy cancels the unconsumed source before activation; exact approval and source versions match',
      side_effects: 'Append mandatory-remedy and REVOKE ledger/audit; ensure no active grant or license',
      event: 'OwnershipRightStateChanged',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; no partial effect',
    });
  }
  if (row.state_machine === 'OWNERSHIP_RIGHT' && row.trigger === 'complete_refund_after_activation') {
    Object.assign(row, {
      trigger: 'suspend_by_verified_mandatory_remedy', to_state: 'SUSPENDED',
      authorized_actor: 'ALLOWLISTED_DUAL_CONTROL_WORKFLOW',
      guard_condition: 'Verified mandatory decision explicitly requires bounded suspension; independent approval and source/right versions match',
      side_effects: 'Suspend only approved capability/source effects; preserve owned provenance and append corrective ledger/audit',
      event: 'OwnershipRightStateChanged',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; keep current right',
    });
  }
  if (row.state_machine === 'SUBSCRIPTION' && row.trigger === 'complete_refund') {
    Object.assign(row, {
      trigger: 'terminate_by_verified_mandatory_correction', to_state: 'TERMINATED',
      guard_condition: 'Verified mandatory correction explicitly terminates the subscription source; exact approvals and versions match',
      side_effects: 'Terminate subscription source; preserve independently owned core; append MandatoryRemedyAdjustment and ledger/audit',
      event: 'SubscriptionStateChanged',
      invalid_transition_behavior: '409 MANDATORY_REMEDY_STATE_CONFLICT; preserve current source',
    });
  }
  row.owner_decision = normalizeOwnerReference(row.owner_decision)
    .replaceAll('Payment/grant timing and provider decisions', 'OE-ODG-016;OD-010;OD-011 signed')
    .replaceAll('commerce decisions', 'OD-010;OD-011 signed')
    .replaceAll('Provider/renewal policy', 'OE-ODG-016 approved')
    .replaceAll('recent-auth mapping', 'OE-ODG-010 approved');
  if (!row.event || row.event.includes('GAP') || row.event.includes('candidate')) row.event = eventByMachine[row.state_machine];
  row.event = row.event.replace('OwnershipSuspended', 'OwnershipRightStateChanged')
    .replace('OwnershipReinstated', 'OwnershipRightStateChanged')
    .replace('OwnershipRevoked', 'OwnershipRightStateChanged')
    .replace('OwnershipRefunded', 'OwnershipRightStateChanged')
    .replace('OwnershipRetired', 'OwnershipRightStateChanged')
    .replace('SubscriptionCreated', 'SubscriptionStateChanged')
    .replace('SubscriptionPastDue', 'SubscriptionStateChanged')
    .replace('SubscriptionGraceStarted', 'SubscriptionStateChanged')
    .replace('SubscriptionCancellationScheduled', 'SubscriptionStateChanged')
    .replace('SubscriptionRenewed', 'SubscriptionStateChanged')
    .replace('SubscriptionExpired', 'SubscriptionStateChanged')
    .replace('SubscriptionRefunded', 'SubscriptionStateChanged')
    .replace('SubscriptionTerminated', 'SubscriptionStateChanged')
    .replace(/ \[EVENT GAP\]/g, '');
  row.status = signedStatus(row.owner_decision);
  return row;
});

counts.merge = updateCsv('Effective_Entitlement_Merge_Matrix.csv', (row) => {
  if (row.matrix_row === 'OE-MRG-004') row.expiry_or_revocation = 'PAST_DUE enters the signed 7-day grace window; EXPIRED contributes no subscription allow while independently owned digital core remains.';
  if (row.matrix_row === 'OE-MRG-005') row.expiry_or_revocation = 'Server-derived TTL ends local allow: owned 30 days, shared 14 days, subscription 7 days and active safety-sensitive scope at most 72 hours; online revalidation observes revoke/version changes.';
  if (row.matrix_row === 'OE-MRG-010') {
    row.preconditions = 'Gift source is valid for 30 days; recipient is a bound adult PersonAccount; claim has not committed.';
    row.expiry_or_revocation = 'Unclaimed gift expires at 30 days; purchaser may revoke before committed claim; neither state grants recipient capability.';
  }
  if (row.matrix_row === 'OE-MRG-011') {
    row.preconditions = 'B2B, school and organization ownership are explicitly outside the consumer v1 baseline.';
    row.expiry_or_revocation = 'A future separately approved B2B contract must define lifecycle, custody and expiry.';
    row.status = 'EXPLICITLY_OUT_OF_SCOPE';
  } else {
    row.status = signedStatus(row.owner_decisions, row.status === 'REQUIRED_CONTRACT_TEST' ? 'REQUIRED_CONTRACT_TEST' : 'APPROVED_REQUIREMENT_BASELINE');
  }
  return row;
});

counts.data = updateCsv('Data_Impact_Matrix.csv', (row) => {
  const patches = {
    OwnershipRight: {
      lifecycle: 'PENDING;ACTIVE;SUSPENDED;TRANSFER_PENDING;TRANSFERRED;REVOKED;RETIRED',
      source_of_truth: 'Ownership & Entitlement 1.0 RC1 and candidate contract 1.2',
      implementation_note: 'Separate from HouseholdAccessGrant; a mandatory remedy applies only an exact verified effect and never deletes provenance.',
    },
    PackInstance: {
      owner_module: 'MOD-PHYSICAL manufacturing; MOD-ENT claim projection',
      source_of_truth: 'Physical Pack manufacturing contract plus MOD-ENT claim-state candidate 1.2',
      implementation_note: 'Public card ID never grants ownership; claim state changes only through the private credential workflow.',
    },
    PackActivationCredential: {
      owner_module: 'MOD-ENT credential lifecycle; MOD-PHYSICAL issuance reference',
      lifecycle: 'ISSUED;ACTIVE;CONSUMED;REVOKED;EXPIRED;REPLACED',
      source_of_truth: 'Ownership & Entitlement candidate contract 1.2',
    },
    GiftClaim: {
      owner_module: 'MOD-ENT claim lifecycle; MOD-COM trusted source',
      lifecycle: 'UNCLAIMED;OFFERED;CLAIM_PENDING;CLAIMED;REVOKED;EXPIRED;DISPUTED',
      source_of_truth: 'Ownership & Entitlement candidate contract 1.2',
    },
    OwnershipTransfer: {
      lifecycle: 'REQUESTED;VERIFIED;OFFERED;ACCEPTED;COMPLETED;CANCELLED;EXPIRED;REJECTED',
      source_of_truth: 'Ownership & Entitlement 1.0 RC1 and candidate contract 1.2',
      implementation_note: 'One self-service transfer per OwnershipRight per rolling 90 days; no ChildProfile, family, play or learning history is copied or exposed.',
    },
    OfflineLicense: {
      owner_module: 'MOD-ENT authorization; MOD-LICENSE signed artifact service',
      lifecycle: 'ISSUED;ACTIVE;EXPIRING;EXPIRED;REVOKED;REPLACED',
      source_of_truth: 'Ownership & Entitlement 1.0 RC1 and candidate contract 1.2',
      implementation_note: 'Maximum five registered devices per adult; server-derived TTL and versioned revoke; never creates ownership.',
    },
    RefundAdjustment: {
      concept: 'MandatoryRemedyAdjustment', stable_id: 'mandatory_remedy_adjustment_id',
      owner_module: 'MOD-COM/MOD-LEGAL trusted source; MOD-ENT exact effect',
      lifecycle: 'VERIFIED;PENDING;COMPLETED;REJECTED;REVERSED',
      source_of_truth: 'Verified mandatory decision or reconciliation fact plus Ownership & Entitlement candidate 1.2',
      implementation_note: 'No voluntary refund command; append-only and exact-effect only.',
    },
    Recall: {
      owner_module: 'MOD-SAFETY',
      lifecycle: 'DRAFT;APPROVED;ACTIVE;SUPERSEDED;RETIRED',
      source_of_truth: 'MOD-SAFETY signed author/independent-approver workflow per OE-ODG-021',
    },
  };
  if (patches[row.concept]) Object.assign(row, patches[row.concept]);
  row.owner_decisions = normalizeOwnerReference(row.owner_decisions);
  row.status = row.status === 'REFERENCE_ONLY' ? 'REFERENCE_CANONICAL' : signedStatus(row.owner_decisions);
  return row;
});

counts.permissions = updateCsv('Permission_Matrix_Delta.csv', (row) => {
  const patches = {
    'PERM-OE-003': {
      proposed_requirement: 'ALLOW ownership holder to create/revoke; R-COADMIN may read or propose but cannot apply; owner confirms every mutation.',
      recent_auth: 'Yes; server-side purpose/TTL mapping OE-ODG-010.',
      separation_of_duties: 'Co-admin proposal is inert until the OwnershipRight holder confirms.',
    },
    'PERM-OE-004': { recent_auth: 'Server-side purpose/TTL mapping; cancellation preserves access until period end.' },
    'PERM-OE-005': { recent_auth: 'Server-side participant-specific purpose/TTL; 30-day expiry.' },
    'PERM-OE-006': {
      proposed_requirement: 'ALLOW current owner request/cancel and bound adult recipient accept; one self-service transfer per OwnershipRight per rolling 90 days.',
      recent_auth: 'Yes for both adult intents; server-side purpose binding.',
    },
    'PERM-OE-007': {
      proposed_requirement: 'ALLOW through the bound-device workflow for an eligible effective entitlement and at most five registered devices per adult.',
      recent_auth: 'Device registration/recovery step-up; ordinary refresh revalidates signed source and revoke versions.',
    },
    'PERM-OE-008': {
      capability_or_command: 'Report order problem or read safe mandatory-remedy effect',
      current_permission: 'No normalized consumer operation',
      proposed_requirement: 'ALLOW privacy-safe report/case read; DENY voluntary refund and any direct ownership mutation.',
      recent_auth: 'Purpose-bound report submission; trusted service authentication for verified effects.',
      separation_of_duties: 'Commerce/Legal verifies; independent reviewer approves high-impact effect; entitlement workflow applies.',
      audit: 'Report, verification, decision, adjustment, correction and appeal.',
    },
    'PERM-OE-009': {
      capability_or_command: 'Read or propose HouseholdAccessGrant change',
      proposed_requirement: 'ALLOW own-Household safe read/proposal; DENY direct mutation; OwnershipRight holder must confirm.',
      recent_auth: 'Proposal may require purpose-bound auth; owner confirmation always uses the approved purpose.',
    },
    'PERM-OE-013': {
      proposed_requirement: 'ALLOW case-bound proposal; DENY direct grant/revoke/transfer/remedy/recall/application.',
    },
    'PERM-OE-014': {
      separation_of_duties: 'Mandatory for ownership-impacting action classes; proposer and approver must differ.',
    },
    'PERM-OE-019': {
      capability_or_command: 'Apply verified subscription or mandatory-remedy source facts',
      proposed_requirement: 'ALLOW signed/verified source facts only; no voluntary refund and no arbitrary ownership effect.',
    },
    'PERM-OE-020': {
      proposed_requirement: 'ALLOW exact signed artifact workflow with approved TTL/device/version limits.',
    },
    'PERM-OE-021': {
      proposed_requirement: 'ALLOW signed MOD-SAFETY fact only after independent approval; DENY self-approval and compensation invention.',
      separation_of_duties: 'MOD-SAFETY author and independent approver differ; service applies only an approved version.',
      owner_decision: 'OE-ODG-019;OE-ODG-021',
    },
  };
  if (patches[row.delta_id]) Object.assign(row, patches[row.delta_id]);
  row.owner_decision = normalizeOwnerReference(row.owner_decision);
  row.status = row.status === 'INHERITED_CANONICAL' ? 'INHERITED_CANONICAL' : signedStatus(row.owner_decision);
  return row;
});

counts.security = updateCsv('Security_Privacy_Control_Matrix.csv', (row) => {
  if (row.control_id === 'SEC-OE-004') row.mandatory_control = 'Case assignment, purpose binding, field allowlist, 90-day evidence retention by default and audited access; no direct ownership mutation.';
  if (row.control_id === 'SEC-OE-007') row.mandatory_control = 'Allow R-COADMIN safe read/proposal only; require the adult OwnershipRight holder to confirm every mutation from server-derived PersonAccount context.';
  if (row.control_id === 'SEC-OE-009') row.mandatory_control = 'Signed bounded artifact with server-derived TTL, maximum five devices per adult, device/member/child/source scope and monotonic authorization/revocation versions; signature always verified.';
  row.status = row.status === 'INHERITED_CANONICAL' ? 'INHERITED_CANONICAL' : signedStatus(row.owner_decisions, 'APPROVED_SECURITY_PRIVACY_BASELINE');
  return row;
});

const errorPatches = {
  REFUND_PENDING: {
    error_code: 'MANDATORY_REMEDY_PENDING', domain: 'MandatoryRemedy', title: 'Biện pháp khắc phục đang được xử lý',
    trigger_condition: 'A verified mandatory remedy or financial correction is pending; a customer report alone never enters this state.',
    user_message_vi: 'Biện pháp khắc phục đã xác minh đang được xử lý. Quyền hiện tại chỉ thay đổi khi có kết quả chính thức.',
    operator_or_system_action: 'Reconcile the trusted source; return authorized current state and block conflicting transfer only for the verified case.',
  },
  REFUND_NOT_ALLOWED: {
    error_code: 'MANDATORY_REMEDY_NOT_VERIFIED', domain: 'MandatoryRemedy', title: 'Chưa xác minh được biện pháp khắc phục',
    trigger_condition: 'A voluntary refund, client redirect, customer report or unapproved case attempts to create a financial or entitlement effect.',
    user_message_vi: 'Chưa thể xác minh yêu cầu này. Không có khoản tiền hoặc quyền sử dụng nào bị thay đổi. Bạn có thể báo vấn đề từ giao dịch của mình.',
    operator_or_system_action: 'Deny effect; create/read a privacy-safe order-problem case only; route mandatory legal or contractual remedy for verification.',
  },
  REFUND_SOURCE_UNVERIFIED: {
    error_code: 'MANDATORY_REMEDY_SOURCE_UNVERIFIED', domain: 'MandatoryRemedy', title: 'Chưa xác minh được nguồn điều chỉnh',
    trigger_condition: 'Signature, order, amount, currency, source version or approval evidence does not verify.',
    user_message_vi: 'Chưa thể xác minh việc điều chỉnh. Không có quyền nào bị thay đổi.',
    operator_or_system_action: 'Reject and quarantine source; reconcile through Commerce/Legal; never infer completion from redirect.',
  },
  REFUND_STATE_CONFLICT: {
    error_code: 'MANDATORY_REMEDY_STATE_CONFLICT', domain: 'MandatoryRemedy', title: 'Trạng thái điều chỉnh vừa thay đổi',
    trigger_condition: 'Verified remedy, correction or chargeback conflicts with current adjustment/resource version.',
    user_message_vi: 'Trạng thái xử lý vừa thay đổi. Hãy kiểm tra lại trước khi tiếp tục.',
    operator_or_system_action: 'Return authorized current version; retry the same intent idempotently or append a linked correction.',
  },
};
counts.errors = updateCsv('Error_Catalogue.csv', (row) => {
  if (errorPatches[row.error_code]) Object.assign(row, errorPatches[row.error_code]);
  row.owner_decision = normalizeOwnerReference(row.owner_decision)
    .replaceAll('Chargeback/fraud/support behavior Phase 2', 'OE-ODG-018;OE-ODG-020 approved')
    .replaceAll('Transfer policy Phase 2', 'OD-015;OE-ODG-014 approved')
    .replaceAll('Gift policy Phase 2', 'OE-ODG-015 approved');
  row.status = row.status.startsWith('INHERITED') ? 'INHERITED_CANONICAL' : signedStatus(row.owner_decision, 'APPROVED_ERROR_RECOVERY_BASELINE');
  return row;
});

const apiPatches = {
  'API-OE-010': {
    recent_auth: 'Server-side purpose/TTL mapping for cancellation and high-impact plan changes; client cannot assert completion.',
  },
  'API-OE-012': {
    recent_auth: 'Purpose-bound recipient claim authentication under the signed action matrix.',
  },
  'API-OE-016': {
    recent_auth: 'Device trust revalidation; signed step-up mapping for device registration or recovery.',
  },
  'API-OE-018': {
    capability: 'Read mandatory-remedy or chargeback entitlement effect',
    proposed_method_path: 'GET /v1/mandatory-remedy-adjustments/{adjustment_id}',
    response_requirements: 'Authorized coarse state; exact approved effect; next action; no provider payload or fraud detail.',
    errors: 'MANDATORY_REMEDY_NOT_VERIFIED;MANDATORY_REMEDY_STATE_CONFLICT;CHARGEBACK_REVIEW_REQUIRED',
  },
  'API-OE-019': {
    capability: 'Apply verified mandatory-remedy entitlement adjustment',
    proposed_method_path: 'POST /internal/v1/mandatory-remedy-adjustments',
    request_requirements: 'Signed trusted source; exact approved effect/version; independent approval when required; idempotency/correlation.',
    errors: 'MANDATORY_REMEDY_SOURCE_UNVERIFIED;MANDATORY_REMEDY_STATE_CONFLICT;SUPPORT_DUAL_APPROVAL_REQUIRED;AUDIT_WRITE_FAILED',
  },
  'API-OE-027': {
    capability: 'Report order problem or submit chargeback appeal',
    proposed_method_path: 'POST /v1/order-problems',
    request_requirements: 'Opaque own-order reference; issue category; bounded evidence references; idempotency/correlation; no refund amount command.',
    response_requirements: 'Opaque case; coarse state and next step; explicit statement that report alone changes neither money nor rights.',
    authorization: 'Affected adult customer; Support may open from an assigned masked case; no direct financial or entitlement authority.',
    errors: 'ORDER_PROBLEM_DUPLICATE;MANDATORY_REMEDY_NOT_VERIFIED;SUPPORT_EVIDENCE_INSUFFICIENT;RATE_LIMITED',
    compatibility_notes: 'New non-refund consumer command; mandatory remedy remains an internal trusted-source workflow.',
  },
};
counts.api = updateCsv('API_Gap_Matrix.csv', (row) => {
  if (apiPatches[row.api_capability_id]) Object.assign(row, apiPatches[row.api_capability_id]);
  row.status = 'CANDIDATE_CONTRACT_1_2';
  row.compatibility_notes = row.compatibility_notes
    .replaceAll('BA proposal only; ', '')
    .replaceAll('before any contract change', 'through the versioned 1.2 candidate')
    .replaceAll('pending decision', 'using the signed decision');
  return row;
});

counts.events = updateCsv('Event_Matrix.csv', (row) => {
  if (row.event_id === 'EV-OE-019') {
    row.event_name = 'MandatoryRemedyAdjustmentRecorded';
    row.trigger = 'Verified mandatory remedy/correction commit or linked reversal';
    row.minimal_payload = 'event_id;occurred_at;adjustment_ref;source_type;affected_source_ref;effect_category;state;version;correlation_id;schema_version';
  }
  row.schema_status = 'CANDIDATE_SCHEMA_1_2';
  row.owner_decisions = normalizeOwnerReference(row.owner_decisions);
  return row;
});

counts.traceability = (() => {
  const filename = path.join(root, 'docs', 'traceability', 'Ownership_Entitlement_Traceability.csv');
  const parsed = parseCsv(fs.readFileSync(filename, 'utf8'));
  const records = parsed.records.map((row) => {
    row.source_contracts = 'contracts/openapi/ownership-entitlement-1.2.yaml;contracts/schemas/events/ownership-entitlement/1.2;docs/requirements/02_ownership_entitlement/Contract_Compatibility_Analysis.md';
    row.current_api_event_data = 'Versioned 1.2 OpenAPI and event-schema candidates published; canonical runtime integration remains pending.';
    row.gherkin_status = row.subflow_id.startsWith('OE-SF-00') && Number(row.subflow_id.slice(-3)) >= 4
      ? 'tests/acceptance/02_ownership_entitlement/UC-ENT-001_phase2_lifecycles.feature'
      : 'tests/acceptance/02_ownership_entitlement/UC-ENT-001_ownership_entitlement.feature';
    row.visual_status = /F-0(18|19|20|21|22|23|25|45)/.test(row.screen_ids)
      ? 'P0_EVIDENCE_COMPLETE_HUMAN_REVIEW_PENDING'
      : 'NOT_APPLICABLE_TO_P0_VISUAL_BATCH';
    row.implementation_status = 'READY_FOR_IMPLEMENTATION;PRODUCTION_RUNTIME_NOT_PRESENT';
    row.coverage_status = 'REQUIREMENT_CONTRACT_ACCEPTANCE_COVERED';
    row.gaps = row.visual_status.includes('PENDING')
      ? 'Production runtime/migration/RLS/performance evidence and human visual review remain explicit release gates.'
      : 'Production runtime/migration/RLS/performance evidence remains an implementation gate; future non-P0 visual scope is separate.';
    row.owner_decisions = normalizeOwnerReference(row.owner_decisions);
    row.actors = row.actors.replace('R-COADMIN denied pending OE-ODG-008', 'R-COADMIN safe read/proposal; owner confirms mutation');
    row.business_rules = row.business_rules.replace('BR-REFUND-', 'BR-REFUND-');
    row.state_machines = row.state_machines.replace('REFUND_ADJUSTMENT', 'MANDATORY_REMEDY_ADJUSTMENT');
    row.error_codes = row.error_codes
      .replaceAll('REFUND_PENDING', 'MANDATORY_REMEDY_PENDING')
      .replaceAll('REFUND_NOT_ALLOWED', 'MANDATORY_REMEDY_NOT_VERIFIED')
      .replaceAll('REFUND_SOURCE_UNVERIFIED', 'MANDATORY_REMEDY_SOURCE_UNVERIFIED')
      .replaceAll('REFUND_STATE_CONFLICT', 'MANDATORY_REMEDY_STATE_CONFLICT');
    return row;
  });
  writeCsv(filename, parsed.headers, records);
  return records.length;
})();

process.stdout.write(`${JSON.stringify(counts, null, 2)}\n`);

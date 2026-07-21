const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const errors = [];
const check = (condition, message) => {
  if (!condition) errors.push(message);
};

function parseCsv(text) {
  text = text.replace(/^\uFEFF/, '');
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

function records(relativePath) {
  const rows = parseCsv(fs.readFileSync(path.join(root, relativePath), 'utf8'));
  const header = rows.shift();
  return rows.map((values) => Object.fromEntries(header.map((key, index) => [key, values[index] ?? ''])));
}

const openApiPath = path.join(root, 'contracts', 'openapi', 'platform-api-1.1.yaml');
const openApi = fs.readFileSync(openApiPath, 'utf8');
check(/^\s*version:\s*1\.1\.0\s*$/m.test(openApi), 'OpenAPI info.version must be 1.1.0');
check(openApi.includes('/v1/families/{familyId}/child-profiles:'), 'Nested child-profile collection path is missing');
check(openApi.includes('/v1/me/permissions:'), 'Permission projection path is missing');
check(openApi.includes('/v1/break-glass/grants:'), 'Break-glass path is missing');
check(openApi.includes('deprecated: true'), 'Legacy child-profile endpoint is not marked deprecated');

const operationIds = [...openApi.matchAll(/^\s+operationId:\s*([^\s#]+)\s*$/gm)].map((match) => match[1]);
check(operationIds.length > 0, 'No operationId values found');
check(new Set(operationIds).size === operationIds.length, 'Duplicate operationId found');

for (const match of openApi.matchAll(/\$ref:\s*['"]?#\/components\/([A-Za-z0-9_-]+)\/([A-Za-z0-9_.-]+)['"]?/g)) {
  const [, group, name] = match;
  check(openApi.includes(`  ${group}:`), `Referenced component group is missing: ${group}`);
  check(openApi.includes(`    ${name}:`), `Referenced component is missing: ${group}/${name}`);
}

const lines = openApi.split(/\r?\n/);
let currentPath = null;
for (let index = 0; index < lines.length; index += 1) {
  const pathMatch = lines[index].match(/^  (\/[^:]+):\s*$/);
  if (pathMatch) currentPath = pathMatch[1];
  if (!/^    post:\s*$/.test(lines[index])) continue;
  const block = [];
  for (let cursor = index + 1; cursor < lines.length; cursor += 1) {
    if (/^  \/[^:]+:\s*$/.test(lines[cursor]) || /^    (get|post|put|patch|delete|options|head):\s*$/.test(lines[cursor])) break;
    block.push(lines[cursor]);
  }
  const text = block.join('\n');
  check(text.includes('/IdempotencyKey'), `POST ${currentPath} is missing required Idempotency-Key parameter`);
  check(text.includes('/CommandCorrelationId'), `POST ${currentPath} is missing required X-Correlation-ID parameter`);
}

const errorRows = records('operations/Error_Catalogue.csv');
const errorCodes = errorRows.map((row) => row.error_code);
check(new Set(errorCodes).size === errorCodes.length, 'Error Catalogue contains duplicate error_code values');
for (const code of [
  'AUTH_OTP_EXPIRED', 'AUTH_OTP_REPLAYED', 'AUTH_RECOVERY_CONFLICT', 'DEVICE_ALREADY_REVOKED',
  'DEVICE_LIMIT_REACHED', 'FAMILY_INVITE_ALREADY_USED', 'FAMILY_INVITE_REVOKED',
  'FAMILY_LAST_OWNER_REQUIRED', 'IDEMPOTENCY_KEY_REUSED', 'SESSION_ALREADY_REVOKED',
  'SESSION_REVOKED', 'STALE_RESOURCE_VERSION', 'FAMILY_CHILD_SCOPE_INVALID',
]) {
  check(errorCodes.includes(code), `Published Identity/Household error is missing: ${code}`);
}

const requiredEvents = [
  'IdentityAccountChanged', 'AuthenticationFactorChanged', 'RecoveryChanged', 'HouseholdChanged',
  'HouseholdInviteChanged', 'MembershipChanged', 'ChildProfileChanged', 'DeviceTrustChanged', 'SessionRevoked',
];
const eventRows = records('contracts/Event_Catalogue.csv');
for (const eventName of requiredEvents) {
  const row = eventRows.find((candidate) => candidate.event_type === eventName);
  check(Boolean(row), `Event Catalogue entry is missing: ${eventName}`);
  if (!row) continue;
  const schemaPath = path.join(root, 'contracts', row.payload_schema);
  check(fs.existsSync(schemaPath), `${eventName} schema file is missing: ${row.payload_schema}`);
  if (!fs.existsSync(schemaPath)) continue;
  let schema;
  try {
    schema = JSON.parse(fs.readFileSync(schemaPath, 'utf8'));
  } catch (error) {
    errors.push(`${eventName} schema is invalid JSON: ${error.message}`);
    continue;
  }
  check(schema.$schema === 'https://json-schema.org/draft/2020-12/schema', `${eventName} must use JSON Schema 2020-12`);
  check(schema.additionalProperties === false, `${eventName} payload must deny unspecified fields`);
  const serialized = JSON.stringify(schema).toLowerCase();
  for (const forbidden of ['otp_value', 'invite_token', 'exact_date_of_birth', 'raw_risk', 'raw_integrity']) {
    check(!serialized.includes(forbidden), `${eventName} schema contains forbidden field ${forbidden}`);
  }
}

const transitionRows = records('contracts/state-transitions/identity-household-1.0.csv');
check(transitionRows.length >= 20, 'Identity/Household state-transition contract is unexpectedly small');
for (const machine of ['AUTH_SESSION', 'RECOVERY', 'HOUSEHOLD_INVITE', 'MEMBERSHIP', 'OWNER_TRANSFER', 'CHILD_PROFILE', 'DEVICE', 'ADULT_SESSION', 'BREAK_GLASS']) {
  check(transitionRows.some((row) => row.state_machine === machine), `State machine is missing: ${machine}`);
}
for (const row of transitionRows) {
  check(Boolean(row.authorized_actor), `${row.state_machine}/${row.trigger} has no authorized actor`);
  check(Boolean(row.guard_condition), `${row.state_machine}/${row.trigger} has no guard`);
  check(Boolean(row.invalid_transition_behavior), `${row.state_machine}/${row.trigger} has no invalid-transition behavior`);
}

if (errors.length) {
  console.error(`Contract validation failed with ${errors.length} error(s):`);
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}

console.log(JSON.stringify({
  status: 'PASS',
  openApiVersion: '1.1.0',
  operations: operationIds.length,
  errorCodes: errorRows.length,
  publishedEventSchemas: requiredEvents.length,
  stateTransitions: transitionRows.length,
}, null, 2));

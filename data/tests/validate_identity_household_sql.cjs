const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const read = (relativePath) => fs.readFileSync(path.join(root, relativePath), 'utf8');
const migration = read('data/migrations/004_identity_household_v1_1.sql');
const policies = read('data/policies/005_identity_household_rls.sql');
const inviteScopeMigration = read('data/migrations/006_identity_household_invite_scope.sql');
const inviteScopeRollback = read('data/rollback/006_identity_household_invite_scope_pre_traffic.sql');
const rollback = read('data/rollback/004_identity_household_v1_1_pre_traffic.sql');
const contractTests = read('data/tests/006_identity_household_contract_checks.sql');
const rlsTests = read('data/tests/007_identity_household_rls.sql');
const errors = [];
const check = (condition, message) => {
  if (!condition) errors.push(message);
};

function checkDollarQuotes(name, sql) {
  const counts = new Map();
  for (const match of sql.matchAll(/\$[A-Za-z_][A-Za-z0-9_]*\$|\$\$/g)) {
    counts.set(match[0], (counts.get(match[0]) || 0) + 1);
  }
  for (const [delimiter, count] of counts) {
    check(count % 2 === 0, `${name} has unbalanced dollar quote ${delimiter}`);
  }
}

for (const [name, sql] of Object.entries({ migration, policies, inviteScopeMigration, rollback, inviteScopeRollback, rlsTests })) {
  check(/^begin;$/im.test(sql), `${name} must start a transaction`);
  check(/^commit;$/im.test(sql) || /^rollback;$/im.test(sql), `${name} must terminate its transaction`);
  check(!/disable\s+row\s+level\s+security/i.test(sql), `${name} attempts to disable RLS`);
  check(!/\bbypassrls\b(?!\s*=\s*false)/i.test(sql), `${name} contains a BYPASSRLS grant or role`);
  checkDollarQuotes(name, sql);
}
check(inviteScopeMigration.includes('create table family.household_invite_child_scope'), 'Invitation child scope table is missing');
check(inviteScopeMigration.includes('enable row level security') && inviteScopeMigration.includes('force row level security'), 'Invitation child scope must enable and force RLS');
check(inviteScopeMigration.includes('core_api_identity'), 'Invitation child scope Core API policy is missing');
check(/revoke\s+all\s+privileges[\s\S]*from\s+anon\s*,\s*authenticated/i.test(inviteScopeMigration), 'Invitation child scope client privileges are not revoked');
check(inviteScopeRollback.includes('FORWARD_FIX_REQUIRED'), 'Invitation child scope rollback does not fail closed after data exists');
checkDollarQuotes('contractTests', contractTests);
check(!/disable\s+row\s+level\s+security/i.test(contractTests), 'contractTests attempts to disable RLS');

for (const tableName of [
  'auth_challenge', 'household_invite', 'member_child_scope', 'ownership_transfer',
  'device_registration', 'adult_session', 'idempotency_record', 'break_glass_grant',
]) {
  check(new RegExp(`create\\s+table(?:\\s+if\\s+not\\s+exists)?\\s+[^;]*${tableName}`, 'i').test(migration), `Migration is missing table ${tableName}`);
  check(new RegExp(`alter\\s+table\\s+[^;]*${tableName}\\s+enable\\s+row\\s+level\\s+security`, 'i').test(policies), `RLS enable is missing for ${tableName}`);
  check(new RegExp(`alter\\s+table\\s+[^;]*${tableName}\\s+force\\s+row\\s+level\\s+security`, 'i').test(policies), `RLS force is missing for ${tableName}`);
}

for (const invariant of [
  'family_one_active_owner_idx', 'family_one_active_coadmin_idx',
  'trg_family_member_limits', 'trg_device_limits',
  'assert_active_owner_membership', 'guard_invite_transition',
]) {
  check(migration.includes(invariant), `Migration is missing invariant/trigger ${invariant}`);
}
check(migration.includes('IH-SEC-1.0.0'), 'Versioned authorization policy IH-SEC-1.0.0 is missing');
check(migration.includes('max_owned_households_per_account') && migration.includes('max_memberships_per_account'), 'Household quota keys are missing');
check(migration.includes('max_trusted_devices_per_account') && migration.includes('max_trusted_devices_per_household'), 'Device quota keys are missing');
check(migration.includes('max_caregivers_per_household') && migration.includes('family_one_active_coadmin_idx'), 'Role quota keys are missing');

check(/revoke\s+all\s+privileges\s+on[\s\S]*from\s+anon\s*,\s*authenticated/i.test(policies), 'Client business-table privileges are not revoked');
check(!/grant\s+(insert|update|delete|all)[^;]*\s+to\s+(anon|authenticated)/i.test(policies), 'Client write grant found in RLS policy');
check(!/create\s+policy[^;]*for\s+(insert|update|delete|all)[^;]*to\s+(anon|authenticated)/is.test(policies), 'Client write policy found in RLS policy');
check(policies.includes('core_api_identity'), 'Core API database identity policies are missing');
check(policies.includes('outbox_publisher'), 'Outbox publisher least-privilege policy is missing');

check(rollback.includes("current_setting('app.rollback_ticket', true)"), 'Rollback ticket guard is missing');
check(rollback.includes("current_setting('app.pre_traffic_confirmed', true)"), 'Pre-traffic confirmation guard is missing');
check(/raise\s+exception/i.test(rollback), 'Rollback does not fail closed');
check(rollback.includes('ROLLBACK_FORBIDDEN_AFTER_1_1_TRAFFIC_USE_FORWARD_FIX'), 'Rollback does not refuse post-traffic data');

check(contractTests.includes('relforcerowsecurity'), 'Contract SQL test does not verify FORCE RLS');
check(contractTests.includes('anon') && contractTests.includes('authenticated'), 'Contract SQL test does not inspect client roles');
check(rlsTests.includes('set local role authenticated'), 'Behavioral RLS test does not execute as authenticated');
check(rlsTests.includes('direct client business-read denial'), 'Behavioral RLS test does not cover direct client read denial');
check(rlsTests.includes('rollback;'), 'Behavioral RLS test must roll back synthetic fixtures');

if (errors.length) {
  console.error(`SQL baseline validation failed with ${errors.length} error(s):`);
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}

console.log(JSON.stringify({
  status: 'PASS_STATIC',
  migration: '004_identity_household_v1_1.sql',
  rlsPolicy: '005_identity_household_rls.sql',
  rollback: '004_identity_household_v1_1_pre_traffic.sql',
  runtimeDatabaseExecution: 'REQUIRED',
}, null, 2));

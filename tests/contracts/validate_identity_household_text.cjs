const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const targets = [
  'contracts/openapi/platform-api-1.1.yaml',
  'contracts/openapi/platform-api-1.1-compatibility.md',
  'contracts/Event_Catalogue.csv',
  'contracts/schemas/events',
  'contracts/state-transitions',
  'data/Data_Dictionary.md',
  'data/State_Machines.md',
  'data/migrations/004_identity_household_v1_1.sql',
  'data/policies/005_identity_household_rls.sql',
  'data/rollback',
  'data/tests',
  'design/screens/identity-household',
  'docs/adr/ADR-001-identity-household-authorization-boundary.md',
  'docs/decisions/Identity_Household_Decision_Record_2026-07-17.md',
  'docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md',
  'docs/requirements/00_programme/Feature_Map.csv',
  'docs/requirements/00_programme/Requirement_Coverage_Matrix.csv',
  'docs/requirements/00_programme/Requirement_Dependency_Map.md',
  'docs/requirements/00_programme/Use_Case_Index.csv',
  'docs/requirements/01_identity_household',
  'docs/requirements/10_security_privacy_operations/UC-SEC-001_security_authorization.md',
  'docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md',
  'docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW_CHECKLIST.csv',
  'docs/traceability/Screen_Visual_Traceability.csv',
  'operations/Actor_Catalogue.csv',
  'operations/API_Gap_Matrix.csv',
  'operations/Error_Catalogue.csv',
  'operations/Identity_Household_Command_Permission_Matrix.csv',
  'operations/Identity_Household_Security_Dependency_Contract.md',
  'operations/Owner_Decision_Register.csv',
  'operations/Permission_Matrix.csv',
  'operations/State_Transition_Matrix.csv',
  'operations/Use_Case_Index.csv',
  'prototypes/identity-household',
  'tasks/identity_household',
  'tests/acceptance/01_identity_household',
  'tests/acceptance/10_security_privacy_operations',
  'tests/acceptance/identity_household',
  'tests/contracts',
  'ux/Screen_Catalogue_Crosswalk.csv',
  'ux/Screen_Spec_Catalogue.csv',
];
const textExtensions = new Set(['.cjs', '.csv', '.feature', '.html', '.js', '.json', '.md', '.sql', '.yaml', '.yml', '.css']);
const files = [];
const failures = [];

function collect(absolutePath) {
  if (!fs.existsSync(absolutePath)) {
    failures.push(`Missing target: ${path.relative(root, absolutePath)}`);
    return;
  }
  const stat = fs.statSync(absolutePath);
  if (stat.isDirectory()) {
    for (const child of fs.readdirSync(absolutePath)) collect(path.join(absolutePath, child));
  } else if (textExtensions.has(path.extname(absolutePath).toLowerCase())) files.push(absolutePath);
}

for (const target of targets) collect(path.join(root, target));

const codepoints = (...values) => String.fromCodePoint(...values);
const mojibakeMarkers = [
  codepoints(0xfffd),
  codepoints(0xfeff),
  codepoints(0x00c4, 0x2018),
  codepoints(0x00c6, 0x00b0),
  codepoints(0x00c6, 0x00a1),
  codepoints(0x00e1, 0x00ba),
  codepoints(0x00e1, 0x00bb),
  codepoints(0x00e2, 0x20ac),
  codepoints(0x00c2, 0x00b0),
  codepoints(0x00c2, 0x00b7),
  codepoints(0x00c2, 0x00a0),
];
const corruptionPatterns = [/\bch\?a\b/iu, /\bkh\?ng\b/iu, /\bri\?ng\b/iu, /\bm\?n\b/iu, /\?\?\?c/iu];
for (const absolutePath of [...new Set(files)]) {
  const relativePath = path.relative(root, absolutePath).replace(/\\/g, '/');
  const buffer = fs.readFileSync(absolutePath);
  let text;
  try {
    text = new TextDecoder('utf-8', { fatal: true }).decode(buffer);
  } catch (error) {
    failures.push(`${relativePath}: invalid UTF-8 (${error.message})`);
    continue;
  }
  if (buffer.length >= 3 && buffer[0] === 0xef && buffer[1] === 0xbb && buffer[2] === 0xbf) {
    failures.push(`${relativePath}: UTF-8 BOM is not allowed`);
  }
  if (text.includes('\r')) failures.push(`${relativePath}: CRLF/CR line ending found`);
  for (const marker of mojibakeMarkers) {
    if (text.includes(marker)) failures.push(`${relativePath}: mojibake marker ${JSON.stringify(marker)}`);
  }
  for (const pattern of corruptionPatterns) {
    if (pattern.test(text)) failures.push(`${relativePath}: corrupted Vietnamese pattern ${pattern}`);
  }
}

if (failures.length) {
  console.error(`Text validation failed with ${failures.length} error(s):`);
  for (const failure of failures) console.error(`- ${failure}`);
  process.exit(1);
}

console.log(JSON.stringify({ status: 'PASS', files: new Set(files).size, encoding: 'UTF-8_NO_BOM_LF' }, null, 2));

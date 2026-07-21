const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const targets = [
  'docs/requirements/00_programme/Feature_Map.csv',
  'docs/requirements/00_programme/Requirement_Dependency_Map.md',
  'docs/requirements/00_programme/Use_Case_Index.csv',
  'operations/API_Gap_Matrix.csv',
  'operations/Error_Catalogue.csv',
  'operations/Owner_Decision_Register.csv',
  'operations/Permission_Matrix.csv',
  'operations/State_Transition_Matrix.csv',
  'operations/Use_Case_Index.csv',
  'ux/Screen_Spec_Catalogue.csv',
];

for (const relativePath of targets) {
  const absolutePath = path.join(root, relativePath);
  const buffer = fs.readFileSync(absolutePath);
  const decoded = new TextDecoder('utf-8', { fatal: true }).decode(buffer);
  const normalized = decoded.replace(/^\uFEFF/u, '').replace(/\r\n?/g, '\n');
  fs.writeFileSync(absolutePath, normalized, 'utf8');
}

console.log(`Normalized ${targets.length} Identity/Household text files to UTF-8 without BOM and LF.`);

const fs = require('node:fs');
const path = require('node:path');

const suiteDir = __dirname;
const repoRoot = path.resolve(suiteDir, '../../..');
const suite = JSON.parse(fs.readFileSync(path.join(suiteDir, 'p0-suite.json'), 'utf8'));

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') {
        field += '"';
        i += 1;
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
      rows.push(row);
      row = [];
      field = '';
    } else {
      field += char;
    }
  }
  if (field.length || row.length) {
    row.push(field);
    rows.push(row);
  }
  const header = rows.shift();
  if (!header || !header.length) throw new Error('CSV has no header');
  return rows.filter(values => values.some(value => value !== '')).map(values =>
    Object.fromEntries(header.map((key, index) => [key, values[index] ?? '']))
  );
}

function resolveSuiteReference(reference) {
  return path.resolve(suiteDir, reference);
}

function parseFeature(file) {
  const text = fs.readFileSync(file, 'utf8');
  const lines = text.split(/\r?\n/);
  const featureLines = lines.filter(line => /^Feature:\s+\S/.test(line));
  if (featureLines.length !== 1) throw new Error(`${path.basename(file)} must contain exactly one Feature`);
  const scenarios = [];
  let current = null;
  let tags = [];
  let examples = null;
  for (let index = 0; index < lines.length; index += 1) {
    const trimmed = lines[index].trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    if (trimmed.startsWith('@')) {
      tags = trimmed.split(/\s+/).filter(Boolean);
      continue;
    }
    const scenarioMatch = trimmed.match(/^Scenario( Outline)?:\s+(.+)$/);
    if (scenarioMatch) {
      current = {
        name: scenarioMatch[2],
        outline: Boolean(scenarioMatch[1]),
        tags,
        steps: [],
        placeholders: new Set(),
        examples: []
      };
      tags = [];
      scenarios.push(current);
      examples = null;
      continue;
    }
    if (!current) continue;
    const stepMatch = trimmed.match(/^(Given|When|Then|And|But)\s+(.+)$/);
    if (stepMatch) {
      current.steps.push(stepMatch[1]);
      for (const match of stepMatch[2].matchAll(/<([^>]+)>/g)) current.placeholders.add(match[1]);
      continue;
    }
    if (/^Examples:\s*$/.test(trimmed)) {
      examples = [];
      current.examples.push(examples);
      continue;
    }
    if (examples && /^\|.*\|$/.test(trimmed)) {
      examples.push(trimmed.slice(1, -1).split('|').map(value => value.trim()));
    }
  }
  if (!scenarios.length) throw new Error(`${path.basename(file)} has no scenarios`);
  for (const scenario of scenarios) {
    if (!scenario.steps.includes('Given') || !scenario.steps.includes('When') || !scenario.steps.includes('Then')) {
      throw new Error(`${path.basename(file)} / ${scenario.name} must contain Given, When and Then`);
    }
    if (scenario.outline) {
      if (!scenario.examples.length) throw new Error(`${path.basename(file)} / ${scenario.name} has no Examples`);
      for (const table of scenario.examples) {
        if (table.length < 2) throw new Error(`${path.basename(file)} / ${scenario.name} Examples has no data row`);
        const width = table[0].length;
        if (table.some(row => row.length !== width)) throw new Error(`${path.basename(file)} / ${scenario.name} Examples width mismatch`);
        const headers = new Set(table[0]);
        for (const placeholder of scenario.placeholders) {
          if (!headers.has(placeholder)) throw new Error(`${path.basename(file)} / ${scenario.name} missing Examples column ${placeholder}`);
        }
      }
    }
  }
  const allTags = text.match(/@[A-Za-z0-9_.-]+/g) || [];
  if (!allTags.some(tag => tag.startsWith('@UC-'))) throw new Error(`${path.basename(file)} has no UC tag`);
  if (!allTags.some(tag => tag.startsWith('@BR-'))) throw new Error(`${path.basename(file)} has no BR tag`);
  return {text, scenarios};
}

const errors = [];
const featureResults = [];
for (const featureName of suite.features) {
  const file = path.join(suiteDir, featureName);
  try {
    if (!fs.existsSync(file)) throw new Error('feature file missing');
    const parsed = parseFeature(file);
    featureResults.push({featureName, scenarios: parsed.scenarios.length});
  } catch (error) {
    errors.push(`${featureName}: ${error.message}`);
  }
}

let businessRules = [];
try {
  businessRules = parseCsv(fs.readFileSync(resolveSuiteReference(suite.business_rules), 'utf8'));
  const ids = businessRules.map(row => row.rule_id);
  if (new Set(ids).size !== ids.length) errors.push('Business Rule catalogue contains duplicate IDs');
  if (businessRules.some(row => !row.rule_id || !row.requirement || !row.source || !row.status)) {
    errors.push('Business Rule catalogue has a missing ID/requirement/source/status');
  }
  for (const requiredPrefix of ['BR-SCAN-', 'BR-LINK-']) {
    if (!ids.some(id => id.startsWith(requiredPrefix))) errors.push(`No ${requiredPrefix} rule found`);
  }
} catch (error) {
  errors.push(`Business Rule validation: ${error.message}`);
}

let coverageRows = [];
try {
  coverageRows = parseCsv(fs.readFileSync(resolveSuiteReference(suite.coverage_matrix), 'utf8'));
  for (const child of suite.required_child_use_cases) {
    const row = coverageRows.find(candidate => candidate.child_use_case === child);
    if (!row) {
      errors.push(`Coverage row missing for ${child}`);
      continue;
    }
    if (row.coverage_percent !== '100' || row.status !== 'COVERED_P0') errors.push(`${child} is not 100% COVERED_P0`);
    if (!fs.existsSync(path.join(repoRoot, row.requirement_artifact))) errors.push(`${child} requirement path does not exist`);
    for (const feature of row.acceptance_features.split(';').filter(Boolean)) {
      if (!suite.features.includes(feature)) errors.push(`${child} references non-P0 feature ${feature}`);
    }
  }
} catch (error) {
  errors.push(`Coverage validation: ${error.message}`);
}

let fixtureRows = [];
try {
  fixtureRows = parseCsv(fs.readFileSync(resolveSuiteReference(suite.multi_topic_fixture), 'utf8'));
  const topics = new Set(fixtureRows.map(row => row.topic_family));
  const resolutions = new Set(fixtureRows.map(row => row.expected_resolution));
  if (topics.size < 8) errors.push(`Multi-topic fixture has only ${topics.size} topic families`);
  for (const required of ['FACTUAL', 'CONTEXTUAL', 'IMAGINARY', 'UNRESOLVED', 'SAFETY_BLOCKED']) {
    if (!resolutions.has(required)) errors.push(`Multi-topic fixture is missing ${required}`);
  }
  if (fixtureRows.some(row => !row.case_id || !row.release_id || !row.projection_version || !row.rule_version)) {
    errors.push('Multi-topic fixture has incomplete version/provenance fields');
  }
  if (fixtureRows.some(row => /DOG/i.test(row.card_refs))) errors.push('Multi-topic P0 fixture is hard-coded to DOG');
} catch (error) {
  errors.push(`Multi-topic validation: ${error.message}`);
}

const scenarioCount = featureResults.reduce((sum, result) => sum + result.scenarios, 0);
const scanCoverage = coverageRows.filter(row => row.parent_use_case === 'UC-SCAN-001' && row.coverage_percent === '100').length;
const linkerCoverage = coverageRows.filter(row => row.parent_use_case === 'UC-LINK-001' && row.coverage_percent === '100').length;
const reportPath = path.join(suiteDir, 'P0_Validation_Report.md');
const report = `# Scan, Recognition & Linker — P0 Gherkin Validation Report

- Suite: \`${suite.suite_id}\`
- Baseline candidate: \`${suite.baseline_candidate}\`
- Validator: \`NO_DEPENDENCY_STRUCTURAL_GHERKIN_P0_VALIDATOR\`
- Feature files: \`${featureResults.length}/${suite.features.length}\`
- Scenarios/outlines: \`${scenarioCount}\`
- UC-SCAN-001 child coverage: \`${scanCoverage}/5 = ${scanCoverage === 5 ? '100%' : 'INCOMPLETE'}\`
- UC-LINK-001 child coverage: \`${linkerCoverage}/6 = ${linkerCoverage === 6 ? '100%' : 'INCOMPLETE'}\`
- Business Rules: \`${businessRules.length}\`
- Multi-topic cases/topics: \`${fixtureRows.length}/${new Set(fixtureRows.map(row => row.topic_family)).size}\`
- Result: **${errors.length ? 'FAIL' : 'PASS'}**

## Validation scope

- One Feature declaration per selected file.
- Every selected file contains Scenario/Scenario Outline and UC/BR tags.
- Every scenario has Given, When and Then.
- Scenario Outline tables have consistent widths and cover referenced placeholders.
- All 11 child Use Cases have a 100% P0 coverage row and existing Requirement/feature references.
- Business Rule IDs are unique and have requirement/source/status.
- Multi-topic fixture covers at least eight topic families and all five baseline ResolutionResult outcomes with deterministic version fields.

This validator performs deterministic repository-level structural validation without installing a package. It is not production runtime execution and does not create Product Owner, Knowledge, Privacy or UX approval.

## Errors

${errors.length ? errors.map(error => `- ${error}`).join('\n') : '- None.'}
`;
fs.writeFileSync(reportPath, report.replace(/\r\n?/g, '\n'), 'utf8');

process.stdout.write(`${JSON.stringify({
  suite: suite.suite_id,
  features: featureResults.length,
  scenarios: scenarioCount,
  scan_child_coverage: `${scanCoverage}/5`,
  linker_child_coverage: `${linkerCoverage}/6`,
  business_rules: businessRules.length,
  multi_topic_cases: fixtureRows.length,
  multi_topic_families: new Set(fixtureRows.map(row => row.topic_family)).size,
  result: errors.length ? 'FAIL' : 'PASS',
  report: path.relative(repoRoot, reportPath).replaceAll('\\', '/'),
  errors
}, null, 2)}\n`);

if (errors.length) process.exit(1);

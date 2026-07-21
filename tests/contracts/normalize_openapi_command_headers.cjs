const fs = require('fs');
const path = require('path');

const openApiPath = path.resolve(__dirname, '..', '..', 'contracts', 'openapi', 'platform-api-1.1.yaml');
const lines = fs.readFileSync(openApiPath, 'utf8').replace(/^\uFEFF/, '').split(/\r?\n/);
let inserted = 0;

for (let index = 0; index < lines.length; index += 1) {
  if (!/^    post:\s*$/.test(lines[index])) continue;
  let blockEnd = lines.length;
  for (let cursor = index + 1; cursor < lines.length; cursor += 1) {
    if (/^  \/[^:]+:\s*$/.test(lines[cursor]) || /^    (get|post|put|patch|delete|options|head):\s*$/.test(lines[cursor])) {
      blockEnd = cursor;
      break;
    }
  }
  const block = lines.slice(index, blockEnd).join('\n');
  if (block.includes('/CommandCorrelationId')) continue;
  const relativeIndex = lines.slice(index, blockEnd).findIndex((line) => line.includes('/IdempotencyKey'));
  if (relativeIndex < 0) throw new Error(`POST block at line ${index + 1} has no IdempotencyKey`);
  const insertAt = index + relativeIndex + 1;
  const indentation = lines[insertAt - 1].match(/^\s*/)[0];
  lines.splice(insertAt, 0, `${indentation}- $ref: '#/components/parameters/CommandCorrelationId'`);
  inserted += 1;
  index = insertAt;
}

fs.writeFileSync(openApiPath, `${lines.join('\n').replace(/\n+$/, '')}\n`, 'utf8');
console.log(`Inserted X-Correlation-ID parameter into ${inserted} POST operations.`);

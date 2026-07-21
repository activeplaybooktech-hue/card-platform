const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..', '..');
const requirementDir = path.join(root, 'docs', 'requirements', '02_ownership_entitlement');

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') { field += '"'; i += 1; }
      else if (ch === '"') quoted = false;
      else field += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === ',') { row.push(field); field = ''; }
    else if (ch === '\n') { row.push(field.replace(/\r$/, '')); if (row.some(Boolean)) rows.push(row); row = []; field = ''; }
    else field += ch;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  const headers = rows.shift();
  return rows.map((values) => Object.fromEntries(headers.map((header, index) => [header, values[index] ?? ''])));
}

function readCsv(name) {
  return parseCsv(fs.readFileSync(path.join(requirementDir, name), 'utf8'));
}

const apiRows = readCsv('API_Gap_Matrix.csv');
const eventRows = readCsv('Event_Matrix.csv');
const openapiPath = path.join(root, 'contracts', 'openapi', 'ownership-entitlement-1.2.yaml');
const eventDir = path.join(root, 'contracts', 'schemas', 'events', 'ownership-entitlement', '1.2');
fs.mkdirSync(path.dirname(openapiPath), { recursive: true });
fs.mkdirSync(eventDir, { recursive: true });

const schemas = {
  Error: {
    type: 'object', additionalProperties: false, required: ['code', 'message', 'correlation_id'],
    properties: {
      code: { type: 'string', pattern: '^[A-Z][A-Z0-9_]+$' },
      message: { type: 'string', maxLength: 240 },
      correlation_id: { type: 'string', minLength: 8, maxLength: 128 },
      retryable: { type: 'boolean' },
      current_version: { type: 'integer', minimum: 0 },
    },
  },
  OwnershipRight: {
    type: 'object', additionalProperties: false,
    required: ['ownership_right_id', 'state', 'source_type', 'version', 'created_at'],
    properties: {
      ownership_right_id: { type: 'string', format: 'uuid' },
      state: { type: 'string', enum: ['PENDING', 'ACTIVE', 'SUSPENDED', 'TRANSFER_PENDING', 'TRANSFERRED', 'REVOKED', 'RETIRED'] },
      source_type: { type: 'string', enum: ['PACK_ACTIVATION', 'VERIFIED_ORDER', 'GIFT', 'TRANSFER', 'MANDATORY_REMEDY_CORRECTION'] },
      source_reference: { type: 'string', maxLength: 128 },
      version: { type: 'integer', minimum: 1 },
      created_at: { type: 'string', format: 'date-time' },
    },
  },
  HouseholdAccessGrant: {
    type: 'object', additionalProperties: false,
    required: ['grant_id', 'ownership_right_id', 'household_id', 'state', 'capabilities', 'version'],
    properties: {
      grant_id: { type: 'string', format: 'uuid' }, ownership_right_id: { type: 'string', format: 'uuid' },
      household_id: { type: 'string', format: 'uuid' },
      state: { type: 'string', enum: ['PENDING', 'ACTIVE', 'SUSPENDED', 'EXPIRED', 'REVOKED'] },
      capabilities: { type: 'array', uniqueItems: true, items: { type: 'string', maxLength: 96 } },
      effective_until: { type: ['string', 'null'], format: 'date-time' }, version: { type: 'integer', minimum: 1 },
    },
  },
  EffectiveEntitlementDecision: {
    type: 'object', additionalProperties: false,
    required: ['evaluated_at', 'capabilities', 'source_categories', 'policy_version', 'authorization_version', 'revocation_version', 'projection_version'],
    properties: {
      evaluated_at: { type: 'string', format: 'date-time' },
      capabilities: { type: 'array', items: { type: 'string', maxLength: 96 }, uniqueItems: true },
      source_categories: { type: 'array', items: { type: 'string', enum: ['OWNED', 'HOUSEHOLD_SHARED', 'SUBSCRIPTION', 'OFFLINE_LICENSE'] }, uniqueItems: true },
      policy_version: { type: 'integer', minimum: 1 }, authorization_version: { type: 'integer', minimum: 1 },
      revocation_version: { type: 'integer', minimum: 1 }, projection_version: { type: 'integer', minimum: 1 },
      revalidation_required: { type: 'boolean' },
    },
  },
  PackActivationCommand: {
    type: 'object', additionalProperties: false, required: ['activation_secret'],
    properties: {
      activation_secret: { type: 'string', minLength: 22, maxLength: 512, writeOnly: true, description: 'Private one-time activation value. Never log or echo.' },
      expected_pack_version: { type: 'integer', minimum: 1 },
      initial_household_share: { type: 'boolean', default: false, description: 'Explicit confirmation only; never inferred.' },
    },
  },
  PackActivationOutcome: {
    type: 'object', additionalProperties: false,
    required: ['activation_id', 'state', 'version'],
    properties: {
      activation_id: { type: 'string', format: 'uuid' },
      state: { type: 'string', enum: ['PENDING', 'COMMITTED', 'ALREADY_OWNED_BY_CALLER', 'DISPUTED', 'REJECTED'] },
      ownership_right_id: { type: ['string', 'null'], format: 'uuid' },
      household_access_grant_id: { type: ['string', 'null'], format: 'uuid' },
      version: { type: 'integer', minimum: 1 },
    },
  },
  OfflineLicense: {
    type: 'object', additionalProperties: false,
    required: ['license_id', 'state', 'device_id', 'effective_until', 'policy_version', 'authorization_version', 'revocation_version', 'signed_artifact'],
    properties: {
      license_id: { type: 'string', format: 'uuid' }, state: { type: 'string', enum: ['ISSUED', 'ACTIVE', 'EXPIRING', 'EXPIRED', 'REVOKED', 'REPLACED'] },
      device_id: { type: 'string', format: 'uuid' }, effective_until: { type: 'string', format: 'date-time' },
      policy_version: { type: 'integer', minimum: 1 }, authorization_version: { type: 'integer', minimum: 1 }, revocation_version: { type: 'integer', minimum: 1 },
      signed_artifact: { type: 'string', minLength: 32, maxLength: 16384, writeOnly: false },
    },
  },
  MandatoryRemedyAdjustment: {
    type: 'object', additionalProperties: false,
    required: ['adjustment_id', 'state', 'source_type', 'effect_category', 'version'],
    properties: {
      adjustment_id: { type: 'string', format: 'uuid' },
      state: { type: 'string', enum: ['VERIFIED', 'PENDING', 'COMPLETED', 'REJECTED', 'REVERSED'] },
      source_type: { type: 'string', enum: ['MANDATORY_LEGAL_REMEDY', 'CONTRACTUAL_CORRECTION', 'PROVIDER_CORRECTION', 'CHARGEBACK'] },
      effect_category: { type: 'string', enum: ['NO_ENTITLEMENT_CHANGE', 'SOURCE_TERMINATED', 'CAPABILITY_SUSPENDED', 'RIGHT_REVOKED', 'RIGHT_REINSTATED'] },
      version: { type: 'integer', minimum: 1 },
      next_action: { type: ['string', 'null'], maxLength: 240 },
    },
  },
  OrderProblemCommand: {
    type: 'object', additionalProperties: false, required: ['order_reference', 'issue_category'],
    properties: {
      order_reference: { type: 'string', minLength: 8, maxLength: 128 },
      issue_category: { type: 'string', enum: ['NOT_RECEIVED', 'DAMAGED', 'WRONG_ITEM', 'PAYMENT_DISCREPANCY', 'OTHER'] },
      evidence_references: { type: 'array', maxItems: 10, items: { type: 'string', format: 'uuid' } },
    },
  },
  OrderProblem: {
    type: 'object', additionalProperties: false, required: ['case_id', 'state', 'rights_changed'],
    properties: {
      case_id: { type: 'string', format: 'uuid' }, state: { type: 'string', enum: ['RECEIVED', 'IN_REVIEW', 'ACTION_REQUIRED', 'RESOLVED', 'CLOSED'] },
      rights_changed: { type: 'boolean', const: false, description: 'Reporting alone never changes money or entitlement.' },
      next_action: { type: ['string', 'null'], maxLength: 240 },
    },
  },
  CommandRequest: {
    type: 'object', additionalProperties: false,
    properties: {
      expected_version: { type: 'integer', minimum: 0 }, reason_category: { type: 'string', maxLength: 96 },
      target_reference: { type: 'string', maxLength: 128 }, capabilities: { type: 'array', maxItems: 100, items: { type: 'string', maxLength: 96 } },
      evidence_references: { type: 'array', maxItems: 20, items: { type: 'string', format: 'uuid' } },
    },
  },
  CommandOutcome: {
    type: 'object', additionalProperties: false, required: ['outcome_id', 'state', 'version'],
    properties: { outcome_id: { type: 'string', format: 'uuid' }, state: { type: 'string', maxLength: 64 }, version: { type: 'integer', minimum: 1 }, retry_after_seconds: { type: 'integer', minimum: 0, maximum: 86400 } },
  },
};

function operationId(capabilityId, method, routeIndex) {
  return `${capabilityId.toLowerCase().replaceAll('-', '')}${method[0].toUpperCase()}${method.slice(1)}${routeIndex + 1}`;
}

function responseSchema(row, route, method) {
  if (row.api_capability_id === 'API-OE-001' || row.api_capability_id === 'API-OE-002') return { $ref: '#/components/schemas/OwnershipRight' };
  if (row.api_capability_id === 'API-OE-003' || row.api_capability_id === 'API-OE-004') return { $ref: '#/components/schemas/PackActivationOutcome' };
  if (row.api_capability_id === 'API-OE-006' || row.api_capability_id === 'API-OE-007' || row.api_capability_id === 'API-OE-023') return { $ref: '#/components/schemas/HouseholdAccessGrant' };
  if (row.api_capability_id === 'API-OE-008') return { $ref: '#/components/schemas/EffectiveEntitlementDecision' };
  if (row.api_capability_id === 'API-OE-016' || row.api_capability_id === 'API-OE-017' || row.api_capability_id === 'API-OE-025') return { $ref: '#/components/schemas/OfflineLicense' };
  if (row.api_capability_id === 'API-OE-018' || row.api_capability_id === 'API-OE-019') return { $ref: '#/components/schemas/MandatoryRemedyAdjustment' };
  if (row.api_capability_id === 'API-OE-027') return { $ref: '#/components/schemas/OrderProblem' };
  return { $ref: '#/components/schemas/CommandOutcome' };
}

function requestSchema(row) {
  if (row.api_capability_id === 'API-OE-003') return { $ref: '#/components/schemas/PackActivationCommand' };
  if (row.api_capability_id === 'API-OE-027') return { $ref: '#/components/schemas/OrderProblemCommand' };
  return { $ref: '#/components/schemas/CommandRequest' };
}

const paths = {};
for (const row of apiRows) {
  const routes = row.proposed_method_path.split(';').map((part) => part.trim()).filter(Boolean);
  routes.forEach((entry, routeIndex) => {
    const match = entry.match(/^(GET|POST|DELETE|PATCH|PUT)\s+(.+)$/);
    if (!match) throw new Error(`Invalid candidate route: ${entry}`);
    const method = match[1].toLowerCase();
    const route = match[2];
    paths[route] ??= {};
    if (paths[route][method]) throw new Error(`Duplicate operation ${method.toUpperCase()} ${route}`);
    const isCommand = method !== 'get';
    const parameters = [];
    for (const param of route.matchAll(/\{([^}]+)\}/g)) {
      parameters.push({ name: param[1], in: 'path', required: true, schema: { type: 'string', minLength: 1, maxLength: 128 } });
    }
    parameters.push({ $ref: '#/components/parameters/CorrelationId' });
    if (isCommand) {
      parameters.push({ $ref: '#/components/parameters/IdempotencyKey' });
      parameters.push({ $ref: '#/components/parameters/ExpectedVersion' });
    }
    const operation = {
      operationId: operationId(row.api_capability_id, method, routeIndex),
      summary: row.capability,
      description: `${row.request_requirements}\n\nResponse: ${row.response_requirements}`,
      tags: ['OwnershipEntitlement'],
      parameters,
      security: route.startsWith('/internal/') ? [{ internalServiceAuth: [] }] : [{ bearerAuth: [] }],
      'x-capability-id': row.api_capability_id,
      'x-subflow': row.subflow,
      'x-authorization': row.authorization,
      'x-recent-auth': row.recent_auth,
      'x-idempotency': row.idempotency,
      'x-errors': row.errors.split(';').filter(Boolean),
      responses: {
        '200': { description: 'Authorized current or committed outcome.', content: { 'application/json': { schema: responseSchema(row, route, method) } } },
        '400': { $ref: '#/components/responses/ErrorResponse' }, '401': { $ref: '#/components/responses/ErrorResponse' },
        '403': { $ref: '#/components/responses/ErrorResponse' }, '404': { $ref: '#/components/responses/ErrorResponse' },
        '409': { $ref: '#/components/responses/ErrorResponse' }, '422': { $ref: '#/components/responses/ErrorResponse' },
        '429': { $ref: '#/components/responses/ErrorResponse' }, '503': { $ref: '#/components/responses/ErrorResponse' },
      },
    };
    if (isCommand) operation.requestBody = { required: true, content: { 'application/json': { schema: requestSchema(row) } } };
    paths[route][method] = operation;
  });
}

const openapi = {
  openapi: '3.1.1',
  info: {
    title: 'Dynamic Phygital Platform — Ownership & Entitlement Candidate API', version: '1.2.0-rc.1',
    description: 'Versioned implementation candidate. It separates ownership, Household access, effective entitlement, offline authorization and mandatory remedy. It does not add a voluntary refund command and never accepts claimant account authority from the client.',
  },
  servers: [{ url: 'https://api.example.vn', description: 'Placeholder; deployment not included in the candidate.' }],
  tags: [{ name: 'OwnershipEntitlement' }],
  paths,
  components: {
    securitySchemes: {
      bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
      internalServiceAuth: { type: 'mutualTLS' },
    },
    parameters: {
      CorrelationId: { name: 'X-Correlation-Id', in: 'header', required: true, schema: { type: 'string', minLength: 8, maxLength: 128 } },
      IdempotencyKey: { name: 'Idempotency-Key', in: 'header', required: true, schema: { type: 'string', minLength: 16, maxLength: 128 } },
      ExpectedVersion: { name: 'If-Match', in: 'header', required: false, schema: { type: 'string', minLength: 1, maxLength: 64 } },
    },
    responses: {
      ErrorResponse: { description: 'Privacy-safe error with recovery metadata.', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
    },
    schemas,
  },
  'x-baseline-status': 'READY_FOR_IMPLEMENTATION_PENDING_DOMAIN_SECURITY_PRIVACY_REVIEW',
  'x-owner-decision-register': 'docs/requirements/02_ownership_entitlement/Owner_Decision_Gaps.csv',
};

fs.writeFileSync(openapiPath, `${JSON.stringify(openapi, null, 2)}\n`, 'utf8');

function propertySchema(name) {
  if (name.endsWith('_at') || name.endsWith('_time') || name === 'occurred_at' || name.includes('period_start') || name.includes('period_end') || name === 'effective_until') return { type: 'string', format: 'date-time' };
  if (name.endsWith('_version') || name === 'version' || name.includes('projection_version') || name.includes('source_version')) return { type: 'integer', minimum: 0 };
  if (name === 'availability') return { type: 'string', enum: ['ALLOW', 'DENY', 'REVALIDATION_REQUIRED'] };
  if (name.endsWith('categories') || name.endsWith('capabilities')) return { type: 'array', items: { type: 'string', maxLength: 96 }, uniqueItems: true };
  return { type: 'string', minLength: 1, maxLength: 256 };
}

const eventIndex = [];
for (const row of eventRows) {
  const fields = row.minimal_payload.split(';').map((field) => field.trim().replace(/\s+.*/, '')).filter(Boolean);
  const required = [...new Set(fields)];
  const properties = Object.fromEntries(required.map((field) => [field, propertySchema(field)]));
  const schema = {
    $schema: 'https://json-schema.org/draft/2020-12/schema',
    $id: `https://schemas.example.vn/events/ownership-entitlement/1.2/${row.event_name}.payload.schema.json`,
    title: `${row.event_name} payload v1.2`, type: 'object', additionalProperties: false, required, properties,
    'x-event-id': row.event_id, 'x-subflow': row.subflow, 'x-producer': row.producer,
    'x-privacy-classification': row.privacy_classification, 'x-partition-key': row.partition_key,
    'x-idempotency-key': row.idempotency_key, 'x-ordering-version': row.ordering_version,
  };
  const filename = `${row.event_name}.payload.schema.json`;
  fs.writeFileSync(path.join(eventDir, filename), `${JSON.stringify(schema, null, 2)}\n`, 'utf8');
  eventIndex.push({ event_id: row.event_id, event_name: row.event_name, schema: filename, status: row.schema_status });
}
fs.writeFileSync(path.join(eventDir, 'manifest.json'), `${JSON.stringify({ version: '1.2.0-rc.1', status: 'READY_FOR_IMPLEMENTATION', events: eventIndex }, null, 2)}\n`, 'utf8');

process.stdout.write(`OpenAPI operations: ${Object.values(paths).reduce((sum, item) => sum + Object.keys(item).length, 0)}\nEvent schemas: ${eventIndex.length}\n`);

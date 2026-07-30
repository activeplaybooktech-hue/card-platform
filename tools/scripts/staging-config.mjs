import { existsSync, readFileSync } from "node:fs";
import { isAbsolute, resolve } from "node:path";

export const repositoryRoot = process.cwd();
export const defaultMobileConfigPath = resolve(
  repositoryRoot,
  "config/staging/mobile.dart-defines.json"
);
export const exampleMobileConfigPath = resolve(
  repositoryRoot,
  "config/staging/mobile.dart-defines.example.json"
);
export const defaultServerConfigPath = resolve(repositoryRoot, "config/staging/core-api.env");
export const androidSigningPropertiesPath = resolve(
  repositoryRoot,
  "apps/family_mobile/android/key.properties"
);

const mobileKeys = new Set(["AP_API_BASE_URL", "AP_APP_VERSION", "AP_BUILD_NUMBER", "AP_COMMIT"]);
const forbiddenPublicKey = /token|secret|password|private.?key|activation/i;
const placeholderValue = /replace|example\.invalid|project-ref|change-me/i;

const resolveConfiguredPath = (value, fallback) =>
  value ? (isAbsolute(value) ? value : resolve(repositoryRoot, value)) : fallback;

export const configuredMobileConfigPath = () =>
  resolveConfiguredPath(process.env.AP_STAGING_DART_DEFINES_FILE, defaultMobileConfigPath);

export const configuredServerConfigPath = () =>
  resolveConfiguredPath(process.env.AP_STAGING_CORE_API_ENV_FILE, defaultServerConfigPath);

const requireFile = (filePath, description) => {
  if (!existsSync(filePath)) {
    throw new Error(`${description} was not found. Copy the repository example first: ${filePath}`);
  }
  return readFileSync(filePath, "utf8");
};

const assertHttpsPublicEndpoint = (rawValue, label, { deployable }) => {
  let endpoint;
  try {
    endpoint = new URL(rawValue);
  } catch {
    throw new Error(`${label} must be an absolute URL.`);
  }
  if (endpoint.protocol !== "https:") {
    throw new Error(`${label} must use HTTPS.`);
  }
  if (endpoint.username || endpoint.password || endpoint.search || endpoint.hash) {
    throw new Error(`${label} must not contain credentials, a query, or a fragment.`);
  }
  const hostname = endpoint.hostname.toLowerCase();
  if (
    deployable &&
    (hostname === "localhost" ||
      hostname === "127.0.0.1" ||
      hostname === "::1" ||
      hostname.endsWith(".invalid"))
  ) {
    throw new Error(`${label} still points to a local or placeholder host.`);
  }
};

export const readAndValidateMobileConfig = (
  filePath = configuredMobileConfigPath(),
  { deployable = true } = {}
) => {
  const source = requireFile(filePath, "Staging mobile configuration");
  let config;
  try {
    config = JSON.parse(source);
  } catch {
    throw new Error("Staging mobile configuration must be valid UTF-8 JSON.");
  }
  if (!config || Array.isArray(config) || typeof config !== "object") {
    throw new Error("Staging mobile configuration must be a JSON object.");
  }
  for (const key of Object.keys(config)) {
    if (forbiddenPublicKey.test(key)) {
      throw new Error(`Mobile public configuration contains a forbidden key: ${key}`);
    }
    if (!mobileKeys.has(key)) {
      throw new Error(`Mobile public configuration contains an unsupported key: ${key}`);
    }
    if (typeof config[key] !== "string" || config[key].trim() === "") {
      throw new Error(`Mobile public configuration value ${key} must be a non-empty string.`);
    }
  }
  for (const key of mobileKeys) {
    if (!(key in config)) {
      throw new Error(`Mobile public configuration is missing ${key}.`);
    }
  }

  assertHttpsPublicEndpoint(config.AP_API_BASE_URL, "AP_API_BASE_URL", { deployable });
  if (!/^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$/.test(config.AP_APP_VERSION)) {
    throw new Error("AP_APP_VERSION must use a semantic version such as 1.2.0-staging.");
  }
  if (!/^[1-9]\d*$/.test(config.AP_BUILD_NUMBER)) {
    throw new Error("AP_BUILD_NUMBER must be a positive integer.");
  }
  if (!/^[0-9a-f]{7,40}$/i.test(config.AP_COMMIT)) {
    throw new Error("AP_COMMIT must contain a 7 to 40 character Git commit hash.");
  }
  if (deployable && /^0+$/.test(config.AP_COMMIT)) {
    throw new Error("AP_COMMIT still contains the example value.");
  }
  return Object.freeze({ ...config });
};

const parseEnvironmentFile = (source) => {
  const values = {};
  for (const [index, rawLine] of source.split(/\r?\n/u).entries()) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#")) continue;
    const match = line.match(/^([A-Za-z_][A-Za-z0-9_]*)=(.*)$/u);
    if (!match) {
      throw new Error(`Core API environment has invalid syntax on line ${index + 1}.`);
    }
    const [, key, rawValue] = match;
    values[key] = rawValue.trim().replace(/^(['"])(.*)\1$/u, "$2");
  }
  return values;
};

export const readAndValidateServerConfig = (filePath = configuredServerConfigPath()) => {
  const values = parseEnvironmentFile(requireFile(filePath, "Staging Core API environment"));
  const required = [
    "APP_ENV",
    "HOST",
    "PORT",
    "OTEL_CONSOLE_EXPORTER",
    "AP_WEB_ALLOWED_ORIGINS",
    "AP_DATABASE_URL",
    "AP_IDENTITY_DIGEST_SECRET",
    "AP_IDENTITY_PROVIDER_MODE",
    "AP_SUPABASE_URL",
    "AP_SUPABASE_PUBLISHABLE_KEY"
  ];
  for (const key of required) {
    if (!values[key]) throw new Error(`Staging Core API environment is missing ${key}.`);
    if (placeholderValue.test(values[key])) {
      throw new Error(`Staging Core API environment still has a placeholder in ${key}.`);
    }
  }
  if (values.APP_ENV !== "staging") {
    throw new Error("APP_ENV must be staging.");
  }
  if (values.AP_IDENTITY_PROVIDER_MODE !== "SUPABASE") {
    throw new Error("AP_IDENTITY_PROVIDER_MODE must be SUPABASE in staging.");
  }
  if (!/^\d+$/u.test(values.PORT) || Number(values.PORT) < 1 || Number(values.PORT) > 65535) {
    throw new Error("PORT must be an integer between 1 and 65535.");
  }
  if (!["true", "false"].includes(values.OTEL_CONSOLE_EXPORTER)) {
    throw new Error("OTEL_CONSOLE_EXPORTER must be true or false.");
  }
  for (const rawOrigin of values.AP_WEB_ALLOWED_ORIGINS.split(",")) {
    const originValue = rawOrigin.trim();
    let origin;
    try {
      origin = new URL(originValue);
    } catch {
      throw new Error("AP_WEB_ALLOWED_ORIGINS contains an invalid origin.");
    }
    if (
      !["http:", "https:"].includes(origin.protocol) ||
      origin.pathname !== "/" ||
      origin.search ||
      origin.hash ||
      origin.username ||
      origin.password ||
      originValue.includes("*")
    ) {
      throw new Error(
        "AP_WEB_ALLOWED_ORIGINS must contain explicit HTTP(S) origins without paths or wildcards."
      );
    }
  }
  if (values.AP_IDENTITY_DIGEST_SECRET.length < 32) {
    throw new Error("AP_IDENTITY_DIGEST_SECRET must contain at least 32 characters.");
  }
  if (values.AP_SUPABASE_PUBLISHABLE_KEY.length < 16) {
    throw new Error("AP_SUPABASE_PUBLISHABLE_KEY is too short.");
  }
  assertHttpsPublicEndpoint(values.AP_SUPABASE_URL, "AP_SUPABASE_URL", {
    deployable: true
  });

  let databaseUrl;
  try {
    databaseUrl = new URL(values.AP_DATABASE_URL);
  } catch {
    throw new Error("AP_DATABASE_URL must be a valid PostgreSQL connection URL.");
  }
  if (!["postgres:", "postgresql:"].includes(databaseUrl.protocol)) {
    throw new Error("AP_DATABASE_URL must use the postgres or postgresql scheme.");
  }
  if (["localhost", "127.0.0.1", "::1"].includes(databaseUrl.hostname.toLowerCase())) {
    throw new Error("AP_DATABASE_URL must not point to a local database in staging.");
  }
  for (const localOnlyKey of [
    "AP_LOCAL_IDENTITY_SUBJECT",
    "AP_LOCAL_IDENTITY_ACCOUNT_ID",
    "AP_LOCAL_IDENTITY_SESSION_ID",
    "AP_LOCAL_IDENTITY_PROOF",
    "AP_LOCAL_IDENTITY_BEARER_TOKEN"
  ]) {
    if (values[localOnlyKey]) {
      throw new Error(`${localOnlyKey} is local-only and forbidden in staging.`);
    }
  }
  return Object.freeze({ ...values });
};

export const readAndValidateAndroidSigning = (filePath = androidSigningPropertiesPath) => {
  const values = parseEnvironmentFile(requireFile(filePath, "Android signing properties"));
  for (const key of ["storeFile", "storePassword", "keyAlias", "keyPassword"]) {
    if (!values[key] || placeholderValue.test(values[key])) {
      throw new Error(`Android signing properties must provide a non-placeholder ${key}.`);
    }
  }
  const androidRoot = resolve(repositoryRoot, "apps/family_mobile/android");
  const keyStorePath = isAbsolute(values.storeFile)
    ? values.storeFile
    : resolve(androidRoot, values.storeFile);
  if (!existsSync(keyStorePath)) {
    throw new Error("The Android keystore referenced by storeFile does not exist.");
  }
  return Object.freeze({ keyAlias: values.keyAlias, keyStorePath });
};

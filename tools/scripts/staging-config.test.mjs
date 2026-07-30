import assert from "node:assert/strict";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { resolve } from "node:path";
import test from "node:test";
import {
  exampleMobileConfigPath,
  readAndValidateMobileConfig,
  readAndValidateServerConfig
} from "./staging-config.mjs";

const temporaryFile = (name, content) => {
  const directory = mkdtempSync(resolve(tmpdir(), "ap-staging-config-"));
  const filePath = resolve(directory, name);
  writeFileSync(filePath, content, "utf8");
  return filePath;
};

test("the committed mobile example is valid only for build smoke", () => {
  assert.doesNotThrow(() =>
    readAndValidateMobileConfig(exampleMobileConfigPath, { deployable: false })
  );
  assert.throws(() => readAndValidateMobileConfig(exampleMobileConfigPath), /placeholder host/u);
});

test("mobile staging configuration rejects secret-like public keys", () => {
  const filePath = temporaryFile(
    "mobile.json",
    JSON.stringify({
      AP_API_BASE_URL: "https://api.staging.activeplaybook.test",
      AP_APP_VERSION: "1.2.0-staging",
      AP_BUILD_NUMBER: "12",
      AP_COMMIT: "abcdef012345",
      AP_PRIVATE_KEY: "must-not-be-public"
    })
  );
  assert.throws(() => readAndValidateMobileConfig(filePath), /forbidden key: AP_PRIVATE_KEY/u);
});

test("server staging configuration rejects local identity shortcuts", () => {
  const filePath = temporaryFile(
    "core-api.env",
    [
      "APP_ENV=staging",
      "HOST=0.0.0.0",
      "PORT=3001",
      "OTEL_CONSOLE_EXPORTER=false",
      "AP_WEB_ALLOWED_ORIGINS=http://127.0.0.1:7358",
      "AP_DATABASE_URL=postgresql://user:password@db.staging.test:5432/postgres?sslmode=require",
      "AP_IDENTITY_DIGEST_SECRET=testtesttesttesttesttesttesttest",
      "AP_IDENTITY_PROVIDER_MODE=SUPABASE",
      "AP_SUPABASE_URL=https://project.supabase.co",
      "AP_SUPABASE_PUBLISHABLE_KEY=testtesttesttesttest",
      "AP_LOCAL_IDENTITY_SUBJECT=forbidden"
    ].join("\n")
  );
  assert.throws(
    () => readAndValidateServerConfig(filePath),
    /AP_LOCAL_IDENTITY_SUBJECT is local-only/u
  );
});

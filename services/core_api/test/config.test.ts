import { describe, expect, it } from "vitest";
import { readLocalEnvironment } from "../src/config.js";

describe("Core API environment", () => {
  it("accepts staging with an explicit local browser origin", () => {
    const environment = readLocalEnvironment({
      APP_ENV: "staging",
      AP_WEB_ALLOWED_ORIGINS: "http://127.0.0.1:7358"
    });

    expect(environment.APP_ENV).toBe("staging");
    expect(environment.AP_WEB_ALLOWED_ORIGINS).toEqual(["http://127.0.0.1:7358"]);
  });

  it("rejects wildcard browser origins", () => {
    expect(() =>
      readLocalEnvironment({
        AP_WEB_ALLOWED_ORIGINS: "https://*.example.test"
      })
    ).toThrow();
  });

  it("deduplicates the configured browser origin allowlist", () => {
    const environment = readLocalEnvironment({
      AP_WEB_ALLOWED_ORIGINS: "https://staging.example.test,https://staging.example.test"
    });

    expect(environment.AP_WEB_ALLOWED_ORIGINS).toEqual(["https://staging.example.test"]);
  });
});

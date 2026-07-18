import { describe, expect, it } from "vitest";
import { redactAttributes } from "../src/index.js";

describe("telemetry redaction", () => {
  it("redacts secret-like keys and preserves safe technical attributes", () => {
    expect(redactAttributes({ token: "must-not-leak", state: "synthetic" })).toEqual({
      token: "[REDACTED]",
      state: "synthetic"
    });
  });
});

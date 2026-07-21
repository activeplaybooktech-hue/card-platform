import type { CorrelationId, IdempotencyKey } from "@active-playbook/domain";
import { describe, expect, it } from "vitest";
import { assertCommandHeaders, type ApiRequest } from "../src/index.js";

describe("API command boundary", () => {
  const correlationId = "synthetic-correlation" as CorrelationId;

  it("rejects POST without idempotency", () => {
    const request: ApiRequest = { method: "POST", path: "/synthetic", correlationId };
    expect(() => assertCommandHeaders(request)).toThrow(/idempotency/u);
  });

  it("accepts POST with both technical identifiers", () => {
    const request: ApiRequest = {
      method: "POST",
      path: "/synthetic",
      correlationId,
      idempotencyKey: "synthetic-idempotency" as IdempotencyKey
    };
    expect(() => assertCommandHeaders(request)).not.toThrow();
  });
});

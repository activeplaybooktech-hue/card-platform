import { describe, expect, it } from "vitest";
import { denyByDefault } from "../src/index.js";

describe("authorization foundation", () => {
  it("denies when no applicable policy exists", () => {
    expect(denyByDefault()).toEqual({ allowed: false, reason: "NO_APPLICABLE_POLICY" });
  });
});

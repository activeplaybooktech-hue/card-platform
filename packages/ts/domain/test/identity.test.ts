import { describe, expect, it } from "vitest";
import { normalizeIdentitySubject } from "../src/identity.js";

describe("Identity domain", () => {
  it("normalizes an adult identity subject deterministically", () => {
    expect(normalizeIdentitySubject("  ADULT@Example.Test  ")).toBe("adult@example.test");
  });
});

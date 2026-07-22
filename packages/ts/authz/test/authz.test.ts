import { describe, expect, it } from "vitest";
import {
  denyByDefault,
  evaluateHouseholdCommand,
  evaluateIdentityCommand,
  identityPolicyVersion
} from "../src/index.js";

describe("authorization foundation", () => {
  it("denies when no applicable policy exists", () => {
    expect(denyByDefault()).toEqual({ allowed: false, reason: "NO_APPLICABLE_POLICY" });
  });

  it("keeps the released Identity policy version explicit", () => {
    expect(identityPolicyVersion).toBe("IH-SEC-1.0.0");
  });

  it("allows public challenge initiation but denies a public factor change", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    expect(
      evaluateIdentityCommand("IH_AUTH_CHALLENGE_REQUEST", { actorType: "ADULT_PUBLIC" }, now)
    ).toEqual({ allowed: true, reason: "POLICY_ALLOWED" });
    expect(
      evaluateIdentityCommand("IH_IDENTITY_FACTOR_CHANGE", { actorType: "ADULT_PUBLIC" }, now)
    ).toMatchObject({ allowed: false, reason: "ACTOR_NOT_ALLOWED" });
  });

  it("enforces the five-minute revoke-all boundary at the server", () => {
    const now = new Date("2026-07-22T00:05:00.001Z");
    expect(
      evaluateIdentityCommand(
        "IH_AUTH_REVOKE_ALL",
        {
          actorType: "ADULT_AUTHENTICATED",
          authenticatedAt: new Date("2026-07-22T00:00:00.000Z")
        },
        now
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
  });

  it("allows every active Household role to read but only administrators to update", () => {
    const now = new Date("2026-07-22T00:15:00.000Z");
    const caregiver = {
      actorType: "HOUSEHOLD_MEMBER" as const,
      membershipActive: true,
      role: "CAREGIVER" as const,
      authenticatedAt: now
    };
    expect(evaluateHouseholdCommand("IH_HOUSEHOLD_READ", caregiver, now)).toMatchObject({
      allowed: true
    });
    expect(evaluateHouseholdCommand("IH_HOUSEHOLD_UPDATE", caregiver, now)).toMatchObject({
      allowed: false,
      reason: "ROLE_NOT_ALLOWED"
    });
  });

  it("enforces the fifteen-minute Household administration boundary", () => {
    const now = new Date("2026-07-22T00:15:00.001Z");
    expect(
      evaluateHouseholdCommand(
        "IH_HOUSEHOLD_UPDATE",
        {
          actorType: "HOUSEHOLD_MEMBER",
          membershipActive: true,
          role: "FAMILY_ADMIN",
          authenticatedAt: new Date("2026-07-22T00:00:00.000Z")
        },
        now
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
  });
});

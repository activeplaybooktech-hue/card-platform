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

  it("allows self-service device/session reads but denies support and security actors", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    for (const commandId of ["IH_DEVICE_LIST", "IH_DEVICE_REGISTER", "IH_SESSION_LIST"] as const) {
      expect(
        evaluateIdentityCommand(
          commandId,
          { actorType: "ADULT_AUTHENTICATED", authenticatedAt: now },
          now
        )
      ).toMatchObject({ allowed: true });
      expect(evaluateIdentityCommand(commandId, { actorType: "SUPPORT" }, now)).toMatchObject({
        allowed: false,
        reason: "ACTOR_NOT_ALLOWED"
      });
      expect(evaluateIdentityCommand(commandId, { actorType: "SECURITY" }, now)).toMatchObject({
        allowed: false,
        reason: "ACTOR_NOT_ALLOWED"
      });
    }
  });

  it("uses five minutes for device revoke and fifteen minutes for session revoke", () => {
    const authenticatedAt = new Date("2026-07-22T00:00:00.000Z");
    expect(
      evaluateIdentityCommand(
        "IH_DEVICE_REVOKE",
        { actorType: "ADULT_AUTHENTICATED", authenticatedAt },
        new Date("2026-07-22T00:05:00.001Z")
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
    expect(
      evaluateIdentityCommand(
        "IH_SESSION_REVOKE",
        { actorType: "ADULT_AUTHENTICATED", authenticatedAt },
        new Date("2026-07-22T00:14:59.999Z")
      )
    ).toMatchObject({ allowed: true, reason: "RECENT_AUTH_VALID" });
    expect(
      evaluateIdentityCommand(
        "IH_SESSION_REVOKE",
        { actorType: "ADULT_AUTHENTICATED", authenticatedAt },
        new Date("2026-07-22T00:15:00.001Z")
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

  it("binds invitation actions to the invited adult policy context", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    expect(
      evaluateHouseholdCommand("IH_INVITE_ACCEPT", { actorType: "INVITED_ADULT" }, now)
    ).toMatchObject({ allowed: true });
    expect(
      evaluateHouseholdCommand(
        "IH_INVITE_ACCEPT",
        { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role: "ACCOUNT_OWNER" },
        now
      )
    ).toMatchObject({ allowed: false, reason: "INVITED_ADULT_REQUIRED" });
  });

  it("limits a Co-admin to Caregiver membership changes", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    const base = {
      actorType: "HOUSEHOLD_MEMBER" as const,
      membershipActive: true,
      role: "FAMILY_ADMIN" as const,
      authenticatedAt: now
    };
    expect(
      evaluateHouseholdCommand(
        "IH_MEMBER_UPDATE",
        { ...base, targetRole: "CAREGIVER", requestedRole: "CAREGIVER" },
        now
      )
    ).toMatchObject({ allowed: true });
    expect(
      evaluateHouseholdCommand(
        "IH_MEMBER_UPDATE",
        { ...base, targetRole: "CAREGIVER", requestedRole: "FAMILY_ADMIN" },
        now
      )
    ).toMatchObject({ allowed: false, reason: "COADMIN_CAREGIVER_ONLY" });
  });

  it("uses the five-minute boundary for membership revocation", () => {
    const now = new Date("2026-07-22T00:05:00.001Z");
    expect(
      evaluateHouseholdCommand(
        "IH_MEMBER_REVOKE",
        {
          actorType: "HOUSEHOLD_MEMBER",
          membershipActive: true,
          role: "ACCOUNT_OWNER",
          targetRole: "CAREGIVER",
          authenticatedAt: new Date("2026-07-22T00:00:00.000Z")
        },
        now
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
  });

  it("allows only Household administrators to create or update a child profile", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    const member = {
      actorType: "HOUSEHOLD_MEMBER" as const,
      membershipActive: true,
      role: "FAMILY_ADMIN" as const
    };
    expect(evaluateHouseholdCommand("IH_CHILD_CREATE", member, now)).toMatchObject({
      allowed: true
    });
    expect(evaluateHouseholdCommand("IH_CHILD_UPDATE", member, now)).toMatchObject({
      allowed: true
    });
    expect(
      evaluateHouseholdCommand("IH_CHILD_CREATE", { ...member, role: "CAREGIVER" }, now)
    ).toMatchObject({ allowed: false, reason: "ROLE_NOT_ALLOWED" });
  });

  it("requires an explicit active child scope for Caregiver reads", () => {
    const now = new Date("2026-07-22T00:00:00.000Z");
    const caregiver = {
      actorType: "HOUSEHOLD_MEMBER" as const,
      membershipActive: true,
      role: "CAREGIVER" as const
    };
    expect(evaluateHouseholdCommand("IH_CHILD_READ", caregiver, now)).toMatchObject({
      allowed: false,
      reason: "EXPLICIT_CHILD_SCOPE_REQUIRED"
    });
    expect(
      evaluateHouseholdCommand(
        "IH_CHILD_READ",
        { ...caregiver, childScopeGranted: true, childProfileActive: true },
        now
      )
    ).toMatchObject({ allowed: true, reason: "EXPLICIT_CHILD_SCOPE" });
    expect(
      evaluateHouseholdCommand(
        "IH_CHILD_READ",
        { ...caregiver, childScopeGranted: true, childProfileActive: false },
        now
      )
    ).toMatchObject({ allowed: false, reason: "EXPLICIT_CHILD_SCOPE_REQUIRED" });
  });

  it("enforces recent authentication for child-profile archival", () => {
    const now = new Date("2026-07-22T00:15:00.001Z");
    expect(
      evaluateHouseholdCommand(
        "IH_CHILD_ARCHIVE",
        {
          actorType: "HOUSEHOLD_MEMBER",
          membershipActive: true,
          role: "ACCOUNT_OWNER",
          authenticatedAt: new Date("2026-07-22T00:00:00.000Z")
        },
        now
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
  });

  it("allows every active adult role to enter and safely exit shared-device Parent Mode", () => {
    const now = new Date("2026-07-29T00:05:00.000Z");
    for (const role of ["ACCOUNT_OWNER", "FAMILY_ADMIN", "CAREGIVER"] as const) {
      const actor = {
        actorType: "HOUSEHOLD_MEMBER" as const,
        membershipActive: true,
        role,
        authenticatedAt: new Date("2026-07-29T00:00:00.000Z")
      };
      expect(evaluateHouseholdCommand("IH_SHARED_DEVICE_ENTER_PARENT", actor, now)).toMatchObject({
        allowed: true,
        reason: "RECENT_AUTH_VALID"
      });
      expect(
        evaluateHouseholdCommand(
          "IH_SHARED_DEVICE_EXIT_PARENT",
          {
            actorType: actor.actorType,
            membershipActive: actor.membershipActive,
            role: actor.role
          },
          now
        )
      ).toMatchObject({ allowed: true, reason: "SAFE_EXIT_ALLOWED" });
    }
  });

  it("keeps the shared-device Parent Mode entry boundary at five minutes", () => {
    const actor = {
      actorType: "HOUSEHOLD_MEMBER" as const,
      membershipActive: true,
      role: "CAREGIVER" as const,
      authenticatedAt: new Date("2026-07-29T00:00:00.000Z")
    };
    expect(
      evaluateHouseholdCommand(
        "IH_SHARED_DEVICE_ENTER_PARENT",
        actor,
        new Date("2026-07-29T00:05:00.001Z")
      )
    ).toMatchObject({ allowed: false, reason: "RECENT_AUTH_REQUIRED" });
  });
});

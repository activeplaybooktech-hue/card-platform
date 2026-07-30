import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { Test } from "@nestjs/testing";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AppModule } from "../src/app.module.js";
import { HouseholdService } from "../src/household/household.service.js";
import { IdentityService } from "../src/identity/identity.service.js";

const correlationId = "60000000-0000-4000-8000-000000000022";
const familyId = "70000000-0000-4000-8000-000000000022";
const actor = {
  accountId: "20000000-0000-4000-8000-000000000022",
  sessionId: "30000000-0000-4000-8000-000000000022",
  authenticatedAt: new Date("2026-07-22T10:00:00.000Z"),
  authorizationVersion: 1,
  subjectDigest: "d".repeat(64)
};
const family = {
  family_id: familyId,
  display_name: "Gia đình thử nghiệm",
  role: "ACCOUNT_OWNER" as const,
  owner_account_id: actor.accountId,
  version: 1,
  authorization_version: 1
};
const inviteId = "71000000-0000-4000-8000-000000000022";
const invite = {
  invite_id: inviteId,
  family_id: familyId,
  requested_role: "CAREGIVER" as const,
  child_profile_ids: [],
  state: "PENDING" as const,
  expires_at: "2026-07-23T10:00:00.000Z",
  version: 1
};
const childProfileId = "74000000-0000-4000-8000-000000000022";
const childProfile = {
  child_profile_id: childProfileId,
  family_id: familyId,
  nickname: "Bé Mây",
  age_band: "24_35_MONTHS" as const,
  language_mode: "VI" as const,
  status: "ACTIVE" as const,
  version: 1
};
const sharedDeviceId = "76000000-0000-4000-8000-000000000022";
const sharedMode = {
  mode_id: "75000000-0000-4000-8000-000000000022",
  family_id: familyId,
  device_id: sharedDeviceId,
  state: "ADULT_READY" as const,
  parent_mode_expires_at: null,
  offline_authorization: null,
  parent_inactivity_seconds: 300,
  access: "CONFIGURE" as const,
  version: 1,
  authorization_version: 1
};

describe("Household HTTP contract seam", () => {
  let application: NestFastifyApplication;
  const identity = { authenticate: vi.fn(() => Promise.resolve(actor)) };
  const household = {
    createFamily: vi.fn(() => Promise.resolve({ family_id: familyId })),
    getFamily: vi.fn(() => Promise.resolve(family)),
    updateFamily: vi.fn(() => Promise.resolve({ ...family, version: 2 })),
    createFamilyInvite: vi.fn(() => Promise.resolve(invite)),
    getFamilyInvite: vi.fn(() => Promise.resolve(invite)),
    acceptFamilyInvite: vi.fn(() =>
      Promise.resolve({
        member_id: "72000000-0000-4000-8000-000000000022",
        family_id: familyId,
        account_id: actor.accountId,
        role: "CAREGIVER",
        status: "ACTIVE",
        child_profile_ids: [],
        version: 1,
        authorization_version: 1
      })
    ),
    declineFamilyInvite: vi.fn(() => Promise.resolve({ ...invite, state: "DECLINED" })),
    listFamilyMembers: vi.fn(() => Promise.resolve([])),
    getFamilyDirectory: vi.fn(() =>
      Promise.resolve({
        family_id: familyId,
        members: [],
        pending_invitations: [{ ...invite, masked_recipient: "i***@example.test" }],
        can_invite: true
      })
    ),
    updateFamilyMember: vi.fn(),
    revokeFamilyMember: vi.fn(),
    createChildProfile: vi.fn(() => Promise.resolve(childProfile)),
    listChildProfiles: vi.fn(() => Promise.resolve([childProfile])),
    getChildProfile: vi.fn(() => Promise.resolve(childProfile)),
    updateChildProfile: vi.fn(() => Promise.resolve({ ...childProfile, version: 2 })),
    archiveChildProfile: vi.fn(() =>
      Promise.resolve({ ...childProfile, status: "ARCHIVED" as const, version: 2 })
    ),
    getSharedDeviceMode: vi.fn(() => Promise.resolve(sharedMode)),
    enableSharedDeviceMode: vi.fn(() => Promise.resolve(sharedMode)),
    enterSharedDeviceParentMode: vi.fn(() =>
      Promise.resolve({
        ...sharedMode,
        state: "PARENT_MODE" as const,
        parent_mode_expires_at: "2026-07-22T10:05:00.000Z",
        version: 2
      })
    ),
    exitSharedDeviceParentMode: vi.fn(() => Promise.resolve({ ...sharedMode, version: 3 })),
    disableSharedDeviceMode: vi.fn(() =>
      Promise.resolve({ ...sharedMode, state: "DISABLED" as const, version: 4 })
    )
  };

  beforeEach(async () => {
    vi.clearAllMocks();
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(IdentityService)
      .useValue(identity)
      .overrideProvider(HouseholdService)
      .useValue(household)
      .compile();
    application = module.createNestApplication<NestFastifyApplication>(new FastifyAdapter());
    await application.init();
    await application.getHttpAdapter().getInstance().ready();
  });

  afterEach(async () => {
    await application.close();
  });

  it("creates a Household through the released POST contract", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/families",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "household-http-key-0001",
        "x-correlation-id": correlationId
      },
      payload: { display_name: family.display_name }
    });

    expect(response.statusCode).toBe(201);
    expect(response.headers["x-correlation-id"]).toBe(correlationId);
    expect(response.json()).toEqual({ family_id: familyId });
    expect(household.createFamily).toHaveBeenCalledWith(
      actor,
      { display_name: family.display_name },
      { idempotencyKey: "household-http-key-0001", correlationId }
    );
  });

  it("returns the authorized Household projection", async () => {
    const response = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual(family);
    expect(household.getFamily).toHaveBeenCalledWith(actor, familyId, correlationId);
  });

  it("requires idempotency and caller correlation headers for PATCH", async () => {
    const response = await application.inject({
      method: "PATCH",
      url: `/v1/families/${familyId}`,
      headers: { authorization: "Bearer synthetic-token" },
      payload: { display_name: "Tên mới", expected_version: 1 }
    });

    expect(response.statusCode).toBe(400);
    expect(response.json()).toMatchObject({ code: "TRACE_CONTEXT_MISSING" });
    expect(household.updateFamily).not.toHaveBeenCalled();
  });

  it("rejects undeclared Household fields before the service boundary", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/families",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "household-http-key-0002",
        "x-correlation-id": correlationId
      },
      payload: { display_name: family.display_name, owner_account_id: actor.accountId }
    });

    expect(response.statusCode).toBe(400);
    expect(household.createFamily).not.toHaveBeenCalled();
  });

  it("creates an explicit-scope invitation through the released contract", async () => {
    const payload = {
      recipient: "invited@example.test",
      requested_role: "CAREGIVER",
      child_profile_ids: [],
      expires_in_hours: 24
    };
    const response = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/invites`,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "household-invite-key-0001",
        "x-correlation-id": correlationId
      },
      payload
    });
    expect(response.statusCode).toBe(201);
    expect(response.json()).toEqual(invite);
    expect(household.createFamilyInvite).toHaveBeenCalledWith(actor, familyId, payload, {
      idempotencyKey: "household-invite-key-0001",
      correlationId
    });
  });

  it("requires a purpose-bound proof to accept an invitation", async () => {
    const proof = "p".repeat(32);
    const response = await application.inject({
      method: "POST",
      url: `/v1/family-invites/${inviteId}/accept`,
      headers: {
        authorization: "Bearer synthetic-token",
        "x-invite-proof": proof,
        "idempotency-key": "household-accept-key-0001",
        "x-correlation-id": correlationId
      }
    });
    expect(response.statusCode).toBe(200);
    expect(household.acceptFamilyInvite).toHaveBeenCalledWith(actor, inviteId, proof, {
      idempotencyKey: "household-accept-key-0001",
      correlationId
    });
  });

  it("creates and reads a minimal child profile through the nested contract", async () => {
    const payload = {
      nickname: childProfile.nickname,
      age_band: childProfile.age_band,
      language_mode: childProfile.language_mode
    };
    const created = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/child-profiles`,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "child-profile-http-key-0001",
        "x-correlation-id": correlationId
      },
      payload
    });
    expect(created.statusCode).toBe(201);
    expect(created.json()).toEqual(childProfile);
    expect(household.createChildProfile).toHaveBeenCalledWith(actor, familyId, payload, {
      idempotencyKey: "child-profile-http-key-0001",
      correlationId
    });

    const read = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}/child-profiles/${childProfileId}`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });
    expect(read.statusCode).toBe(200);
    expect(read.json()).toEqual(childProfile);
    expect(household.getChildProfile).toHaveBeenCalledWith(
      actor,
      familyId,
      childProfileId,
      correlationId
    );
  });

  it("exposes the authorized member, invitation and ChildProfile collections", async () => {
    const directory = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}/directory`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });
    const children = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}/child-profiles`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });

    expect(directory.statusCode).toBe(200);
    expect(directory.json()).toMatchObject({
      family_id: familyId,
      pending_invitations: [{ masked_recipient: "i***@example.test" }]
    });
    expect(children.statusCode).toBe(200);
    expect(children.json()).toEqual([childProfile]);
    expect(household.getFamilyDirectory).toHaveBeenCalledWith(actor, familyId, correlationId);
    expect(household.listChildProfiles).toHaveBeenCalledWith(actor, familyId, correlationId);
  });

  it("dispatches the complete shared-device route family with command metadata", async () => {
    const headers = {
      authorization: "Bearer synthetic-token",
      "idempotency-key": "shared-device-http-key-0001",
      "x-correlation-id": correlationId
    };
    const read = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}/shared-device-mode?device_id=${sharedDeviceId}`,
      headers: { authorization: headers.authorization, "x-correlation-id": correlationId }
    });
    const enabled = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/shared-device-mode/enable`,
      headers,
      payload: { device_id: sharedDeviceId }
    });
    const entered = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/shared-device-mode/enter-parent-mode`,
      headers,
      payload: { device_id: sharedDeviceId, expected_version: 1 }
    });
    const exited = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/shared-device-mode/exit-parent-mode`,
      headers,
      payload: { device_id: sharedDeviceId, expected_version: 2 }
    });
    const stepUpIntentId = "77000000-0000-4000-8000-000000000022";
    const disabled = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/shared-device-mode/disable`,
      headers,
      payload: {
        device_id: sharedDeviceId,
        expected_version: 3,
        step_up_intent_id: stepUpIntentId
      }
    });

    expect([
      read.statusCode,
      enabled.statusCode,
      entered.statusCode,
      exited.statusCode,
      disabled.statusCode
    ]).toEqual([200, 201, 200, 200, 200]);
    expect(household.getSharedDeviceMode).toHaveBeenCalledWith(
      actor,
      familyId,
      sharedDeviceId,
      correlationId
    );
    expect(household.enableSharedDeviceMode).toHaveBeenCalledWith(actor, familyId, sharedDeviceId, {
      idempotencyKey: headers["idempotency-key"],
      correlationId
    });
    expect(household.enterSharedDeviceParentMode).toHaveBeenCalledWith(
      actor,
      familyId,
      { device_id: sharedDeviceId, expected_version: 1 },
      { idempotencyKey: headers["idempotency-key"], correlationId }
    );
    expect(household.exitSharedDeviceParentMode).toHaveBeenCalledWith(
      actor,
      familyId,
      { device_id: sharedDeviceId, expected_version: 2 },
      { idempotencyKey: headers["idempotency-key"], correlationId }
    );
    expect(household.disableSharedDeviceMode).toHaveBeenCalledWith(
      actor,
      familyId,
      {
        device_id: sharedDeviceId,
        expected_version: 3,
        step_up_intent_id: stepUpIntentId
      },
      { idempotencyKey: headers["idempotency-key"], correlationId }
    );
  });

  it.each(["exact_date_of_birth", "child_credential", "photo", "voice", "free_text"])(
    "rejects forbidden child-profile field %s before the service boundary",
    async (field) => {
      const response = await application.inject({
        method: "POST",
        url: `/v1/families/${familyId}/child-profiles`,
        headers: {
          authorization: "Bearer synthetic-token",
          "idempotency-key": `child-forbidden-${field}-key`,
          "x-correlation-id": correlationId
        },
        payload: {
          nickname: childProfile.nickname,
          age_band: childProfile.age_band,
          language_mode: childProfile.language_mode,
          [field]: "forbidden"
        }
      });
      expect(response.statusCode).toBe(422);
      expect(response.json()).toMatchObject({ code: "CHILD_PROFILE_MINIMUM_DATA" });
      expect(household.createChildProfile).not.toHaveBeenCalled();
    }
  );

  it("preserves an omitted nickname on update and exposes archive as a versioned command", async () => {
    const updatePayload = {
      age_band: "36_47_MONTHS" as const,
      language_mode: "BRIDGE_VI_EN" as const,
      expected_version: 1
    };
    const updated = await application.inject({
      method: "PATCH",
      url: `/v1/families/${familyId}/child-profiles/${childProfileId}`,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "child-profile-update-key-0001",
        "x-correlation-id": correlationId
      },
      payload: updatePayload
    });
    expect(updated.statusCode).toBe(200);
    expect(household.updateChildProfile).toHaveBeenCalledWith(
      actor,
      familyId,
      childProfileId,
      updatePayload,
      { idempotencyKey: "child-profile-update-key-0001", correlationId }
    );

    const archived = await application.inject({
      method: "POST",
      url: `/v1/families/${familyId}/child-profiles/${childProfileId}/archive`,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "child-profile-archive-key-0001",
        "x-correlation-id": correlationId
      },
      payload: { expected_version: 2 }
    });
    expect(archived.statusCode).toBe(200);
    expect(archived.json()).toMatchObject({ status: "ARCHIVED", version: 2 });
  });

  it("keeps the deprecated create route compatible without creating a child principal", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/child-profiles",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "legacy-child-profile-key-0001",
        "x-correlation-id": correlationId
      },
      payload: {
        family_id: familyId,
        nickname: childProfile.nickname,
        age_band: childProfile.age_band
      }
    });
    expect(response.statusCode).toBe(201);
    expect(response.json()).toEqual({ child_profile_id: childProfileId });
    expect(household.createChildProfile).toHaveBeenCalledWith(
      actor,
      familyId,
      {
        nickname: childProfile.nickname,
        age_band: childProfile.age_band,
        language_mode: "VI"
      },
      { idempotencyKey: "legacy-child-profile-key-0001", correlationId }
    );
  });
});

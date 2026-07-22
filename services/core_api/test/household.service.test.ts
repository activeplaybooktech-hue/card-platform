/* eslint-disable @typescript-eslint/unbound-method -- Vitest assertions intentionally inspect injected method mocks. */
import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyInviteProjection,
  FamilyMemberProjection,
  FamilyProjection
} from "@active-playbook/domain";
import { describe, expect, it, vi } from "vitest";
import { HmacIdentityDigester } from "../src/identity/identity.crypto.js";
import type { IdentityClock } from "../src/identity/identity.ports.js";
import type { HouseholdRepository } from "../src/household/household.ports.js";
import { HouseholdService } from "../src/household/household.service.js";

const now = new Date("2026-07-22T10:00:00.000Z");
const clock: IdentityClock = { now: () => now };
const digester = new HmacIdentityDigester("synthetic-household-service-test-secret");
const actor: AuthenticatedAdult = {
  accountId: "20000000-0000-4000-8000-000000000021",
  sessionId: "30000000-0000-4000-8000-000000000021",
  authenticatedAt: new Date("2026-07-22T09:50:00.000Z"),
  authorizationVersion: 1
};
const command = {
  idempotencyKey: "household-service-key-0001",
  correlationId: "60000000-0000-4000-8000-000000000021"
};
const createResult: CreateFamilyResult = {
  family_id: "70000000-0000-4000-8000-000000000021"
};
const householdName = "Gia đình thử nghiệm";
const projection: FamilyProjection = {
  family_id: createResult.family_id,
  display_name: householdName,
  role: "ACCOUNT_OWNER",
  owner_account_id: actor.accountId,
  version: 1,
  authorization_version: 1
};
const inviteProjection: FamilyInviteProjection = {
  invite_id: "71000000-0000-4000-8000-000000000021",
  family_id: createResult.family_id,
  requested_role: "CAREGIVER",
  child_profile_ids: [],
  state: "PENDING",
  expires_at: "2026-07-23T10:00:00.000Z",
  version: 1
};
const memberProjection: FamilyMemberProjection = {
  member_id: "72000000-0000-4000-8000-000000000021",
  family_id: createResult.family_id,
  account_id: "73000000-0000-4000-8000-000000000021",
  role: "CAREGIVER",
  status: "ACTIVE",
  child_profile_ids: [],
  version: 1,
  authorization_version: 1
};

const createRepository = (): HouseholdRepository => ({
  createFamily: vi.fn(() => Promise.resolve(createResult)),
  getFamily: vi.fn(() => Promise.resolve(projection)),
  updateFamily: vi.fn(() => Promise.resolve({ ...projection, version: 2 })),
  createFamilyInvite: vi.fn(() => Promise.resolve(inviteProjection)),
  getFamilyInvite: vi.fn(() => Promise.resolve(inviteProjection)),
  acceptFamilyInvite: vi.fn(() => Promise.resolve(memberProjection)),
  declineFamilyInvite: vi.fn(() => Promise.resolve(inviteProjection)),
  revokeFamilyInvite: vi.fn(() =>
    Promise.resolve<FamilyInviteProjection>({ ...inviteProjection, state: "REVOKED" })
  ),
  listFamilyMembers: vi.fn(() => Promise.resolve([memberProjection])),
  updateFamilyMember: vi.fn(() => Promise.resolve(memberProjection)),
  revokeFamilyMember: vi.fn(() =>
    Promise.resolve({
      resource_id: memberProjection.member_id,
      version: 2,
      authorization_version: 2
    })
  )
});

describe("HouseholdService", () => {
  it("fingerprints the create payload and delegates the authenticated actor", async () => {
    const repository = createRepository();
    const service = new HouseholdService(repository, clock, digester);

    await expect(
      service.createFamily(actor, { display_name: householdName }, command)
    ).resolves.toEqual(createResult);
    expect(repository.createFamily).toHaveBeenCalledWith(
      expect.objectContaining({
        actor,
        displayName: projection.display_name,
        command,
        fingerprint: digester.fingerprint({ display_name: projection.display_name }),
        now
      })
    );
  });

  it("allows an active Caregiver to read the Household projection", async () => {
    const repository = createRepository();
    vi.mocked(repository.getFamily).mockImplementation((input) => {
      expect(input.authorize("CAREGIVER")).toMatchObject({ allowed: true });
      return Promise.resolve({ ...projection, role: "CAREGIVER" });
    });
    const service = new HouseholdService(repository, clock, digester);

    await expect(
      service.getFamily(actor, projection.family_id, command.correlationId)
    ).resolves.toMatchObject({
      role: "CAREGIVER"
    });
  });

  it("denies a Caregiver update and requires administration auth within fifteen minutes", async () => {
    const repository = createRepository();
    const service = new HouseholdService(repository, clock, digester);

    await service.updateFamily(
      actor,
      projection.family_id,
      { display_name: "Tên mới", expected_version: 1 },
      command
    );
    const request = vi.mocked(repository.updateFamily).mock.calls[0]?.[0];
    expect(request).toBeDefined();
    if (request === undefined) {
      throw new Error("Expected one Household update request");
    }
    expect(request.authorize("CAREGIVER")).toMatchObject({
      allowed: false,
      reason: "ROLE_NOT_ALLOWED"
    });
    expect(request.authorize("FAMILY_ADMIN")).toMatchObject({ allowed: true });

    const staleActor = {
      ...actor,
      authenticatedAt: new Date("2026-07-22T09:44:59.999Z")
    };
    const staleRepository = createRepository();
    const staleService = new HouseholdService(staleRepository, clock, digester);
    await staleService.updateFamily(
      staleActor,
      projection.family_id,
      { expected_version: 1 },
      command
    );
    const staleRequest = vi.mocked(staleRepository.updateFamily).mock.calls[0]?.[0];
    expect(staleRequest?.authorize("ACCOUNT_OWNER")).toMatchObject({
      allowed: false,
      reason: "RECENT_AUTH_REQUIRED"
    });
  });

  it("normalizes and digests the invitation recipient without returning the raw proof", async () => {
    const repository = createRepository();
    const service = new HouseholdService(repository, clock, digester);
    await service.createFamilyInvite(
      actor,
      projection.family_id,
      {
        recipient: "  INVITED@EXAMPLE.TEST ",
        requested_role: "CAREGIVER",
        child_profile_ids: [],
        expires_in_hours: 24
      },
      command
    );
    const request = vi.mocked(repository.createFamilyInvite).mock.calls[0]?.[0];
    expect(request).toBeDefined();
    expect(request?.recipientDigest).toBe(digester.digest("invited@example.test"));
    expect(request?.inviteProof).toHaveLength(43);
    expect(request?.authorize("ACCOUNT_OWNER")).toMatchObject({ allowed: true });
    expect(request?.authorize("CAREGIVER")).toMatchObject({
      allowed: false,
      reason: "ROLE_NOT_ALLOWED"
    });
  });

  it("fails closed when an authenticated adult has no invitation subject binding", () => {
    const repository = createRepository();
    const service = new HouseholdService(repository, clock, digester);
    expect(() =>
      service.acceptFamilyInvite(actor, inviteProjection.invite_id, "p".repeat(32), command)
    ).toThrow(expect.objectContaining({ code: "AUTH_INVALID_CREDENTIALS" }));
    expect(repository.acceptFamilyInvite).not.toHaveBeenCalled();
  });
});

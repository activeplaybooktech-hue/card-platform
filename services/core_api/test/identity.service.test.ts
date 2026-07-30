/* eslint-disable @typescript-eslint/unbound-method -- Vitest assertions intentionally inspect injected method mocks. */
import type {
  AdultSessionProjection,
  AccountPreferencesProjection,
  AuthChallengeAcknowledgement,
  AuthSessionResult,
  AuthenticatedAdult,
  DeviceProjection,
  SecurityAlertProjection,
  StepUpIntentProjection,
  VersionedCommandResult
} from "@active-playbook/domain";
import { describe, expect, it, vi } from "vitest";
import { HmacIdentityDigester } from "../src/identity/identity.crypto.js";
import { identityError } from "../src/identity/identity.errors.js";
import type {
  IdentityClock,
  IdentityProviderRegistry,
  IdentityRepository,
  StoredChallenge
} from "../src/identity/identity.ports.js";
import { IdentityService } from "../src/identity/identity.service.js";

const now = new Date("2026-07-22T10:00:00.000Z");
const clock: IdentityClock = { now: () => now };
const digester = new HmacIdentityDigester("test-only-digester-secret-that-is-not-a-provider-key");
const acknowledgement: AuthChallengeAcknowledgement = {
  challenge_id: "10000000-0000-4000-8000-000000000001",
  expires_at: "2026-07-22T10:10:00.000Z",
  accepted: true
};
const sessionResult: AuthSessionResult = {
  account_id: "20000000-0000-4000-8000-000000000001",
  session_id: "30000000-0000-4000-8000-000000000001",
  authorization_version: 1
};
const versionedResult: VersionedCommandResult = {
  resource_id: sessionResult.account_id,
  version: 2,
  authorization_version: 2
};
const stepUpResult: StepUpIntentProjection = {
  step_up_intent_id: "40000000-0000-4000-8000-000000000001",
  purpose: "REVOKE_ALL",
  expires_at: "2026-07-22T10:05:00.000Z",
  methods: ["PASSKEY", "EMAIL_OTP"]
};
const deviceResult: DeviceProjection = {
  device_id: "70000000-0000-4000-8000-000000000001",
  display_name: "Điện thoại gia đình",
  platform: "ANDROID",
  app_version: "1.0.0",
  trust_state: "UNTRUSTED",
  last_seen_at: now.toISOString(),
  version: 1,
  authorization_version: 1
};
const listedSession: AdultSessionProjection = {
  session_id: sessionResult.session_id,
  device_id: deviceResult.device_id,
  state: "ACTIVE",
  issued_at: "2026-07-22T09:00:00.000Z",
  last_seen_at: now.toISOString(),
  expires_at: "2026-07-22T11:00:00.000Z",
  version: 1,
  authorization_version: 1
};

const createRepository = (): IdentityRepository => ({
  authenticateSessionToken: vi.fn(() =>
    Promise.resolve({
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    })
  ),
  getAdult: vi.fn(() =>
    Promise.resolve({
      account_id: sessionResult.account_id,
      display_name: null,
      locale: "vi-VN",
      status: "ACTIVE" as const,
      authorization_version: 1,
      version: 1
    })
  ),
  listFamilies: vi.fn(() => Promise.resolve([])),
  listDevices: vi.fn(() => Promise.resolve([deviceResult])),
  registerDevice: vi.fn(() => Promise.resolve(deviceResult)),
  revokeDevice: vi.fn(() => Promise.resolve(versionedResult)),
  listSessions: vi.fn(() => Promise.resolve([listedSession])),
  getSecurityAlert: vi.fn(() =>
    Promise.resolve<SecurityAlertProjection>({
      alert_id: "71000000-0000-4000-8000-000000000001",
      alert_type: "NEW_DEVICE",
      channel: "IN_APP",
      device_id: deviceResult.device_id,
      device_platform: "ANDROID",
      occurred_at: now.toISOString(),
      observed_at: now.toISOString(),
      seen_at: null,
      status: "UNREAD",
      access: "MANAGE",
      version: 1
    })
  ),
  acknowledgeSecurityAlert: vi.fn(
    (input: Parameters<IdentityRepository["acknowledgeSecurityAlert"]>[0]) =>
      Promise.resolve<SecurityAlertProjection>({
        alert_id: input.alertId,
        alert_type: "NEW_DEVICE",
        channel: "IN_APP",
        device_id: deviceResult.device_id,
        device_platform: "ANDROID",
        occurred_at: now.toISOString(),
        observed_at: now.toISOString(),
        seen_at: now.toISOString(),
        status: "ACKNOWLEDGED",
        access: "MANAGE",
        version: 2
      })
  ),
  getAccountPreferences: vi.fn(() =>
    Promise.resolve<AccountPreferencesProjection>({
      text_size: "STANDARD",
      reduce_motion: false,
      captions: true,
      language: "VI",
      data_saver: true,
      access: "MANAGE",
      version: 1
    })
  ),
  saveAccountPreferences: vi.fn(
    (input: Parameters<IdentityRepository["saveAccountPreferences"]>[0]) =>
      Promise.resolve<AccountPreferencesProjection>({
        text_size: input.textSize,
        reduce_motion: input.reduceMotion,
        captions: input.captions,
        language: input.language,
        data_saver: input.dataSaver,
        access: "MANAGE",
        version: 2
      })
  ),
  revokeSession: vi.fn(() => Promise.resolve(versionedResult)),
  replayChallengeRequest: vi.fn(() => Promise.resolve(undefined)),
  storeChallenge: vi.fn(() => Promise.resolve(acknowledgement)),
  getChallenge: vi.fn(() => Promise.resolve(undefined)),
  replayChallengeVerification: vi.fn(() => Promise.resolve(undefined)),
  recordChallengeFailure: vi.fn(() => Promise.resolve(undefined)),
  completeChallenge: vi.fn(() => Promise.resolve(sessionResult)),
  createStepUpIntent: vi.fn(() => Promise.resolve(stepUpResult)),
  addAuthenticationFactor: vi.fn(() => Promise.resolve(versionedResult)),
  completeRecovery: vi.fn(() => Promise.resolve(sessionResult)),
  revokeCurrentSession: vi.fn(() => Promise.resolve(versionedResult)),
  revokeAllSessions: vi.fn(() => Promise.resolve(versionedResult))
});

const createProvider = (): IdentityProviderRegistry => ({
  enabledMethods: () => ["PASSKEY", "EMAIL_OTP"],
  requestChallenge: vi.fn(() =>
    Promise.resolve({
      reference: "provider-reference",
      expiresAt: new Date("2026-07-22T10:10:00.000Z"),
      maxAttempts: 5
    })
  ),
  verifyChallenge: vi.fn(() => Promise.resolve({ verified: false })),
  verifyBearerToken: vi.fn(() =>
    Promise.resolve({
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    })
  ),
  enrollFactor: vi.fn(() =>
    Promise.resolve({
      factorReference: "50000000-0000-4000-8000-000000000001"
    })
  ),
  completeRecovery: vi.fn(() =>
    Promise.resolve({
      factorReference: "50000000-0000-4000-8000-000000000002",
      sessionExpiresAt: new Date("2026-07-22T11:00:00.000Z")
    })
  )
});

const metadata = {
  idempotencyKey: "test-idempotency-key-0001",
  correlationId: "60000000-0000-4000-8000-000000000001"
};

describe("IdentityService", () => {
  it("accepts only a Core API opaque session token on business routes", async () => {
    const repository = createRepository();
    const provider = createProvider();
    vi.mocked(repository.authenticateSessionToken).mockRejectedValue(
      identityError("AUTH_INVALID_CREDENTIALS")
    );
    const service = new IdentityService(repository, provider, clock, digester);

    await expect(service.authenticate("Bearer provider-jwt")).rejects.toMatchObject({
      code: "AUTH_INVALID_CREDENTIALS"
    });
    expect(provider.verifyBearerToken).not.toHaveBeenCalled();
  });

  it("normalizes and digests the subject before persistence", async () => {
    const repository = createRepository();
    const provider = createProvider();
    const service = new IdentityService(repository, provider, clock, digester);

    await expect(
      service.requestChallenge(
        { purpose: "LOGIN", method: "EMAIL_OTP", subject: "  Adult@Example.Test " },
        metadata
      )
    ).resolves.toEqual(acknowledgement);

    const persisted = vi.mocked(repository.storeChallenge).mock.calls[0]?.[0];
    expect(persisted).toBeDefined();
    if (persisted === undefined) {
      throw new Error("Expected the challenge repository call");
    }
    expect(persisted.subjectDigest).toBe(digester.digest("adult@example.test"));
    expect(JSON.stringify(persisted)).not.toContain("Adult@Example.Test");
    expect(provider.requestChallenge).toHaveBeenCalledWith(
      expect.objectContaining({ challengeId: persisted.challengeId })
    );
  });

  it("returns a completed challenge request replay before invoking the provider", async () => {
    const repository = createRepository();
    const provider = createProvider();
    vi.mocked(repository.replayChallengeRequest).mockResolvedValue(acknowledgement);
    const service = new IdentityService(repository, provider, clock, digester);

    await expect(
      service.requestChallenge(
        { purpose: "LOGIN", method: "EMAIL_OTP", subject: "adult@example.test" },
        metadata
      )
    ).resolves.toEqual(acknowledgement);
    expect(provider.requestChallenge).not.toHaveBeenCalled();
    expect(repository.storeChallenge).not.toHaveBeenCalled();
  });

  it("records an invalid proof without returning account information", async () => {
    const challenge: StoredChallenge = {
      id: acknowledgement.challenge_id,
      purpose: "LOGIN",
      method: "EMAIL_OTP",
      subjectDigest: digester.digest("adult@example.test"),
      status: "PENDING",
      attemptCount: 0,
      maxAttempts: 5,
      expiresAt: new Date(acknowledgement.expires_at),
      accountId: null,
      version: 1
    };
    const repository = createRepository();
    vi.mocked(repository.getChallenge).mockResolvedValue(challenge);
    const service = new IdentityService(repository, createProvider(), clock, digester);

    await expect(
      service.verifyChallenge(challenge.id, { proof: "invalid-proof" }, metadata)
    ).rejects.toMatchObject({ code: "AUTH_INVALID_CREDENTIALS" });
    expect(repository.recordChallengeFailure).toHaveBeenCalledWith(
      expect.objectContaining({ challengeId: challenge.id, expectedVersion: 1 })
    );
    expect(repository.completeChallenge).not.toHaveBeenCalled();
  });

  it("returns a completed verification replay without rechecking provider proof", async () => {
    const challenge: StoredChallenge = {
      id: acknowledgement.challenge_id,
      purpose: "LOGIN",
      method: "EMAIL_OTP",
      subjectDigest: digester.digest("adult@example.test"),
      status: "CONSUMED",
      attemptCount: 0,
      maxAttempts: 5,
      expiresAt: new Date(acknowledgement.expires_at),
      accountId: sessionResult.account_id,
      version: 2
    };
    const repository = createRepository();
    const provider = createProvider();
    vi.mocked(repository.getChallenge).mockResolvedValue(challenge);
    vi.mocked(repository.replayChallengeVerification).mockResolvedValue(sessionResult);
    const service = new IdentityService(repository, provider, clock, digester);

    await expect(
      service.verifyChallenge(challenge.id, { proof: "same-proof" }, metadata)
    ).resolves.toEqual(sessionResult);
    expect(provider.verifyChallenge).not.toHaveBeenCalled();
  });

  it("creates a five-minute purpose-bound step-up intent for device revocation", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const actor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    };

    await service.createStepUpIntent(
      actor,
      { purpose: "DEVICE_REVOKE", return_intent: "security-device-list" },
      metadata
    );

    expect(repository.createStepUpIntent).toHaveBeenCalledWith(
      expect.objectContaining({
        purpose: "DEVICE_REVOKE",
        actionDigest: digester.digest("step-up:DEVICE_REVOKE"),
        expiresAt: new Date("2026-07-22T10:05:00.000Z")
      })
    );
  });

  it("rejects revoke-all when recent authentication is older than five minutes", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const actor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: new Date("2026-07-22T09:54:59.999Z"),
      authorizationVersion: 1
    };

    await expect(
      service.revokeAllSessions(
        actor,
        { expected_authorization_version: 1, reason_code: "USER_REQUEST" },
        metadata
      )
    ).rejects.toMatchObject({ code: "AUTH_RECENT_LOGIN_REQUIRED" });
    expect(repository.revokeAllSessions).not.toHaveBeenCalled();
  });

  it("passes an action-bound step-up digest to the factor transaction", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const actor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    };

    await service.addAuthenticationFactor(
      actor,
      {
        factor_type: "PASSKEY",
        step_up_intent_id: stepUpResult.step_up_intent_id,
        expected_version: 1
      },
      metadata
    );

    expect(repository.addAuthenticationFactor).toHaveBeenCalledWith(
      expect.objectContaining({
        actor,
        actionDigest: digester.digest("step-up:FACTOR_CHANGE"),
        stepUpIntentId: stepUpResult.step_up_intent_id
      })
    );
  });

  it("digests an installation reference and never passes raw integrity evidence to persistence", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const actor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    };
    const installationReference = "synthetic-installation-reference-0001";
    const integrityReference = "80000000-0000-4000-8000-000000000001";

    await expect(
      service.registerCurrentAdultDevice(
        actor,
        {
          installation_reference: installationReference,
          platform: "ANDROID",
          app_version: "1.0.0",
          display_name: "Điện thoại gia đình",
          integrity_result_reference: integrityReference
        },
        metadata
      )
    ).resolves.toEqual(deviceResult);

    const persisted = vi.mocked(repository.registerDevice).mock.calls[0]?.[0];
    expect(persisted).toBeDefined();
    expect(persisted?.installationReferenceDigest).toBe(digester.digest(installationReference));
    expect(persisted?.integrityResultProvided).toBe(true);
    expect(JSON.stringify(persisted)).not.toContain(installationReference);
    expect(JSON.stringify(persisted)).not.toContain(integrityReference);
  });

  it("enforces the device five-minute and session fifteen-minute recent-login boundaries", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const deviceActor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: new Date("2026-07-22T09:54:59.999Z"),
      authorizationVersion: 1
    };
    const sessionActor: AuthenticatedAdult = {
      ...deviceActor,
      authenticatedAt: new Date("2026-07-22T09:44:59.999Z")
    };

    await expect(
      service.revokeCurrentAdultDevice(
        deviceActor,
        deviceResult.device_id,
        { expected_authorization_version: 1, reason_code: "USER_REQUEST" },
        metadata
      )
    ).rejects.toMatchObject({ code: "AUTH_RECENT_LOGIN_REQUIRED" });
    await expect(
      service.revokeCurrentAdultSession(
        sessionActor,
        listedSession.session_id,
        { expected_authorization_version: 1, reason_code: "USER_REQUEST" },
        metadata
      )
    ).rejects.toMatchObject({ code: "AUTH_RECENT_LOGIN_REQUIRED" });
    expect(repository.revokeDevice).not.toHaveBeenCalled();
    expect(repository.revokeSession).not.toHaveBeenCalled();
  });

  it("binds revoke commands to their step-up purpose and allowlists free-form reasons", async () => {
    const repository = createRepository();
    const service = new IdentityService(repository, createProvider(), clock, digester);
    const actor: AuthenticatedAdult = {
      accountId: sessionResult.account_id,
      sessionId: sessionResult.session_id,
      authenticatedAt: now,
      authorizationVersion: 1
    };

    await service.revokeCurrentAdultSession(
      actor,
      listedSession.session_id,
      {
        expected_authorization_version: 1,
        reason_code: "ghi chú có thể chứa dữ liệu riêng tư",
        step_up_intent_id: stepUpResult.step_up_intent_id
      },
      metadata
    );

    expect(repository.revokeSession).toHaveBeenCalledWith(
      expect.objectContaining({
        reasonCode: "UNSPECIFIED",
        actionDigest: digester.digest("step-up:SESSION_REVOKE"),
        stepUpIntentId: stepUpResult.step_up_intent_id
      })
    );
  });
});

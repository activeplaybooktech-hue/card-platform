import Ajv2020 from "ajv/dist/2020.js";
import addFormats from "ajv-formats";
import {
  evaluateHouseholdCommand,
  type HouseholdCommandId
} from "../../packages/ts/authz/src/index.js";
import type { HouseholdRole } from "../../packages/ts/domain/src/household.js";
import { randomUUID } from "node:crypto";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { Pool, type PoolClient } from "pg";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { PostgresHouseholdRepository } from "../../services/core_api/src/household/household.repository.js";
import { HmacIdentityDigester } from "../../services/core_api/src/identity/identity.crypto.js";
import { PostgresIdentityRepository } from "../../services/core_api/src/identity/identity.repository.js";

const databaseUrl = process.env.AP_DATABASE_URL;
if (databaseUrl === undefined) {
  throw new Error("AP_DATABASE_URL is required for Identity integration tests");
}

const pool = new Pool({ connectionString: databaseUrl, max: 4 });
const digester = new HmacIdentityDigester(
  "synthetic-integration-digester-secret-with-no-production-value"
);
const repository = new PostgresIdentityRepository(databaseUrl, digester);
const householdRepository = new PostgresHouseholdRepository(databaseUrl, digester);

interface AdultFixture {
  readonly accountId: string;
  readonly sessionId: string;
  readonly authenticatedAt: Date;
  readonly authorizationVersion: number;
  readonly subjectDigest: string;
}

const accountIds: string[] = [];
const familyIds: string[] = [];
const challengeIds: string[] = [];

const validateEventPayload = async (
  eventType: string,
  payload: Record<string, unknown>
): Promise<boolean> => {
  const schema = JSON.parse(
    await readFile(
      resolve(process.cwd(), `contracts/schemas/events/${eventType}.payload.schema.json`),
      "utf8"
    )
  ) as Record<string, unknown>;
  const ajv = new Ajv2020({ allErrors: true, strict: true });
  addFormats(ajv);
  for (const keyword of [
    "x-event-id",
    "x-idempotency-key",
    "x-ordering-version",
    "x-partition-key",
    "x-privacy-classification",
    "x-producer"
  ]) {
    ajv.addKeyword({ keyword, schemaType: "string" });
  }
  const validate = ajv.compile(schema);
  return validate(payload);
};

const insertAdult = async (client: PoolClient, label: string): Promise<AdultFixture> => {
  const accountId = randomUUID();
  const sessionId = randomUUID();
  const subject = `${label}-${accountId}@example.test`.toLocaleLowerCase("en-US");
  accountIds.push(accountId);
  await client.query(
    `insert into auth.users (id, aud, role, email, created_at, updated_at)
     values ($1, 'authenticated', 'authenticated', $2, now(), now())`,
    [accountId, subject]
  );
  await client.query(
    `insert into iam.profile (user_id, display_name, locale)
     values ($1, $2, 'vi-VN')`,
    [accountId, `Synthetic ${label}`]
  );
  await client.query(
    `insert into iam.adult_session (
       id, user_id, session_reference_digest, expires_at, authorization_version
     ) values ($1, $2, $3, now() + interval '1 hour', 1)`,
    [sessionId, accountId, digester.digest(sessionId)]
  );
  return {
    accountId,
    sessionId,
    authenticatedAt: new Date(),
    authorizationVersion: 1,
    subjectDigest: digester.digest(subject)
  };
};

const insertAdditionalSession = async (
  client: PoolClient,
  adult: AdultFixture
): Promise<AdultFixture> => {
  const sessionId = randomUUID();
  await client.query(
    `insert into iam.adult_session (
       id, user_id, session_reference_digest, expires_at, authorization_version
     ) values ($1, $2, $3, now() + interval '1 hour', $4)`,
    [sessionId, adult.accountId, digester.digest(sessionId), adult.authorizationVersion]
  );
  return { ...adult, sessionId };
};

const householdAuthorization =
  (
    commandId: Extract<HouseholdCommandId, "IH_HOUSEHOLD_READ" | "IH_HOUSEHOLD_UPDATE">,
    actor: AdultFixture,
    now: Date
  ) =>
  (role: HouseholdRole) =>
    evaluateHouseholdCommand(
      commandId,
      {
        actorType: "HOUSEHOLD_MEMBER",
        membershipActive: true,
        role,
        authenticatedAt: actor.authenticatedAt
      },
      now
    );

describe("Identity PostgreSQL runtime", () => {
  let primary: AdultFixture;
  let outsider: AdultFixture;
  let revocable: AdultFixture;
  let auditFailure: AdultFixture;
  let factorAdult: AdultFixture;
  let recoveryAdult: AdultFixture;
  let deviceAdult: AdultFixture;
  let deviceControl: AdultFixture;
  let sessionAdult: AdultFixture;
  let sessionTarget: AdultFixture;
  let quotaAdult: AdultFixture;
  let householdCreator: AdultFixture;
  let householdOutsider: AdultFixture;
  let householdAdmin: AdultFixture;
  let householdCaregiver: AdultFixture;
  let householdAuditFailure: AdultFixture;
  let householdOutboxFailure: AdultFixture;
  let invitedAdult: AdultFixture;
  let raceInvitedAdult: AdultFixture;
  let acceptedMemberId: string;
  let inviteChildId: string;
  let primaryFamilyId: string;
  let createdHouseholdId: string;

  beforeAll(async () => {
    const client = await pool.connect();
    try {
      await client.query("begin");
      primary = await insertAdult(client, "Primary");
      outsider = await insertAdult(client, "Outsider");
      revocable = await insertAdult(client, "Revocable");
      auditFailure = await insertAdult(client, "AuditFailure");
      factorAdult = await insertAdult(client, "Factor");
      recoveryAdult = await insertAdult(client, "Recovery");
      deviceAdult = await insertAdult(client, "Device");
      deviceControl = await insertAdditionalSession(client, deviceAdult);
      sessionAdult = await insertAdult(client, "Session");
      sessionTarget = await insertAdditionalSession(client, sessionAdult);
      quotaAdult = await insertAdult(client, "DeviceQuota");
      householdCreator = await insertAdult(client, "HouseholdCreator");
      householdOutsider = await insertAdult(client, "HouseholdOutsider");
      householdAdmin = await insertAdult(client, "HouseholdAdmin");
      householdCaregiver = await insertAdult(client, "HouseholdCaregiver");
      householdAuditFailure = await insertAdult(client, "HouseholdAuditFailure");
      householdOutboxFailure = await insertAdult(client, "HouseholdOutboxFailure");
      invitedAdult = await insertAdult(client, "InvitedAdult");
      raceInvitedAdult = await insertAdult(client, "RaceInvitedAdult");
      primaryFamilyId = randomUUID();
      familyIds.push(primaryFamilyId);
      await client.query(
        `insert into family.family (id, display_name, owner_user_id)
         values ($1, 'Synthetic Household', $2)`,
        [primaryFamilyId, primary.accountId]
      );
      await client.query(
        `insert into family.family_member (
           family_id, user_id, role, status, joined_at
         ) values ($1, $2, 'ACCOUNT_OWNER', 'ACTIVE', now())`,
        [primaryFamilyId, primary.accountId]
      );
      await client.query("commit");
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  });

  afterAll(async () => {
    await pool.query("grant insert on audit.audit_log to core_api_identity");
    if (challengeIds.length > 0) {
      await pool.query("delete from iam.auth_challenge where id = any($1::uuid[])", [challengeIds]);
    }
    if (familyIds.length > 0) {
      await pool.query("delete from family.family where id = any($1::uuid[])", [familyIds]);
    }
    if (accountIds.length > 0) {
      await pool.query("delete from auth.users where id = any($1::uuid[])", [accountIds]);
      await pool.query("delete from iam.idempotency_record where actor_id = any($1::text[])", [
        accountIds
      ]);
    }
    await householdRepository.close();
    await repository.close();
    await pool.end();
  });

  it("returns only the active adult's own account and Household projections", async () => {
    await expect(repository.getAdult(primary, randomUUID())).resolves.toMatchObject({
      account_id: primary.accountId,
      status: "ACTIVE",
      authorization_version: 1,
      version: 1
    });
    await expect(repository.listFamilies(primary, randomUUID())).resolves.toEqual([
      {
        family_id: primaryFamilyId,
        display_name: "Synthetic Household",
        role: "ACCOUNT_OWNER",
        version: 1,
        authorization_version: 1
      }
    ]);
  });

  it("rejects a forged cross-account session binding", async () => {
    await expect(
      repository.getAdult({ ...primary, sessionId: outsider.sessionId }, randomUUID())
    ).rejects.toMatchObject({ code: "SESSION_REVOKED" });
    await expect(
      repository.getAdult({ ...primary, authorizationVersion: 99 }, randomUUID())
    ).rejects.toMatchObject({ code: "SESSION_REVOKED" });
  });

  it("replays an identical challenge command and rejects a changed fingerprint", async () => {
    const now = new Date();
    const firstChallengeId = randomUUID();
    const replacementChallengeId = randomUUID();
    challengeIds.push(firstChallengeId, replacementChallengeId);
    const command = {
      idempotencyKey: `integration-challenge-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const common = {
      purpose: "LOGIN" as const,
      method: "EMAIL_OTP" as const,
      subjectDigest: digester.digest("integration-adult@example.test"),
      providerReferenceDigest: digester.digest("synthetic-provider-reference"),
      expiresAt: new Date(now.getTime() + 10 * 60 * 1000),
      maxAttempts: 5,
      command,
      fingerprint: digester.fingerprint({ purpose: "LOGIN", method: "EMAIL_OTP" }),
      now
    };

    const first = await repository.storeChallenge({ challengeId: firstChallengeId, ...common });
    const replay = await repository.storeChallenge({
      challengeId: replacementChallengeId,
      ...common
    });

    expect(replay).toEqual(first);
    await expect(
      repository.storeChallenge({
        challengeId: randomUUID(),
        ...common,
        fingerprint: digester.fingerprint({ purpose: "LOGIN", method: "PASSKEY" })
      })
    ).rejects.toMatchObject({ code: "IDEMPOTENCY_KEY_REUSED" });

    const audit = await pool.query<{ count: string }>(
      `select count(*)::text as count from audit.audit_log
       where action = 'IH_AUTH_CHALLENGE_REQUEST' and resource_id = $1`,
      [firstChallengeId]
    );
    expect(Number(audit.rows[0]?.count)).toBe(1);
  });

  it("revokes once, replays safely, and emits one schema-valid audit/outbox pair", async () => {
    const command = {
      idempotencyKey: `integration-revoke-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const input = {
      actor: revocable,
      command,
      fingerprint: digester.fingerprint({ sessionId: revocable.sessionId }),
      now: new Date()
    };

    const first = await repository.revokeCurrentSession(input);
    const replay = await repository.revokeCurrentSession(input);
    expect(replay).toEqual(first);
    await expect(repository.getAdult(revocable, randomUUID())).rejects.toMatchObject({
      code: "SESSION_REVOKED"
    });

    const audit = await pool.query<{ count: string }>(
      `select count(*)::text as count from audit.audit_log
       where action = 'IH_AUTH_LOGOUT_CURRENT' and resource_id = $1`,
      [revocable.sessionId]
    );
    const outbox = await pool.query<{ event_type: string; payload: Record<string, unknown> }>(
      `select event_type, payload from audit.domain_event_outbox
       where event_type = 'SessionRevoked' and payload->>'session_id' = $1`,
      [revocable.sessionId]
    );
    expect(Number(audit.rows[0]?.count)).toBe(1);
    expect(outbox.rows).toHaveLength(1);
    const event = outbox.rows[0];
    if (event === undefined) {
      throw new Error("Expected one SessionRevoked event");
    }
    expect(await validateEventPayload("SessionRevoked", event.payload)).toBe(true);
  });

  it("registers minimal device metadata and revokes every linked authorization path atomically", async () => {
    const now = new Date();
    const installationReference = `synthetic-installation-${randomUUID()}`;
    const integrityReference = randomUUID();
    const registrationCommand = {
      idempotencyKey: `integration-device-register-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const registrationInput = {
      actor: deviceAdult,
      installationReferenceDigest: digester.digest(installationReference),
      platform: "ANDROID" as const,
      appVersion: "1.0.0",
      displayName: "Synthetic family phone",
      integrityResultProvided: true,
      command: registrationCommand,
      fingerprint: digester.fingerprint({
        installationReference,
        integrityReference,
        platform: "ANDROID"
      }),
      now
    };

    const registered = await repository.registerDevice(registrationInput);
    expect(await repository.registerDevice(registrationInput)).toEqual(registered);
    expect(registered).toMatchObject({
      platform: "ANDROID",
      trust_state: "UNTRUSTED",
      version: 1,
      authorization_version: 1
    });
    await expect(repository.listDevices(deviceAdult, randomUUID())).resolves.toEqual([registered]);

    const stored = await pool.query<{
      installation_reference_digest: string;
      integrity_state: string;
      device_id: string | null;
      serialized_audit: string;
      serialized_event: string;
    }>(
      `select d.installation_reference_digest, d.integrity_state, s.device_id,
              coalesce((select string_agg(metadata::text, ' ')
                from audit.audit_log where resource_id = d.id::text), '') as serialized_audit,
              coalesce((select string_agg(payload::text, ' ')
                from audit.domain_event_outbox
                where event_type = 'DeviceTrustChanged'
                  and payload->>'device_id' = d.id::text), '') as serialized_event
       from iam.device_registration d
       join iam.adult_session s on s.id = $2
       where d.id = $1`,
      [registered.device_id, deviceAdult.sessionId]
    );
    expect(stored.rows[0]).toMatchObject({
      installation_reference_digest: digester.digest(installationReference),
      integrity_state: "UNKNOWN",
      device_id: registered.device_id
    });
    expect(JSON.stringify(stored.rows[0])).not.toContain(installationReference);
    expect(JSON.stringify(stored.rows[0])).not.toContain(integrityReference);

    const sharedDeviceFamilyId = randomUUID();
    familyIds.push(sharedDeviceFamilyId);
    await pool.query(
      `with inserted_family as (
         insert into family.family (id, display_name, owner_user_id)
         values ($1, 'Synthetic shared device family', $2)
         returning id
       )
       insert into family.family_member (
         family_id, user_id, role, status, joined_at
       )
       select id, $2, 'ACCOUNT_OWNER', 'ACTIVE', $3 from inserted_family`,
      [sharedDeviceFamilyId, deviceAdult.accountId, now]
    );
    await pool.query(
      `insert into iam.shared_device_mode (
         family_id, device_id, state, configured_by_user_id,
         active_adult_user_id, parent_mode_expires_at,
         version, authorization_version, created_at, updated_at
       ) values ($1, $2, 'PARENT_MODE', $3, $3, $4, 3, 7, $5, $5)`,
      [
        sharedDeviceFamilyId,
        registered.device_id,
        deviceAdult.accountId,
        new Date(now.getTime() + 300_000),
        now
      ]
    );

    await expect(
      repository.revokeDevice({
        actor: outsider,
        deviceId: registered.device_id,
        expectedAuthorizationVersion: 1,
        reasonCode: "USER_REQUEST",
        actionDigest: digester.digest("step-up:DEVICE_REVOKE"),
        command: {
          idempotencyKey: `integration-device-foreign-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ deviceId: registered.device_id, foreign: true }),
        now: new Date(now.getTime() + 1000)
      })
    ).rejects.toMatchObject({ code: "SERVICE_PERMISSION_DENIED" });
    await expect(
      repository.revokeDevice({
        actor: deviceControl,
        deviceId: registered.device_id,
        expectedAuthorizationVersion: 99,
        reasonCode: "USER_REQUEST",
        actionDigest: digester.digest("step-up:DEVICE_REVOKE"),
        command: {
          idempotencyKey: `integration-device-stale-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ deviceId: registered.device_id, expected: 99 }),
        now: new Date(now.getTime() + 2000)
      })
    ).rejects.toMatchObject({
      code: "STALE_RESOURCE_VERSION",
      details: { current_version: 1 }
    });

    const revokeCommand = {
      idempotencyKey: `integration-device-revoke-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const revokeInput = {
      actor: deviceControl,
      deviceId: registered.device_id,
      expectedAuthorizationVersion: 1,
      reasonCode: "USER_REQUEST",
      actionDigest: digester.digest("step-up:DEVICE_REVOKE"),
      command: revokeCommand,
      fingerprint: digester.fingerprint({ deviceId: registered.device_id, expected: 1 }),
      now: new Date(now.getTime() + 3000)
    };
    const revoked = await repository.revokeDevice(revokeInput);
    expect(await repository.revokeDevice(revokeInput)).toEqual(revoked);
    expect(revoked).toMatchObject({
      resource_id: registered.device_id,
      version: 2,
      authorization_version: 2
    });
    await expect(repository.getAdult(deviceAdult, randomUUID())).rejects.toMatchObject({
      code: "SESSION_REVOKED"
    });
    await expect(repository.getAdult(deviceControl, randomUUID())).resolves.toMatchObject({
      account_id: deviceControl.accountId
    });
    await expect(repository.listDevices(deviceControl, randomUUID())).resolves.toEqual([
      expect.objectContaining({
        device_id: registered.device_id,
        trust_state: "REVOKED",
        version: 2,
        authorization_version: 2
      })
    ]);
    const sharedMode = await pool.query<{
      state: string;
      active_adult_user_id: string | null;
      parent_mode_expires_at: Date | null;
      version: number;
      authorization_version: string | number;
    }>(
      `select state, active_adult_user_id, parent_mode_expires_at,
              version, authorization_version
       from iam.shared_device_mode where device_id = $1`,
      [registered.device_id]
    );
    expect(sharedMode.rows[0]).toMatchObject({
      state: "REVOKED",
      active_adult_user_id: null,
      parent_mode_expires_at: null,
      version: 4,
      authorization_version: "8"
    });
    await expect(
      repository.revokeDevice({
        ...revokeInput,
        actor: deviceControl,
        command: {
          idempotencyKey: `integration-device-terminal-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ deviceId: registered.device_id, terminal: true })
      })
    ).rejects.toMatchObject({ code: "DEVICE_ALREADY_REVOKED" });
    await expect(
      repository.registerDevice({
        ...registrationInput,
        actor: deviceControl,
        command: {
          idempotencyKey: `integration-device-reregister-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ installationReference, reregister: true }),
        now: new Date(now.getTime() + 4000)
      })
    ).rejects.toMatchObject({ code: "DEVICE_ALREADY_REVOKED" });

    const events = await pool.query<{ event_type: string; payload: Record<string, unknown> }>(
      `select event_type, payload from audit.domain_event_outbox
       where payload->>'device_id' = $1
         and event_type in ('DeviceTrustChanged', 'SessionRevoked', 'SharedDeviceModeChanged')
       order by occurred_at, event_type`,
      [registered.device_id]
    );
    expect(events.rows.map((event) => event.event_type).sort()).toEqual([
      "DeviceTrustChanged",
      "DeviceTrustChanged",
      "SessionRevoked",
      "SharedDeviceModeChanged"
    ]);
    for (const event of events.rows) {
      expect(await validateEventPayload(event.event_type, event.payload)).toBe(true);
    }
  });

  it("revokes one owned session with stale, terminal, replay, and cross-account guards", async () => {
    const now = new Date();
    const sessionsBefore = await repository.listSessions(sessionAdult, randomUUID());
    expect(sessionsBefore.map((session) => session.session_id)).toEqual(
      expect.arrayContaining([sessionAdult.sessionId, sessionTarget.sessionId])
    );

    await expect(
      repository.revokeSession({
        actor: outsider,
        sessionId: sessionTarget.sessionId,
        expectedAuthorizationVersion: 1,
        reasonCode: "USER_REQUEST",
        actionDigest: digester.digest("step-up:SESSION_REVOKE"),
        command: {
          idempotencyKey: `integration-session-foreign-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ sessionId: sessionTarget.sessionId, foreign: true }),
        now
      })
    ).rejects.toMatchObject({ code: "SERVICE_PERMISSION_DENIED" });
    await expect(
      repository.revokeSession({
        actor: sessionAdult,
        sessionId: sessionTarget.sessionId,
        expectedAuthorizationVersion: 99,
        reasonCode: "USER_REQUEST",
        actionDigest: digester.digest("step-up:SESSION_REVOKE"),
        command: {
          idempotencyKey: `integration-session-stale-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ sessionId: sessionTarget.sessionId, expected: 99 }),
        now
      })
    ).rejects.toMatchObject({
      code: "STALE_RESOURCE_VERSION",
      details: { current_version: 1 }
    });

    const command = {
      idempotencyKey: `integration-session-revoke-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const input = {
      actor: sessionAdult,
      sessionId: sessionTarget.sessionId,
      expectedAuthorizationVersion: 1,
      reasonCode: "USER_REQUEST",
      actionDigest: digester.digest("step-up:SESSION_REVOKE"),
      command,
      fingerprint: digester.fingerprint({ sessionId: sessionTarget.sessionId, expected: 1 }),
      now: new Date(now.getTime() + 1000)
    };
    const revoked = await repository.revokeSession(input);
    expect(await repository.revokeSession(input)).toEqual(revoked);
    expect(revoked).toMatchObject({
      resource_id: sessionTarget.sessionId,
      version: 2,
      authorization_version: 2
    });
    await expect(repository.getAdult(sessionTarget, randomUUID())).rejects.toMatchObject({
      code: "SESSION_REVOKED"
    });
    await expect(
      repository.revokeSession({
        ...input,
        command: {
          idempotencyKey: `integration-session-terminal-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ sessionId: sessionTarget.sessionId, terminal: true })
      })
    ).rejects.toMatchObject({ code: "SESSION_ALREADY_REVOKED" });

    const event = await pool.query<{ event_type: string; payload: Record<string, unknown> }>(
      `select event_type, payload from audit.domain_event_outbox
       where event_type = 'SessionRevoked' and payload->>'session_id' = $1`,
      [sessionTarget.sessionId]
    );
    expect(event.rows).toHaveLength(1);
    const payload = event.rows[0]?.payload;
    expect(payload).toBeDefined();
    if (payload === undefined) {
      throw new Error("Expected one targeted SessionRevoked event");
    }
    expect(await validateEventPayload("SessionRevoked", payload)).toBe(true);
  });

  it("enforces trusted-device capacity from the active authorization policy", async () => {
    const policy = await pool.query<{ maximum: number }>(
      `select max_trusted_devices_per_account as maximum
       from iam.authorization_policy where is_active`
    );
    expect(policy.rows[0]?.maximum).toBe(3);
    for (let index = 0; index < 3; index += 1) {
      await pool.query(
        `insert into iam.device_registration (
           user_id, installation_reference_digest, platform, app_version,
           trust_state, authorization_version, last_seen_at
         ) values ($1, $2, 'WEB', '1.0.0', 'TRUSTED', 1, now())`,
        [
          quotaAdult.accountId,
          digester.digest(`quota-device-${quotaAdult.accountId}-${String(index)}`)
        ]
      );
    }
    await expect(
      pool.query(
        `insert into iam.device_registration (
           user_id, installation_reference_digest, platform, app_version,
           trust_state, authorization_version, last_seen_at
         ) values ($1, $2, 'WEB', '1.0.0', 'TRUSTED', 1, now())`,
        [quotaAdult.accountId, digester.digest(`quota-device-${quotaAdult.accountId}-overflow`)]
      )
    ).rejects.toThrow(/DEVICE_LIMIT_REACHED/u);
  });

  it("binds a consumed step-up intent to one factor change and emits a valid event", async () => {
    const now = new Date();
    const intentId = randomUUID();
    challengeIds.push(intentId);
    const actionDigest = digester.digest("step-up:FACTOR_CHANGE");
    await repository.createStepUpIntent({
      actor: factorAdult,
      intentId,
      purpose: "FACTOR_CHANGE",
      method: "PASSKEY",
      methods: ["PASSKEY", "EMAIL_OTP"],
      actionDigest,
      returnIntentDigest: digester.digest("return-to-security-settings"),
      expiresAt: new Date(now.getTime() + 5 * 60 * 1000),
      command: {
        idempotencyKey: `integration-step-up-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ purpose: "FACTOR_CHANGE" }),
      now
    });
    const challenge = await repository.getChallenge(intentId);
    expect(challenge).toBeDefined();
    if (challenge === undefined) {
      throw new Error("Expected the step-up challenge");
    }
    await repository.completeChallenge({
      challenge,
      accountId: factorAdult.accountId,
      providerSessionId: factorAdult.sessionId,
      authenticatedAt: new Date(now.getTime() + 1000),
      sessionExpiresAt: new Date(now.getTime() + 60 * 60 * 1000),
      command: {
        idempotencyKey: `integration-step-up-verify-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ intentId, proof: "synthetic" }),
      now: new Date(now.getTime() + 1000)
    });

    const command = {
      idempotencyKey: `integration-factor-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const input = {
      actor: factorAdult,
      factorType: "PASSKEY" as const,
      factorReference: randomUUID(),
      stepUpIntentId: intentId,
      actionDigest,
      expectedVersion: 1,
      command,
      fingerprint: digester.fingerprint({ factorType: "PASSKEY", intentId }),
      now: new Date(now.getTime() + 2000)
    };
    const first = await repository.addAuthenticationFactor(input);
    const replay = await repository.addAuthenticationFactor(input);
    expect(first).toMatchObject({
      resource_id: factorAdult.accountId,
      version: 2,
      authorization_version: 2
    });
    expect(replay).toEqual(first);

    const outbox = await pool.query<{ payload: Record<string, unknown> }>(
      `select payload from audit.domain_event_outbox
       where event_type = 'AuthenticationFactorChanged'
         and payload->>'account_id' = $1
       order by occurred_at desc`,
      [factorAdult.accountId]
    );
    expect(outbox.rows).toHaveLength(1);
    const event = outbox.rows[0];
    if (event === undefined) {
      throw new Error("Expected one AuthenticationFactorChanged event");
    }
    expect(await validateEventPayload("AuthenticationFactorChanged", event.payload)).toBe(true);
  });

  it("completes recovery atomically, rotates sessions, and emits schema-valid events", async () => {
    const now = new Date();
    const recoveryId = randomUUID();
    challengeIds.push(recoveryId);
    await repository.storeChallenge({
      challengeId: recoveryId,
      purpose: "RECOVERY",
      method: "EMAIL_OTP",
      subjectDigest: digester.digest("recovery-integration@example.test"),
      providerReferenceDigest: digester.digest("synthetic-recovery-reference"),
      expiresAt: new Date(now.getTime() + 10 * 60 * 1000),
      maxAttempts: 5,
      command: {
        idempotencyKey: `integration-recovery-request-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ purpose: "RECOVERY", recoveryId }),
      now
    });
    const challenge = await repository.getChallenge(recoveryId);
    expect(challenge).toBeDefined();
    if (challenge === undefined) {
      throw new Error("Expected the recovery challenge");
    }
    await repository.completeChallenge({
      challenge,
      accountId: recoveryAdult.accountId,
      authenticatedAt: new Date(now.getTime() + 1000),
      sessionExpiresAt: new Date(now.getTime() + 60 * 60 * 1000),
      command: {
        idempotencyKey: `integration-recovery-verify-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ recoveryId, proof: "synthetic" }),
      now: new Date(now.getTime() + 1000)
    });

    const command = {
      idempotencyKey: `integration-recovery-complete-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const input = {
      recoveryId,
      verificationReference: recoveryId,
      factorReference: randomUUID(),
      sessionExpiresAt: new Date(now.getTime() + 60 * 60 * 1000),
      expectedVersion: 1,
      command,
      fingerprint: digester.fingerprint({ recoveryId, expectedVersion: 1 }),
      now: new Date(now.getTime() + 2000)
    };
    const first = await repository.completeRecovery(input);
    const replay = await repository.completeRecovery(input);
    expect(first).toMatchObject({
      account_id: recoveryAdult.accountId,
      authorization_version: 2
    });
    expect(replay).toEqual(first);

    const sessions = await pool.query<{ id: string; state: string; authorization_version: string }>(
      `select id, state, authorization_version from iam.adult_session
       where user_id = $1 order by issued_at`,
      [recoveryAdult.accountId]
    );
    expect(sessions.rows).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ id: recoveryAdult.sessionId, state: "REVOKED" }),
        expect.objectContaining({
          id: first.session_id,
          state: "ACTIVE",
          authorization_version: "2"
        })
      ])
    );

    const outbox = await pool.query<{ event_type: string; payload: Record<string, unknown> }>(
      `select event_type, payload from audit.domain_event_outbox
       where payload->>'account_id' = $1
         and event_type in ('RecoveryChanged', 'AuthenticationFactorChanged', 'SessionRevoked')
       order by occurred_at`,
      [recoveryAdult.accountId]
    );
    expect(outbox.rows.map((row) => row.event_type).sort()).toEqual([
      "AuthenticationFactorChanged",
      "RecoveryChanged",
      "RecoveryChanged",
      "SessionRevoked"
    ]);
    for (const event of outbox.rows) {
      expect(await validateEventPayload(event.event_type, event.payload)).toBe(true);
    }
  });

  it("creates one Household and initial Owner membership for a delivered-twice command", async () => {
    const now = new Date();
    const command = {
      idempotencyKey: `integration-household-create-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const input = {
      actor: householdCreator,
      displayName: "Synthetic Created Household",
      command,
      fingerprint: digester.fingerprint({ display_name: "Synthetic Created Household" }),
      now
    };

    const [first, replay] = await Promise.all([
      householdRepository.createFamily(input),
      householdRepository.createFamily(input)
    ]);
    expect(replay).toEqual(first);
    createdHouseholdId = first.family_id;
    familyIds.push(createdHouseholdId);
    await expect(
      householdRepository.createFamily({
        ...input,
        displayName: "Changed payload",
        fingerprint: digester.fingerprint({ display_name: "Changed payload" })
      })
    ).rejects.toMatchObject({ code: "IDEMPOTENCY_KEY_REUSED" });

    const aggregate = await pool.query<{
      family_count: string;
      owner_count: string;
      coadmin_count: string;
    }>(
      `select
         (select count(*)::text from family.family where id = $1) as family_count,
         (select count(*)::text from family.family_member
           where family_id = $1 and role = 'ACCOUNT_OWNER' and status = 'ACTIVE') as owner_count,
         (select count(*)::text from family.family_member
           where family_id = $1 and role = 'FAMILY_ADMIN' and status = 'ACTIVE') as coadmin_count`,
      [createdHouseholdId]
    );
    expect(aggregate.rows[0]).toEqual({
      family_count: "1",
      owner_count: "1",
      coadmin_count: "0"
    });

    const audit = await pool.query<{ count: string }>(
      `select count(*)::text as count from audit.audit_log
       where action = 'IH_HOUSEHOLD_CREATE' and resource_id = $1
         and metadata->>'outcome' = 'SUCCESS'`,
      [createdHouseholdId]
    );
    expect(audit.rows[0]?.count).toBe("1");
    const events = await pool.query<{ event_type: string; payload: Record<string, unknown> }>(
      `select event_type, payload from audit.domain_event_outbox
       where payload->>'family_id' = $1
         and event_type in ('HouseholdChanged', 'MembershipChanged')
       order by event_type`,
      [createdHouseholdId]
    );
    expect(events.rows.map((event) => event.event_type)).toEqual([
      "HouseholdChanged",
      "MembershipChanged"
    ]);
    for (const event of events.rows) {
      expect(await validateEventPayload(event.event_type, event.payload)).toBe(true);
    }

    await pool.query(
      `insert into family.family_member (family_id, user_id, role, status, joined_at)
       values ($1, $2, 'FAMILY_ADMIN', 'ACTIVE', now()),
              ($1, $3, 'CAREGIVER', 'ACTIVE', now())`,
      [createdHouseholdId, householdAdmin.accountId, householdCaregiver.accountId]
    );
  });

  it("returns only an active member projection and audits cross-Household denial", async () => {
    const now = new Date();
    await expect(
      householdRepository.getFamily({
        actor: householdCreator,
        familyId: createdHouseholdId,
        correlationId: randomUUID(),
        now,
        authorize: householdAuthorization("IH_HOUSEHOLD_READ", householdCreator, now)
      })
    ).resolves.toMatchObject({
      family_id: createdHouseholdId,
      role: "ACCOUNT_OWNER",
      owner_account_id: householdCreator.accountId,
      version: 1,
      authorization_version: 1
    });

    const deniedCorrelationId = randomUUID();
    await expect(
      householdRepository.getFamily({
        actor: householdOutsider,
        familyId: createdHouseholdId,
        correlationId: deniedCorrelationId,
        now,
        authorize: householdAuthorization("IH_HOUSEHOLD_READ", householdOutsider, now)
      })
    ).rejects.toMatchObject({ code: "FAMILY_ACCESS_DENIED" });
    const deniedAudit = await pool.query<{ count: string }>(
      `select count(*)::text as count from audit.audit_log
       where action = 'IH_HOUSEHOLD_READ' and resource_id = $1
         and correlation_id = $2 and metadata->>'outcome' = 'DENY'`,
      [createdHouseholdId, deniedCorrelationId]
    );
    expect(deniedAudit.rows[0]?.count).toBe("1");
  });

  it("applies role, recent-auth and expected-version guards with one update winner", async () => {
    const initialNow = new Date();
    const ownerCommand = {
      idempotencyKey: `integration-household-update-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const ownerInput = {
      actor: householdCreator,
      familyId: createdHouseholdId,
      displayName: "Owner update",
      expectedVersion: 1,
      command: ownerCommand,
      fingerprint: digester.fingerprint({ display_name: "Owner update", expected_version: 1 }),
      now: initialNow,
      authorize: householdAuthorization("IH_HOUSEHOLD_UPDATE", householdCreator, initialNow)
    };
    const first = await householdRepository.updateFamily(ownerInput);
    const replay = await householdRepository.updateFamily(ownerInput);
    expect(first).toMatchObject({ version: 2, display_name: "Owner update" });
    expect(replay).toEqual(first);

    await expect(
      householdRepository.updateFamily({
        ...ownerInput,
        displayName: "Stale update",
        command: {
          idempotencyKey: `integration-household-stale-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ display_name: "Stale update", expected_version: 1 })
      })
    ).rejects.toMatchObject({ code: "STALE_RESOURCE_VERSION", details: { current_version: 2 } });

    const deniedNow = new Date();
    const expiredAdmin = {
      ...householdAdmin,
      authenticatedAt: new Date(deniedNow.getTime() - 900_001)
    };
    await expect(
      householdRepository.updateFamily({
        actor: expiredAdmin,
        familyId: createdHouseholdId,
        expectedVersion: 2,
        command: {
          idempotencyKey: `integration-household-expired-auth-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ expected_version: 2 }),
        now: deniedNow,
        authorize: householdAuthorization("IH_HOUSEHOLD_UPDATE", expiredAdmin, deniedNow)
      })
    ).rejects.toMatchObject({ code: "AUTH_RECENT_LOGIN_REQUIRED" });

    await expect(
      householdRepository.updateFamily({
        actor: householdCaregiver,
        familyId: createdHouseholdId,
        expectedVersion: 2,
        command: {
          idempotencyKey: `integration-household-caregiver-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ expected_version: 2 }),
        now: deniedNow,
        authorize: householdAuthorization("IH_HOUSEHOLD_UPDATE", householdCaregiver, deniedNow)
      })
    ).rejects.toMatchObject({ code: "FAMILY_ACCESS_DENIED" });

    const raceNow = new Date();
    const raceInputs = [
      {
        actor: householdCreator,
        displayName: "Owner race winner candidate",
        idempotencyKey: `integration-household-owner-race-${randomUUID()}`
      },
      {
        actor: householdAdmin,
        displayName: "Admin race winner candidate",
        idempotencyKey: `integration-household-admin-race-${randomUUID()}`
      }
    ] as const;
    const race = await Promise.allSettled(
      raceInputs.map((candidate) =>
        householdRepository.updateFamily({
          actor: candidate.actor,
          familyId: createdHouseholdId,
          displayName: candidate.displayName,
          expectedVersion: 2,
          command: { idempotencyKey: candidate.idempotencyKey, correlationId: randomUUID() },
          fingerprint: digester.fingerprint({
            display_name: candidate.displayName,
            expected_version: 2
          }),
          now: raceNow,
          authorize: householdAuthorization("IH_HOUSEHOLD_UPDATE", candidate.actor, raceNow)
        })
      )
    );
    expect(race.filter((result) => result.status === "fulfilled")).toHaveLength(1);
    const rejected = race.find((result) => result.status === "rejected");
    expect(rejected?.status).toBe("rejected");
    if (rejected?.status !== "rejected") {
      throw new Error("Expected one stale Household race loser");
    }
    expect(rejected.reason).toMatchObject({ code: "STALE_RESOURCE_VERSION" });

    const current = await pool.query<{ version: number }>(
      "select version from family.family where id = $1",
      [createdHouseholdId]
    );
    expect(current.rows[0]?.version).toBe(3);
  });

  it("keeps the minimal child-profile lifecycle scoped, versioned, and privacy-safe", async () => {
    const now = new Date();
    const owner = { ...householdCreator, authenticatedAt: now };
    const privateNickname = `Private Child ${randomUUID()}`;
    const createCommand = {
      idempotencyKey: `integration-child-create-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const createInput = {
      actor: owner,
      familyId: createdHouseholdId,
      nickname: privateNickname,
      ageBand: "24_35_MONTHS" as const,
      languageMode: "VI" as const,
      command: createCommand,
      fingerprint: digester.fingerprint({
        familyId: createdHouseholdId,
        nickname: privateNickname,
        age_band: "24_35_MONTHS",
        language_mode: "VI"
      }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_CHILD_CREATE",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    };
    const created = await householdRepository.createChildProfile(createInput);
    expect(await householdRepository.createChildProfile(createInput)).toEqual(created);
    expect(created).toMatchObject({
      family_id: createdHouseholdId,
      nickname: privateNickname,
      age_band: "24_35_MONTHS",
      language_mode: "VI",
      status: "ACTIVE",
      version: 1
    });

    const principal = await pool.query<{ count: string }>(
      "select count(*)::text as count from auth.users where id = $1",
      [created.child_profile_id]
    );
    expect(principal.rows[0]?.count).toBe("0");

    const readNow = new Date(now.getTime() + 1000);
    const caregiverRead = (role: HouseholdRole, childScopeGranted: boolean, active: boolean) =>
      evaluateHouseholdCommand(
        "IH_CHILD_READ",
        {
          actorType: "HOUSEHOLD_MEMBER",
          membershipActive: true,
          role,
          childScopeGranted,
          childProfileActive: active
        },
        readNow
      );
    await expect(
      householdRepository.getChildProfile({
        actor: householdCaregiver,
        familyId: createdHouseholdId,
        childProfileId: created.child_profile_id,
        correlationId: randomUUID(),
        now: readNow,
        authorize: caregiverRead
      })
    ).rejects.toMatchObject({ code: "FAMILY_ACCESS_DENIED" });
    await pool.query(
      `insert into family.member_child_scope (membership_id, child_profile_id, created_at)
       select id, $3, $4 from family.family_member
       where family_id = $1 and user_id = $2 and status = 'ACTIVE'`,
      [createdHouseholdId, householdCaregiver.accountId, created.child_profile_id, readNow]
    );
    await expect(
      householdRepository.getChildProfile({
        actor: householdCaregiver,
        familyId: createdHouseholdId,
        childProfileId: created.child_profile_id,
        correlationId: randomUUID(),
        now: readNow,
        authorize: caregiverRead
      })
    ).resolves.toEqual(created);

    const candidates = [
      {
        actor: owner,
        nickname: `Owner Child ${randomUUID()}`,
        ageBand: "36_47_MONTHS" as const,
        languageMode: "BRIDGE_VI_EN" as const,
        label: "owner"
      },
      {
        actor: { ...householdAdmin, authenticatedAt: now },
        nickname: `Admin Child ${randomUUID()}`,
        ageBand: "48_59_MONTHS" as const,
        languageMode: "EN" as const,
        label: "admin"
      }
    ];
    const race = await Promise.allSettled(
      candidates.map((candidate) =>
        householdRepository.updateChildProfile({
          actor: candidate.actor,
          familyId: createdHouseholdId,
          childProfileId: created.child_profile_id,
          nickname: candidate.nickname,
          ageBand: candidate.ageBand,
          languageMode: candidate.languageMode,
          expectedVersion: 1,
          command: {
            idempotencyKey: `integration-child-update-${candidate.label}-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({
            childProfileId: created.child_profile_id,
            nickname: candidate.nickname,
            ageBand: candidate.ageBand,
            languageMode: candidate.languageMode,
            expectedVersion: 1
          }),
          now: new Date(now.getTime() + 2000),
          authorize: (role: HouseholdRole) =>
            evaluateHouseholdCommand(
              "IH_CHILD_UPDATE",
              { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
              new Date(now.getTime() + 2000)
            )
        })
      )
    );
    expect(race.filter((result) => result.status === "fulfilled")).toHaveLength(1);
    const loser = race.find((result) => result.status === "rejected");
    expect(loser?.status).toBe("rejected");
    if (loser?.status !== "rejected") {
      throw new Error("Expected one stale child-profile update loser");
    }
    expect(loser.reason).toMatchObject({ code: "STALE_RESOURCE_VERSION" });

    const archiveNow = new Date(now.getTime() + 3000);
    const archiveCommand = {
      idempotencyKey: `integration-child-archive-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const archiveInput = {
      actor: owner,
      familyId: createdHouseholdId,
      childProfileId: created.child_profile_id,
      expectedVersion: 2,
      command: archiveCommand,
      fingerprint: digester.fingerprint({
        childProfileId: created.child_profile_id,
        expectedVersion: 2
      }),
      now: archiveNow,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_CHILD_ARCHIVE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            authenticatedAt: owner.authenticatedAt
          },
          archiveNow
        )
    };
    const archived = await householdRepository.archiveChildProfile(archiveInput);
    expect(await householdRepository.archiveChildProfile(archiveInput)).toEqual(archived);
    expect(archived).toMatchObject({ status: "ARCHIVED", version: 3 });
    await expect(
      householdRepository.getChildProfile({
        actor: householdCaregiver,
        familyId: createdHouseholdId,
        childProfileId: created.child_profile_id,
        correlationId: randomUUID(),
        now: archiveNow,
        authorize: caregiverRead
      })
    ).rejects.toMatchObject({ code: "FAMILY_ACCESS_DENIED" });
    await expect(
      householdRepository.getChildProfile({
        actor: owner,
        familyId: createdHouseholdId,
        childProfileId: created.child_profile_id,
        correlationId: randomUUID(),
        now: archiveNow,
        authorize: (role, childScopeGranted, active) =>
          evaluateHouseholdCommand(
            "IH_CHILD_READ",
            {
              actorType: "HOUSEHOLD_MEMBER",
              membershipActive: true,
              role,
              childScopeGranted,
              childProfileActive: active
            },
            archiveNow
          )
      })
    ).resolves.toEqual(archived);

    const evidence = await pool.query<{
      event_type: string;
      payload: Record<string, unknown>;
      audit_text: string;
      event_text: string;
    }>(
      `select event_type, payload,
              coalesce((select string_agg(metadata::text, ' ')
                from audit.audit_log where resource_id = $1), '') as audit_text,
              coalesce((select string_agg(payload::text, ' ')
                from audit.domain_event_outbox
                where event_type = 'ChildProfileChanged'
                  and payload->>'child_profile_id' = $1), '') as event_text
       from audit.domain_event_outbox
       where event_type = 'ChildProfileChanged'
         and payload->>'child_profile_id' = $1
       order by aggregate_version`,
      [created.child_profile_id]
    );
    expect(evidence.rows).toHaveLength(3);
    expect(evidence.rows.map((row) => row.payload.change_type)).toEqual([
      "CREATED",
      "UPDATED",
      "ARCHIVED"
    ]);
    for (const event of evidence.rows) {
      expect(await validateEventPayload(event.event_type, event.payload)).toBe(true);
    }
    const serializedEvidence = JSON.stringify(evidence.rows);
    expect(serializedEvidence).not.toContain(privateNickname);
    for (const candidate of candidates) {
      expect(serializedEvidence).not.toContain(candidate.nickname);
    }
  });

  it("keeps the exact Owner and Co-admin invariants in the database", async () => {
    await expect(
      pool.query(
        `update family.family_member
         set status = 'REVOKED', revoked_at = now(), version = version + 1
         where family_id = $1 and user_id = $2 and role = 'ACCOUNT_OWNER'`,
        [createdHouseholdId, householdCreator.accountId]
      )
    ).rejects.toThrow(/FAMILY_LAST_OWNER_REQUIRED/u);

    const roles = await pool.query<{ role: string; count: string }>(
      `select role, count(*)::text as count from family.family_member
       where family_id = $1 and status = 'ACTIVE'
         and role in ('ACCOUNT_OWNER', 'FAMILY_ADMIN')
       group by role order by role`,
      [createdHouseholdId]
    );
    expect(roles.rows).toEqual([
      { role: "ACCOUNT_OWNER", count: "1" },
      { role: "FAMILY_ADMIN", count: "1" }
    ]);
  });

  it("creates, previews, and accepts one purpose-bound invitation atomically", async () => {
    const now = new Date();
    inviteChildId = randomUUID();
    await pool.query(
      `insert into family.child_profile (
         id, family_id, nickname, age_band, language_mode, preferences
       ) values ($1, $2, 'Synthetic Child', '36_47_MONTHS', 'VI', '{}'::jsonb)`,
      [inviteChildId, createdHouseholdId]
    );
    const proof = `invite-proof-${randomUUID()}`;
    const createCommand = {
      idempotencyKey: `integration-invite-create-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const createInput = {
      actor: householdCreator,
      familyId: createdHouseholdId,
      recipientDigest: invitedAdult.subjectDigest,
      recipientHint: "i***@example.test",
      inviteProof: proof,
      requestedRole: "CAREGIVER" as const,
      childProfileIds: [inviteChildId],
      expiresAt: new Date(now.getTime() + 24 * 60 * 60 * 1000),
      command: createCommand,
      fingerprint: digester.fingerprint({
        familyId: createdHouseholdId,
        requestedRole: "CAREGIVER",
        childProfileIds: [inviteChildId]
      }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_INVITE_CREATE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            authenticatedAt: householdCreator.authenticatedAt
          },
          now
        )
    };
    const created = await householdRepository.createFamilyInvite(createInput);
    const replay = await householdRepository.createFamilyInvite(createInput);
    expect(replay).toEqual(created);
    expect(created).toMatchObject({
      family_id: createdHouseholdId,
      requested_role: "CAREGIVER",
      child_profile_ids: [inviteChildId],
      state: "PENDING",
      version: 1
    });
    expect(JSON.stringify(created)).not.toContain(proof);

    await expect(
      householdRepository.getFamilyInvite({
        actor: invitedAdult,
        inviteId: created.invite_id,
        inviteProof: `wrong-proof-${randomUUID()}`,
        correlationId: randomUUID(),
        now
      })
    ).rejects.toMatchObject({ code: "AUTH_INVALID_CREDENTIALS" });
    await expect(
      householdRepository.getFamilyInvite({
        actor: invitedAdult,
        inviteId: created.invite_id,
        inviteProof: proof,
        correlationId: randomUUID(),
        now
      })
    ).resolves.toEqual(created);

    const acceptCommand = {
      idempotencyKey: `integration-invite-accept-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const acceptInput = {
      actor: invitedAdult,
      inviteId: created.invite_id,
      inviteProof: proof,
      command: acceptCommand,
      fingerprint: digester.fingerprint({ inviteId: created.invite_id, proof }),
      now: new Date(now.getTime() + 1000)
    };
    const accepted = await householdRepository.acceptFamilyInvite(acceptInput);
    const acceptedReplay = await householdRepository.acceptFamilyInvite(acceptInput);
    expect(acceptedReplay).toEqual(accepted);
    expect(accepted).toMatchObject({
      family_id: createdHouseholdId,
      account_id: invitedAdult.accountId,
      role: "CAREGIVER",
      status: "ACTIVE",
      child_profile_ids: [inviteChildId],
      version: 1,
      authorization_version: 1
    });
    acceptedMemberId = accepted.member_id;

    const selfOnly = await householdRepository.listFamilyMembers({
      actor: invitedAdult,
      familyId: createdHouseholdId,
      correlationId: randomUUID(),
      now: new Date(now.getTime() + 2000),
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_MEMBER_LIST",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          new Date(now.getTime() + 2000)
        )
    });
    expect(selfOnly).toEqual([accepted]);

    const stored = await pool.query<{ token_digest: string; payload: Record<string, unknown> }>(
      `select i.token_digest,
              (select payload from audit.domain_event_outbox
               where event_type = 'HouseholdInviteChanged'
                 and payload->>'invite_id' = i.id::text
                 and payload->>'state' = 'ACCEPTED') as payload
       from family.household_invite i where i.id = $1`,
      [created.invite_id]
    );
    expect(stored.rows[0]?.token_digest).not.toBe(proof);
    expect(stored.rows[0]?.payload).toBeDefined();
    if (stored.rows[0]?.payload === undefined) {
      throw new Error("Expected one accepted invitation event");
    }
    expect(await validateEventPayload("HouseholdInviteChanged", stored.rows[0].payload)).toBe(true);
  });

  it("keeps declined and expired invitations terminal without creating membership", async () => {
    const now = new Date();
    const createInvite = (recipient: AdultFixture, proof: string, expiresAt: Date, label: string) =>
      householdRepository.createFamilyInvite({
        actor: householdCreator,
        familyId: createdHouseholdId,
        recipientDigest: recipient.subjectDigest,
        recipientHint: "a***@example.test",
        inviteProof: proof,
        requestedRole: "CAREGIVER",
        childProfileIds: [],
        expiresAt,
        command: {
          idempotencyKey: `integration-${label}-create-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ label, recipient: recipient.subjectDigest }),
        now,
        authorize: (role: HouseholdRole) =>
          evaluateHouseholdCommand(
            "IH_INVITE_CREATE",
            {
              actorType: "HOUSEHOLD_MEMBER",
              membershipActive: true,
              role,
              authenticatedAt: householdCreator.authenticatedAt
            },
            now
          )
      });

    const declineProof = `decline-proof-${randomUUID()}`;
    const declinedInvite = await createInvite(
      householdOutsider,
      declineProof,
      new Date(now.getTime() + 60 * 60 * 1000),
      "decline"
    );
    const declined = await householdRepository.declineFamilyInvite({
      actor: householdOutsider,
      inviteId: declinedInvite.invite_id,
      inviteProof: declineProof,
      command: {
        idempotencyKey: `integration-invite-decline-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ inviteId: declinedInvite.invite_id, action: "decline" }),
      now: new Date(now.getTime() + 1000)
    });
    expect(declined).toMatchObject({ state: "DECLINED", version: 2 });
    await expect(
      householdRepository.acceptFamilyInvite({
        actor: householdOutsider,
        inviteId: declinedInvite.invite_id,
        inviteProof: declineProof,
        command: {
          idempotencyKey: `integration-declined-accept-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ inviteId: declinedInvite.invite_id, action: "accept" }),
        now: new Date(now.getTime() + 2000)
      })
    ).rejects.toMatchObject({ code: "FAMILY_INVITE_ALREADY_USED" });

    const expiryProof = `expiry-proof-${randomUUID()}`;
    const expiredInvite = await createInvite(
      householdAuditFailure,
      expiryProof,
      new Date(now.getTime() + 1000),
      "expiry"
    );
    await expect(
      householdRepository.getFamilyInvite({
        actor: householdAuditFailure,
        inviteId: expiredInvite.invite_id,
        inviteProof: expiryProof,
        correlationId: randomUUID(),
        now: new Date(now.getTime() + 2000)
      })
    ).rejects.toMatchObject({ code: "FAMILY_INVITE_EXPIRED" });
    const terminalRows = await pool.query<{ status: string; membership_count: string }>(
      `select i.status,
              (select count(*)::text from family.family_member
               where family_id = i.family_id and user_id = $2) as membership_count
       from family.household_invite i where i.id = $1`,
      [expiredInvite.invite_id, householdAuditFailure.accountId]
    );
    expect(terminalRows.rows[0]).toEqual({ status: "EXPIRED", membership_count: "0" });
  });

  it("allows one membership update winner, increments authorization, and denies immediately after revoke", async () => {
    const now = new Date();
    const secondChildId = randomUUID();
    await pool.query(
      `insert into family.child_profile (
         id, family_id, nickname, age_band, language_mode, preferences
       ) values ($1, $2, 'Synthetic Child Two', '36_47_MONTHS', 'VI', '{}'::jsonb)`,
      [secondChildId, createdHouseholdId]
    );
    const candidates = [
      { actor: householdCreator, childProfileIds: [] as string[], label: "owner" },
      { actor: householdAdmin, childProfileIds: [secondChildId], label: "admin" }
    ];
    const race = await Promise.allSettled(
      candidates.map((candidate) =>
        householdRepository.updateFamilyMember({
          actor: candidate.actor,
          familyId: createdHouseholdId,
          memberId: acceptedMemberId,
          role: "CAREGIVER",
          childProfileIds: candidate.childProfileIds,
          expectedVersion: 1,
          command: {
            idempotencyKey: `integration-member-update-${candidate.label}-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({
            memberId: acceptedMemberId,
            childProfileIds: candidate.childProfileIds,
            expectedVersion: 1
          }),
          now,
          authorize: (actorRole: HouseholdRole, targetRole: HouseholdRole) =>
            evaluateHouseholdCommand(
              "IH_MEMBER_UPDATE",
              {
                actorType: "HOUSEHOLD_MEMBER",
                membershipActive: true,
                role: actorRole,
                targetRole,
                requestedRole: "CAREGIVER",
                authenticatedAt: candidate.actor.authenticatedAt
              },
              now
            )
        })
      )
    );
    expect(race.filter((result) => result.status === "fulfilled")).toHaveLength(1);
    const loser = race.find((result) => result.status === "rejected");
    expect(loser?.status).toBe("rejected");
    if (loser?.status !== "rejected") {
      throw new Error("Expected one stale membership update loser");
    }
    expect(loser.reason).toMatchObject({ code: "STALE_RESOURCE_VERSION" });
    const winner = race.find((result) => result.status === "fulfilled");
    if (winner?.status !== "fulfilled") {
      throw new Error("Expected one membership update winner");
    }
    expect(winner.value).toMatchObject({ version: 2, authorization_version: 2 });

    const revokeCommand = {
      idempotencyKey: `integration-member-revoke-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const revokeInput = {
      actor: householdCreator,
      familyId: createdHouseholdId,
      memberId: acceptedMemberId,
      expectedAuthorizationVersion: 2,
      reasonCode: "ACCESS_REMOVED",
      command: revokeCommand,
      fingerprint: digester.fingerprint({ memberId: acceptedMemberId, expectedVersion: 2 }),
      now: new Date(now.getTime() + 1000),
      authorize: (actorRole: HouseholdRole, targetRole: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_MEMBER_REVOKE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role: actorRole,
            targetRole,
            authenticatedAt: householdCreator.authenticatedAt
          },
          new Date(now.getTime() + 1000)
        )
    };
    const revoked = await householdRepository.revokeFamilyMember(revokeInput);
    expect(await householdRepository.revokeFamilyMember(revokeInput)).toEqual(revoked);
    expect(revoked).toMatchObject({
      resource_id: acceptedMemberId,
      version: 3,
      authorization_version: 3
    });
    await expect(
      householdRepository.getFamily({
        actor: invitedAdult,
        familyId: createdHouseholdId,
        correlationId: randomUUID(),
        now: new Date(now.getTime() + 2000),
        authorize: householdAuthorization(
          "IH_HOUSEHOLD_READ",
          invitedAdult,
          new Date(now.getTime() + 2000)
        )
      })
    ).rejects.toMatchObject({ code: "FAMILY_ACCESS_DENIED" });
  });

  it("commits only one terminal result in an invitation accept/revoke race", async () => {
    const now = new Date();
    const proof = `race-proof-${randomUUID()}`;
    const created = await householdRepository.createFamilyInvite({
      actor: householdCreator,
      familyId: createdHouseholdId,
      recipientDigest: raceInvitedAdult.subjectDigest,
      recipientHint: "r***@example.test",
      inviteProof: proof,
      requestedRole: "CAREGIVER",
      childProfileIds: [],
      expiresAt: new Date(now.getTime() + 60 * 60 * 1000),
      command: {
        idempotencyKey: `integration-race-invite-create-${randomUUID()}`,
        correlationId: randomUUID()
      },
      fingerprint: digester.fingerprint({ recipient: raceInvitedAdult.subjectDigest }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_INVITE_CREATE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            authenticatedAt: householdCreator.authenticatedAt
          },
          now
        )
    });
    const outcomes = await Promise.allSettled([
      householdRepository.acceptFamilyInvite({
        actor: raceInvitedAdult,
        inviteId: created.invite_id,
        inviteProof: proof,
        command: {
          idempotencyKey: `integration-race-invite-accept-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ inviteId: created.invite_id, action: "accept" }),
        now: new Date(now.getTime() + 1000)
      }),
      householdRepository.revokeFamilyInvite({
        actor: householdCreator,
        familyId: createdHouseholdId,
        inviteId: created.invite_id,
        command: {
          idempotencyKey: `integration-race-invite-revoke-${randomUUID()}`,
          correlationId: randomUUID()
        },
        fingerprint: digester.fingerprint({ inviteId: created.invite_id, action: "revoke" }),
        now: new Date(now.getTime() + 1000),
        authorize: (role: HouseholdRole) =>
          evaluateHouseholdCommand(
            "IH_INVITE_REVOKE",
            {
              actorType: "HOUSEHOLD_MEMBER",
              membershipActive: true,
              role,
              authenticatedAt: householdCreator.authenticatedAt
            },
            new Date(now.getTime() + 1000)
          )
      })
    ]);
    expect(outcomes.filter((result) => result.status === "fulfilled")).toHaveLength(1);
    const terminal = await pool.query<{ status: string; terminal_at: Date | null }>(
      "select status, terminal_at from family.household_invite where id = $1",
      [created.invite_id]
    );
    expect(["ACCEPTED", "REVOKED"]).toContain(terminal.rows[0]?.status);
    expect(terminal.rows[0]?.terminal_at).not.toBeNull();
    const terminalEvents = await pool.query<{ count: string }>(
      `select count(*)::text as count from audit.domain_event_outbox
       where event_type = 'HouseholdInviteChanged'
         and payload->>'invite_id' = $1
         and payload->>'state' in ('ACCEPTED', 'REVOKED')`,
      [created.invite_id]
    );
    expect(terminalEvents.rows[0]?.count).toBe("1");
  });

  it("rolls back the business mutation when the immutable audit write fails", async () => {
    const command = {
      idempotencyKey: `integration-audit-failure-${randomUUID()}`,
      correlationId: randomUUID()
    };
    const childNickname = `Audit rollback child ${randomUUID()}`;
    const failedInstallationDigest = digester.digest(`audit-failure-device-${randomUUID()}`);
    await pool.query("revoke insert on audit.audit_log from core_api_identity");
    try {
      await expect(
        repository.registerDevice({
          actor: auditFailure,
          installationReferenceDigest: failedInstallationDigest,
          platform: "WEB",
          appVersion: "1.0.0",
          displayName: null,
          integrityResultProvided: false,
          command: {
            idempotencyKey: `integration-device-audit-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ failedInstallationDigest }),
          now: new Date()
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
      await expect(
        repository.revokeCurrentSession({
          actor: auditFailure,
          command,
          fingerprint: digester.fingerprint({ sessionId: auditFailure.sessionId }),
          now: new Date()
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
      await expect(
        householdRepository.createFamily({
          actor: householdAuditFailure,
          displayName: "Must roll back",
          command: {
            idempotencyKey: `integration-household-audit-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ display_name: "Must roll back" }),
          now: new Date()
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
      const childNow = new Date();
      await expect(
        householdRepository.createChildProfile({
          actor: householdCreator,
          familyId: createdHouseholdId,
          nickname: childNickname,
          ageBand: "24_35_MONTHS",
          languageMode: "VI",
          command: {
            idempotencyKey: `integration-child-audit-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ nickname: childNickname }),
          now: childNow,
          authorize: (role: HouseholdRole) =>
            evaluateHouseholdCommand(
              "IH_CHILD_CREATE",
              { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
              childNow
            )
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
    } finally {
      await pool.query("grant insert on audit.audit_log to core_api_identity");
    }

    const session = await pool.query<{ state: string; version: number }>(
      "select state, version from iam.adult_session where id = $1",
      [auditFailure.sessionId]
    );
    expect(session.rows[0]).toEqual({ state: "ACTIVE", version: 1 });
    const rolledBackDevice = await pool.query<{ count: string }>(
      `select count(*)::text as count from iam.device_registration
       where user_id = $1 and installation_reference_digest = $2`,
      [auditFailure.accountId, failedInstallationDigest]
    );
    expect(rolledBackDevice.rows[0]?.count).toBe("0");
    const rolledBackHousehold = await pool.query<{ count: string }>(
      "select count(*)::text as count from family.family where owner_user_id = $1",
      [householdAuditFailure.accountId]
    );
    expect(rolledBackHousehold.rows[0]?.count).toBe("0");
    const rolledBackChild = await pool.query<{ count: string }>(
      `select count(*)::text as count from family.child_profile
       where family_id = $1 and nickname = $2`,
      [createdHouseholdId, childNickname]
    );
    expect(rolledBackChild.rows[0]?.count).toBe("0");
  });

  it("rolls back Household and membership when the outbox write fails", async () => {
    const childNickname = `Outbox rollback child ${randomUUID()}`;
    const failedInstallationDigest = digester.digest(`outbox-failure-device-${randomUUID()}`);
    await pool.query("revoke insert on audit.domain_event_outbox from core_api_identity");
    try {
      await expect(
        repository.registerDevice({
          actor: auditFailure,
          installationReferenceDigest: failedInstallationDigest,
          platform: "WEB",
          appVersion: "1.0.0",
          displayName: null,
          integrityResultProvided: false,
          command: {
            idempotencyKey: `integration-device-outbox-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ failedInstallationDigest }),
          now: new Date()
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
      await expect(
        householdRepository.createFamily({
          actor: householdOutboxFailure,
          displayName: "Must roll back outbox",
          command: {
            idempotencyKey: `integration-household-outbox-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ display_name: "Must roll back outbox" }),
          now: new Date()
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
      const childNow = new Date();
      await expect(
        householdRepository.createChildProfile({
          actor: householdCreator,
          familyId: createdHouseholdId,
          nickname: childNickname,
          ageBand: "24_35_MONTHS",
          languageMode: "VI",
          command: {
            idempotencyKey: `integration-child-outbox-failure-${randomUUID()}`,
            correlationId: randomUUID()
          },
          fingerprint: digester.fingerprint({ nickname: childNickname }),
          now: childNow,
          authorize: (role: HouseholdRole) =>
            evaluateHouseholdCommand(
              "IH_CHILD_CREATE",
              { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
              childNow
            )
        })
      ).rejects.toMatchObject({ code: "AUDIT_WRITE_FAILED" });
    } finally {
      await pool.query("grant insert on audit.domain_event_outbox to core_api_identity");
    }
    const aggregate = await pool.query<{ family_count: string; membership_count: string }>(
      `select
         (select count(*)::text from family.family where owner_user_id = $1) as family_count,
         (select count(*)::text from family.family_member where user_id = $1) as membership_count`,
      [householdOutboxFailure.accountId]
    );
    expect(aggregate.rows[0]).toEqual({ family_count: "0", membership_count: "0" });
    const rolledBackDevice = await pool.query<{ count: string }>(
      `select count(*)::text as count from iam.device_registration
       where user_id = $1 and installation_reference_digest = $2`,
      [auditFailure.accountId, failedInstallationDigest]
    );
    expect(rolledBackDevice.rows[0]?.count).toBe("0");
    const rolledBackChild = await pool.query<{ count: string }>(
      `select count(*)::text as count from family.child_profile
       where family_id = $1 and nickname = $2`,
      [createdHouseholdId, childNickname]
    );
    expect(rolledBackChild.rows[0]?.count).toBe("0");
  });
});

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
  const validate = ajv.compile(schema);
  return validate(payload);
};

const insertAdult = async (client: PoolClient, label: string): Promise<AdultFixture> => {
  const accountId = randomUUID();
  const sessionId = randomUUID();
  accountIds.push(accountId);
  await client.query(
    `insert into auth.users (id, aud, role, email, created_at, updated_at)
     values ($1, 'authenticated', 'authenticated', $2, now(), now())`,
    [accountId, `${label}-${accountId}@example.test`]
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
    authorizationVersion: 1
  };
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
  let householdCreator: AdultFixture;
  let householdOutsider: AdultFixture;
  let householdAdmin: AdultFixture;
  let householdCaregiver: AdultFixture;
  let householdAuditFailure: AdultFixture;
  let householdOutboxFailure: AdultFixture;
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
      householdCreator = await insertAdult(client, "HouseholdCreator");
      householdOutsider = await insertAdult(client, "HouseholdOutsider");
      householdAdmin = await insertAdult(client, "HouseholdAdmin");
      householdCaregiver = await insertAdult(client, "HouseholdCaregiver");
      householdAuditFailure = await insertAdult(client, "HouseholdAuditFailure");
      householdOutboxFailure = await insertAdult(client, "HouseholdOutboxFailure");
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

  it("rolls back the business mutation when the immutable audit write fails", async () => {
    const command = {
      idempotencyKey: `integration-audit-failure-${randomUUID()}`,
      correlationId: randomUUID()
    };
    await pool.query("revoke insert on audit.audit_log from core_api_identity");
    try {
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
    } finally {
      await pool.query("grant insert on audit.audit_log to core_api_identity");
    }

    const session = await pool.query<{ state: string; version: number }>(
      "select state, version from iam.adult_session where id = $1",
      [auditFailure.sessionId]
    );
    expect(session.rows[0]).toEqual({ state: "ACTIVE", version: 1 });
    const rolledBackHousehold = await pool.query<{ count: string }>(
      "select count(*)::text as count from family.family where owner_user_id = $1",
      [householdAuditFailure.accountId]
    );
    expect(rolledBackHousehold.rows[0]?.count).toBe("0");
  });

  it("rolls back Household and membership when the outbox write fails", async () => {
    await pool.query("revoke insert on audit.domain_event_outbox from core_api_identity");
    try {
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
  });
});

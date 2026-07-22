import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyProjection,
  HouseholdRole
} from "@active-playbook/domain";
import { randomUUID } from "node:crypto";
import { Pool, type PoolClient } from "pg";
import { identityError, IdentityHttpError } from "../identity/identity.errors.js";
import type { CommandMetadata, IdentityDigester } from "../identity/identity.ports.js";
import type { HouseholdAuthorizationDecision, HouseholdRepository } from "./household.ports.js";

interface ActorRow {
  readonly user_id: string;
  readonly profile_status: "ACTIVE" | "SUSPENDED" | "CLOSED";
  readonly profile_authorization_version: string | number;
  readonly session_state: "ACTIVE" | "REVOKED" | "EXPIRED";
  readonly session_authorization_version: string | number;
  readonly expires_at: Date;
}

interface FamilyRow {
  readonly family_id: string;
  readonly display_name: string | null;
  readonly role: HouseholdRole;
  readonly membership_status: "INVITED" | "ACTIVE" | "SUSPENDED" | "REVOKED" | "REMOVED";
  readonly owner_account_id: string;
  readonly version: number;
  readonly authorization_version: string | number;
}

interface IdempotencyRow {
  readonly id: string;
  readonly request_fingerprint: string;
  readonly status: "IN_PROGRESS" | "COMPLETED" | "FAILED";
  readonly response_reference: string | null;
  readonly expires_at: Date;
}

interface PolicyRow {
  readonly policy_version: string;
  readonly max_owned_households_per_account: number;
  readonly max_memberships_per_account: number;
}

interface AccessFailure {
  readonly outcome: "DENIED";
  readonly reason: "FAMILY_ACCESS_DENIED" | "FAMILY_MEMBER_LIMIT" | "AUTH_RECENT_LOGIN_REQUIRED";
}

interface VersionFailure {
  readonly outcome: "STALE";
  readonly currentVersion: number;
}

type RepositoryOutcome<Result> =
  { readonly outcome: "SUCCESS"; readonly value: Result } | AccessFailure | VersionFailure;

const asNumber = (value: string | number): number => Number(value);
const targetResource = (kind: "ACCOUNT" | "FAMILY", id: string): string => `${kind}:${id}`;
const aggregateId = (kind: "HOUSEHOLD" | "MEMBERSHIP", id: string): string => `${kind}:${id}`;

const toFamilyProjection = (row: FamilyRow): FamilyProjection => ({
  family_id: row.family_id,
  display_name: row.display_name,
  role: row.role,
  owner_account_id: row.owner_account_id,
  version: row.version,
  authorization_version: asNumber(row.authorization_version)
});

export class PostgresHouseholdRepository implements HouseholdRepository {
  private readonly pool: Pool;

  public constructor(
    databaseUrl: string,
    private readonly digester: IdentityDigester
  ) {
    this.pool = new Pool({ connectionString: databaseUrl, max: 8 });
  }

  public async close(): Promise<void> {
    await this.pool.end();
  }

  public async onModuleDestroy(): Promise<void> {
    await this.close();
  }

  private async transaction<Result>(
    operation: (client: PoolClient) => Promise<Result>
  ): Promise<Result> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      await client.query("set local role core_api_identity");
      const result = await operation(client);
      await client.query("commit");
      return result;
    } catch (error) {
      await client.query("rollback");
      if (error instanceof IdentityHttpError) {
        throw error;
      }
      const databaseError = error as { code?: string; constraint?: string; message?: string };
      if (databaseError.message?.includes("FAMILY_LAST_OWNER_REQUIRED") === true) {
        throw identityError("FAMILY_LAST_OWNER_REQUIRED");
      }
      if (databaseError.message?.includes("FAMILY_MEMBER_LIMIT") === true) {
        throw identityError("FAMILY_MEMBER_LIMIT");
      }
      if (
        databaseError.code === "23505" &&
        databaseError.constraint === "family_one_owned_household_per_account_idx"
      ) {
        throw identityError("FAMILY_ACCESS_DENIED");
      }
      if (
        /(audit_log|domain_event_outbox|AUDIT_WRITE_FAILED)/iu.test(databaseError.message ?? "")
      ) {
        throw identityError("AUDIT_WRITE_FAILED");
      }
      throw error;
    } finally {
      client.release();
    }
  }

  private async requireActiveActor(
    client: PoolClient,
    actor: AuthenticatedAdult,
    now: Date
  ): Promise<void> {
    const result = await client.query<ActorRow>(
      `select p.user_id, p.status as profile_status,
              p.authorization_version as profile_authorization_version,
              s.state as session_state,
              s.authorization_version as session_authorization_version,
              s.expires_at
       from iam.profile p
       join iam.adult_session s on s.user_id = p.user_id
       where p.user_id = $1 and s.id = $2
       for update of p, s`,
      [actor.accountId, actor.sessionId]
    );
    const row = result.rows[0];
    if (
      row?.profile_status !== "ACTIVE" ||
      row.session_state !== "ACTIVE" ||
      row.expires_at.getTime() <= now.getTime() ||
      asNumber(row.profile_authorization_version) !== actor.authorizationVersion ||
      asNumber(row.session_authorization_version) !== actor.authorizationVersion
    ) {
      throw identityError("SESSION_REVOKED");
    }
  }

  private async findIdempotency(
    client: PoolClient,
    input: {
      readonly actorId: string;
      readonly commandId: string;
      readonly targetResource: string;
      readonly command: CommandMetadata;
      readonly fingerprint: string;
      readonly now: Date;
    }
  ): Promise<IdempotencyRow | undefined> {
    const keyDigest = this.digester.digest(input.command.idempotencyKey);
    const result = await client.query<IdempotencyRow>(
      `select id, request_fingerprint, status, response_reference, expires_at
       from iam.idempotency_record
       where actor_id = $1 and command_id = $2 and target_resource = $3
         and idempotency_key_digest = $4
       for update`,
      [input.actorId, input.commandId, input.targetResource, keyDigest]
    );
    const row = result.rows[0];
    if (row === undefined) {
      return undefined;
    }
    if (row.expires_at.getTime() <= input.now.getTime()) {
      await client.query("delete from iam.idempotency_record where id = $1", [row.id]);
      return undefined;
    }
    if (row.request_fingerprint !== input.fingerprint) {
      throw identityError("IDEMPOTENCY_KEY_REUSED");
    }
    if (row.status !== "COMPLETED" || row.response_reference === null) {
      throw identityError("RATE_LIMITED", { retry_after_seconds: 1 });
    }
    return row;
  }

  private async beginIdempotency(
    client: PoolClient,
    input: {
      readonly actorId: string;
      readonly commandId: string;
      readonly targetResource: string;
      readonly command: CommandMetadata;
      readonly fingerprint: string;
      readonly now: Date;
    }
  ): Promise<string> {
    const result = await client.query<{ id: string }>(
      `insert into iam.idempotency_record (
         actor_id, command_id, target_resource, idempotency_key_digest,
         request_fingerprint, status, correlation_id, expires_at
       ) values ($1, $2, $3, $4, $5, 'IN_PROGRESS', $6, $7)
       returning id`,
      [
        input.actorId,
        input.commandId,
        input.targetResource,
        this.digester.digest(input.command.idempotencyKey),
        input.fingerprint,
        input.command.correlationId,
        new Date(input.now.getTime() + 24 * 60 * 60 * 1000)
      ]
    );
    const id = result.rows[0]?.id;
    if (id === undefined) {
      throw identityError("AUDIT_WRITE_FAILED");
    }
    return id;
  }

  private async completeIdempotency(
    client: PoolClient,
    id: string,
    responseStatus: number,
    responseReference: string,
    now: Date
  ): Promise<void> {
    await client.query(
      `update iam.idempotency_record
       set status = 'COMPLETED', response_status = $2, response_reference = $3,
           completed_at = $4
       where id = $1`,
      [id, responseStatus, responseReference, now]
    );
  }

  private async appendAudit(
    client: PoolClient,
    input: {
      readonly actorId: string;
      readonly action: string;
      readonly resourceId: string;
      readonly correlationId: string;
      readonly outcome: "SUCCESS" | "DENY" | "CONFLICT";
      readonly authorizationDecision: "ALLOW" | "DENY";
      readonly reason?: string;
      readonly idempotencyReference?: string;
      readonly metadata?: Readonly<Record<string, unknown>>;
    }
  ): Promise<void> {
    await client.query(
      `insert into audit.audit_log (
         actor_type, actor_id, action, resource_type, resource_id,
         correlation_id, metadata
       ) values ('USER', $1, $2, 'household', $3, $4, $5::jsonb)`,
      [
        input.actorId,
        input.action,
        input.resourceId,
        input.correlationId,
        JSON.stringify({
          outcome: input.outcome,
          authorization_decision: input.authorizationDecision,
          ...(input.reason === undefined ? {} : { reason_code: input.reason }),
          ...(input.idempotencyReference === undefined
            ? {}
            : { idempotency_reference: input.idempotencyReference }),
          ...input.metadata
        })
      ]
    );
  }

  private async appendEvent(
    client: PoolClient,
    input: {
      readonly eventType: "HouseholdChanged" | "MembershipChanged";
      readonly aggregateId: string;
      readonly aggregateVersion: number;
      readonly actorId: string;
      readonly correlationId: string;
      readonly payload: Readonly<Record<string, unknown>>;
    }
  ): Promise<void> {
    await client.query(
      `insert into audit.domain_event_outbox (
         id, event_type, event_version, aggregate_id, aggregate_version,
         actor, correlation_id, payload
       ) values ($1, $2, 1, $3, $4, $5::jsonb, $6, $7::jsonb)`,
      [
        randomUUID(),
        input.eventType,
        input.aggregateId,
        input.aggregateVersion,
        JSON.stringify({ type: "USER", id: input.actorId }),
        input.correlationId,
        JSON.stringify(input.payload)
      ]
    );
  }

  private async findFamilyForActor(
    client: PoolClient,
    actorId: string,
    familyId: string,
    lock: boolean
  ): Promise<FamilyRow | undefined> {
    const result = await client.query<FamilyRow>(
      `select f.id as family_id, f.display_name, f.owner_user_id as owner_account_id,
              f.version, f.authorization_version, fm.role,
              fm.status as membership_status
       from family.family f
       join family.family_member fm on fm.family_id = f.id
       where f.id = $1 and fm.user_id = $2
       ${lock ? "for update of f, fm" : ""}`,
      [familyId, actorId]
    );
    return result.rows[0];
  }

  public async createFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly displayName?: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<CreateFamilyResult> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_HOUSEHOLD_CREATE",
      targetResource: targetResource("ACCOUNT", input.actor.accountId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<CreateFamilyResult>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          const familyId = replay.response_reference;
          if (familyId === null) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return { outcome: "SUCCESS", value: { family_id: familyId } };
        }

        const policy = await client.query<PolicyRow>(
          `select policy_version, max_owned_households_per_account,
                max_memberships_per_account
         from iam.authorization_policy where is_active limit 1`
        );
        const activePolicy = policy.rows[0];
        if (activePolicy?.policy_version !== "IH-SEC-1.0.0") {
          throw identityError("SERVICE_PERMISSION_DENIED");
        }
        const eligibility = await client.query<{ owned_count: string; membership_count: string }>(
          `select
           (select count(*)::text from family.family where owner_user_id = $1) as owned_count,
           (select count(*)::text from family.family_member
             where user_id = $1 and status = 'ACTIVE') as membership_count`,
          [input.actor.accountId]
        );
        const counts = eligibility.rows[0];
        const ownsTooMany =
          Number(counts?.owned_count ?? 0) >= activePolicy.max_owned_households_per_account;
        const joinedTooMany =
          Number(counts?.membership_count ?? 0) >= activePolicy.max_memberships_per_account;
        if (ownsTooMany || joinedTooMany) {
          const reason = joinedTooMany ? "FAMILY_MEMBER_LIMIT" : "FAMILY_ACCESS_DENIED";
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_HOUSEHOLD_CREATE",
            resourceId: input.actor.accountId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason,
            metadata: { policy_version: activePolicy.policy_version }
          });
          return {
            outcome: "DENIED",
            reason: joinedTooMany ? "FAMILY_MEMBER_LIMIT" : "FAMILY_ACCESS_DENIED"
          };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const familyId = randomUUID();
        const membershipId = randomUUID();
        await client.query(
          `insert into family.family (id, display_name, owner_user_id, created_at, updated_at)
         values ($1, $2, $3, $4, $4)`,
          [familyId, input.displayName ?? null, input.actor.accountId, input.now]
        );
        await client.query(
          `insert into family.family_member (
           family_id, user_id, role, status, joined_at, created_at, id
         ) values ($1, $2, 'ACCOUNT_OWNER', 'ACTIVE', $3, $3, $4)`,
          [familyId, input.actor.accountId, input.now, membershipId]
        );
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_HOUSEHOLD_CREATE",
          resourceId: familyId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            policy_version: activePolicy.policy_version,
            before_version: null,
            after_version: 1,
            initial_role: "ACCOUNT_OWNER",
            membership_id: membershipId
          }
        });
        await this.appendEvent(client, {
          eventType: "HouseholdChanged",
          aggregateId: aggregateId("HOUSEHOLD", familyId),
          aggregateVersion: 1,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: familyId,
            change_type: "CREATED",
            version: 1,
            authorization_version: 1
          }
        });
        await this.appendEvent(client, {
          eventType: "MembershipChanged",
          aggregateId: aggregateId("MEMBERSHIP", membershipId),
          aggregateVersion: 1,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: familyId,
            membership_id: membershipId,
            change_type: "ACTIVATED",
            role: "ACCOUNT_OWNER",
            version: 1,
            authorization_version: 1
          }
        });
        await this.completeIdempotency(client, idempotencyId, 201, familyId, input.now);
        return { outcome: "SUCCESS", value: { family_id: familyId } };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", { current_version: outcome.currentVersion });
    }
    throw identityError(outcome.reason);
  }

  public async getFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyProjection> {
    const outcome = await this.transaction<RepositoryOutcome<FamilyProjection>>(async (client) => {
      await this.requireActiveActor(client, input.actor, input.now);
      const row = await this.findFamilyForActor(
        client,
        input.actor.accountId,
        input.familyId,
        false
      );
      const decision =
        row?.membership_status !== "ACTIVE"
          ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
          : input.authorize(row.role);
      if (row?.membership_status !== "ACTIVE" || !decision.allowed) {
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_HOUSEHOLD_READ",
          resourceId: input.familyId,
          correlationId: input.correlationId,
          outcome: "DENY",
          authorizationDecision: "DENY",
          reason: decision.reason
        });
        return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
      }
      await this.appendAudit(client, {
        actorId: input.actor.accountId,
        action: "IH_HOUSEHOLD_READ",
        resourceId: input.familyId,
        correlationId: input.correlationId,
        outcome: "SUCCESS",
        authorizationDecision: "ALLOW",
        metadata: { role: row.role, version: row.version }
      });
      return { outcome: "SUCCESS", value: toFamilyProjection(row) };
    });
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", { current_version: outcome.currentVersion });
    }
    throw identityError(outcome.reason);
  }

  public async updateFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly displayName?: string | null;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_HOUSEHOLD_UPDATE",
      targetResource: targetResource("FAMILY", input.familyId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyProjection>>(async (client) => {
      await this.requireActiveActor(client, input.actor, input.now);
      const row = await this.findFamilyForActor(
        client,
        input.actor.accountId,
        input.familyId,
        true
      );
      const decision =
        row?.membership_status !== "ACTIVE"
          ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
          : input.authorize(row.role);
      if (row?.membership_status !== "ACTIVE" || !decision.allowed) {
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_HOUSEHOLD_UPDATE",
          resourceId: input.familyId,
          correlationId: input.command.correlationId,
          outcome: "DENY",
          authorizationDecision: "DENY",
          reason: decision.reason
        });
        return {
          outcome: "DENIED",
          reason:
            decision.reason === "RECENT_AUTH_REQUIRED"
              ? "AUTH_RECENT_LOGIN_REQUIRED"
              : "FAMILY_ACCESS_DENIED"
        };
      }

      const replay = await this.findIdempotency(client, idempotencyInput);
      if (replay !== undefined) {
        return { outcome: "SUCCESS", value: toFamilyProjection(row) };
      }
      if (row.version !== input.expectedVersion) {
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_HOUSEHOLD_UPDATE",
          resourceId: input.familyId,
          correlationId: input.command.correlationId,
          outcome: "CONFLICT",
          authorizationDecision: "ALLOW",
          reason: "STALE_RESOURCE_VERSION",
          metadata: { expected_version: input.expectedVersion, current_version: row.version }
        });
        return { outcome: "STALE", currentVersion: row.version };
      }

      const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
      if (input.displayName === undefined || input.displayName === row.display_name) {
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_HOUSEHOLD_UPDATE",
          resourceId: input.familyId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: { before_version: row.version, after_version: row.version, changed: false }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.familyId, input.now);
        return { outcome: "SUCCESS", value: toFamilyProjection(row) };
      }

      const nextVersion = row.version + 1;
      const updated = await client.query<FamilyRow>(
        `update family.family
         set display_name = $2, version = $3, updated_at = $4
         where id = $1 and version = $5
         returning id as family_id, display_name, owner_user_id as owner_account_id,
                   version, authorization_version,
                   $6::text as role, 'ACTIVE'::text as membership_status`,
        [input.familyId, input.displayName, nextVersion, input.now, row.version, row.role]
      );
      const next = updated.rows[0];
      if (next === undefined) {
        throw identityError("STALE_RESOURCE_VERSION");
      }
      await this.appendAudit(client, {
        actorId: input.actor.accountId,
        action: "IH_HOUSEHOLD_UPDATE",
        resourceId: input.familyId,
        correlationId: input.command.correlationId,
        outcome: "SUCCESS",
        authorizationDecision: "ALLOW",
        idempotencyReference: idempotencyId,
        metadata: { before_version: row.version, after_version: nextVersion, changed: true }
      });
      await this.appendEvent(client, {
        eventType: "HouseholdChanged",
        aggregateId: aggregateId("HOUSEHOLD", input.familyId),
        aggregateVersion: nextVersion,
        actorId: input.actor.accountId,
        correlationId: input.command.correlationId,
        payload: {
          family_id: input.familyId,
          change_type: "UPDATED",
          version: nextVersion,
          authorization_version: asNumber(row.authorization_version)
        }
      });
      await this.completeIdempotency(client, idempotencyId, 200, input.familyId, input.now);
      return { outcome: "SUCCESS", value: toFamilyProjection(next) };
    });

    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", { current_version: outcome.currentVersion });
    }
    throw identityError(outcome.reason);
  }
}

export class UnavailableHouseholdRepository implements HouseholdRepository {
  public createFamily(): Promise<CreateFamilyResult> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public getFamily(): Promise<FamilyProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public updateFamily(): Promise<FamilyProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }
}

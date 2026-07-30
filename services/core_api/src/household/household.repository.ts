import type {
  AuthenticatedAdult,
  ChildAgeBand,
  ChildLanguageMode,
  ChildProfileProjection,
  CreateFamilyResult,
  FamilyDirectoryProjection,
  FamilyInviteProjection,
  FamilyInviteState,
  FamilyMemberProjection,
  FamilyProjection,
  HouseholdRole,
  SharedDeviceModeProjection,
  SharedDeviceModeState,
  VersionedCommandResult
} from "@active-playbook/domain";
import { randomUUID, timingSafeEqual } from "node:crypto";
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
  readonly membership_id: string;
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
  readonly max_caregivers_per_household: number;
}

interface AccessFailure {
  readonly outcome: "DENIED";
  readonly reason:
    | "AUTH_INVALID_CREDENTIALS"
    | "AUTH_RECENT_LOGIN_REQUIRED"
    | "FAMILY_ACCESS_DENIED"
    | "FAMILY_CHILD_SCOPE_INVALID"
    | "FAMILY_INVITE_ALREADY_USED"
    | "FAMILY_INVITE_EXPIRED"
    | "FAMILY_INVITE_REVOKED"
    | "FAMILY_LAST_OWNER_REQUIRED"
    | "FAMILY_MEMBER_LIMIT"
    | "RESOURCE_NOT_FOUND"
    | "SHARED_DEVICE_MODE_POLICY_DENIED";
}

interface VersionFailure {
  readonly outcome: "STALE";
  readonly currentVersion: number;
}

type RepositoryOutcome<Result> =
  { readonly outcome: "SUCCESS"; readonly value: Result } | AccessFailure | VersionFailure;

const asNumber = (value: string | number): number => Number(value);
const targetResource = (
  kind: "ACCOUNT" | "FAMILY" | "INVITE" | "MEMBERSHIP" | "CHILD_PROFILE" | "SHARED_DEVICE",
  id: string
): string => `${kind}:${id}`;
const aggregateId = (
  kind: "HOUSEHOLD" | "INVITE" | "MEMBERSHIP" | "CHILD_PROFILE" | "SHARED_DEVICE",
  id: string
): string => `${kind}:${id}`;

interface InviteRow {
  readonly invite_id: string;
  readonly family_id: string;
  readonly token_digest: string;
  readonly recipient_digest: string;
  readonly recipient_hint?: string | null;
  readonly requested_role: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
  readonly state: FamilyInviteState;
  readonly expires_at: Date;
  readonly version: number;
  readonly child_profile_ids: string[];
}

interface MemberRow {
  readonly member_id: string;
  readonly family_id: string;
  readonly account_id: string;
  readonly display_name?: string | null;
  readonly role: HouseholdRole;
  readonly status: "ACTIVE" | "REVOKED";
  readonly version: number;
  readonly authorization_version: string | number;
  readonly child_profile_ids: string[];
}

interface ChildProfileRow {
  readonly child_profile_id: string;
  readonly family_id: string;
  readonly nickname: string | null;
  readonly age_band: ChildAgeBand;
  readonly language_mode: ChildLanguageMode;
  readonly archived_at: Date | null;
  readonly version: number;
}

interface SharedDeviceModeRow {
  readonly mode_id: string;
  readonly family_id: string;
  readonly device_id: string;
  readonly state: SharedDeviceModeState;
  readonly parent_mode_expires_at: Date | null;
  readonly version: number;
  readonly authorization_version: string | number;
}

interface SharedDeviceTransitionInput {
  readonly actor: AuthenticatedAdult;
  readonly familyId: string;
  readonly deviceId: string;
  readonly expectedVersion: number;
  readonly stepUpIntentId?: string;
  readonly actionDigest?: string;
  readonly command: CommandMetadata;
  readonly fingerprint: string;
  readonly now: Date;
  readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
}

interface SharedDeviceStepUpRow {
  readonly id: string;
  readonly purpose: string;
  readonly secret_digest: string | null;
  readonly status: string;
  readonly account_user_id: string | null;
  readonly expires_at: Date;
}

const secureEqual = (left: string, right: string): boolean => {
  const leftBytes = Buffer.from(left, "utf8");
  const rightBytes = Buffer.from(right, "utf8");
  return leftBytes.length === rightBytes.length && timingSafeEqual(leftBytes, rightBytes);
};

const toFamilyProjection = (row: FamilyRow): FamilyProjection => ({
  family_id: row.family_id,
  display_name: row.display_name,
  role: row.role,
  owner_account_id: row.owner_account_id,
  version: row.version,
  authorization_version: asNumber(row.authorization_version)
});

const toInviteProjection = (row: InviteRow): FamilyInviteProjection => ({
  invite_id: row.invite_id,
  family_id: row.family_id,
  requested_role: row.requested_role,
  child_profile_ids: row.child_profile_ids,
  state: row.state,
  expires_at: row.expires_at.toISOString(),
  version: row.version,
  masked_recipient: row.recipient_hint ?? null
});

const toMemberProjection = (row: MemberRow): FamilyMemberProjection => ({
  member_id: row.member_id,
  family_id: row.family_id,
  account_id: row.account_id,
  role: row.role,
  status: row.status,
  child_profile_ids: row.child_profile_ids,
  version: row.version,
  authorization_version: asNumber(row.authorization_version),
  display_name: row.display_name ?? null
});

const toChildProfileProjection = (row: ChildProfileRow): ChildProfileProjection => ({
  child_profile_id: row.child_profile_id,
  family_id: row.family_id,
  nickname: row.nickname,
  age_band: row.age_band,
  language_mode: row.language_mode,
  status: row.archived_at === null ? "ACTIVE" : "ARCHIVED",
  version: row.version
});

const toSharedDeviceModeProjection = (
  row: SharedDeviceModeRow,
  role: HouseholdRole,
  now: Date
): SharedDeviceModeProjection => {
  const parentModeExpired =
    row.state === "PARENT_MODE" &&
    row.parent_mode_expires_at !== null &&
    row.parent_mode_expires_at.getTime() <= now.getTime();
  return {
    mode_id: row.mode_id,
    family_id: row.family_id,
    device_id: row.device_id,
    state: parentModeExpired ? "ADULT_READY" : row.state,
    parent_mode_expires_at: parentModeExpired
      ? null
      : (row.parent_mode_expires_at?.toISOString() ?? null),
    offline_authorization: null,
    parent_inactivity_seconds: 300,
    access: role === "ACCOUNT_OWNER" ? "CONFIGURE" : "USE",
    version: row.version,
    authorization_version: asNumber(row.authorization_version)
  };
};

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
      if (databaseError.message?.includes("FAMILY_INVITE_ALREADY_USED") === true) {
        throw identityError("FAMILY_INVITE_ALREADY_USED");
      }
      if (
        databaseError.code === "23505" &&
        databaseError.constraint === "family_one_owned_household_per_account_idx"
      ) {
        throw identityError("FAMILY_ACCESS_DENIED");
      }
      if (
        databaseError.code === "23505" &&
        (databaseError.constraint === "family_one_active_coadmin_idx" ||
          databaseError.constraint === "family_member_pkey")
      ) {
        throw identityError("FAMILY_MEMBER_LIMIT");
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
      readonly eventType:
        | "HouseholdChanged"
        | "HouseholdInviteChanged"
        | "MembershipChanged"
        | "ChildProfileChanged"
        | "SharedDeviceModeChanged";
      readonly aggregateId: string;
      readonly aggregateVersion: number;
      readonly actorId: string;
      readonly correlationId: string;
      readonly payload: Readonly<Record<string, unknown>>;
      readonly actorType?: "USER" | "SERVICE";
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
        JSON.stringify({ type: input.actorType ?? "USER", id: input.actorId }),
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
      `select f.id as family_id, fm.id as membership_id,
              f.display_name, f.owner_user_id as owner_account_id,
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

  private async findInvite(
    client: PoolClient,
    inviteId: string,
    lock: boolean
  ): Promise<InviteRow | undefined> {
    const result = await client.query<InviteRow>(
      `select i.id as invite_id, i.family_id, i.token_digest, i.recipient_digest,
              i.recipient_hint,
              i.requested_role, i.status as state, i.expires_at, i.version,
              coalesce((select array_agg(scope.child_profile_id order by scope.child_profile_id)
                from family.household_invite_child_scope scope
                where scope.invite_id = i.id), '{}')::uuid[] as child_profile_ids
       from family.household_invite i
       where i.id = $1
       ${lock ? "for update of i" : ""}`,
      [inviteId]
    );
    return result.rows[0];
  }

  private async findMember(
    client: PoolClient,
    memberId: string,
    familyId: string,
    lock: boolean
  ): Promise<MemberRow | undefined> {
    const result = await client.query<MemberRow>(
      `select fm.id as member_id, fm.family_id, fm.user_id as account_id,
              p.display_name, fm.role, fm.status, fm.version, fm.authorization_version,
              coalesce((select array_agg(scope.child_profile_id order by scope.child_profile_id)
                from family.member_child_scope scope
                where scope.membership_id = fm.id), '{}')::uuid[] as child_profile_ids
       from family.family_member fm
       left join iam.profile p on p.user_id = fm.user_id
       where fm.id = $1 and fm.family_id = $2 and fm.status in ('ACTIVE', 'REVOKED')
       ${lock ? "for update of fm" : ""}`,
      [memberId, familyId]
    );
    return result.rows[0];
  }

  private async findChildProfile(
    client: PoolClient,
    childProfileId: string,
    familyId: string,
    lock: boolean
  ): Promise<ChildProfileRow | undefined> {
    const result = await client.query<ChildProfileRow>(
      `select id as child_profile_id, family_id, nickname, age_band,
              language_mode, archived_at, version
       from family.child_profile
       where id = $1 and family_id = $2
       ${lock ? "for update" : ""}`,
      [childProfileId, familyId]
    );
    return result.rows[0];
  }

  private async findSharedDeviceMode(
    client: PoolClient,
    familyId: string,
    deviceId: string,
    lock: boolean
  ): Promise<SharedDeviceModeRow | undefined> {
    const result = await client.query<SharedDeviceModeRow>(
      `select id as mode_id, family_id, device_id, state, parent_mode_expires_at,
              version, authorization_version
       from iam.shared_device_mode
       where family_id = $1 and device_id = $2
       ${lock ? "for update" : ""}`,
      [familyId, deviceId]
    );
    return result.rows[0];
  }

  private inviteFailure(row: InviteRow, now: Date): AccessFailure["reason"] | undefined {
    if (row.state === "REVOKED") {
      return "FAMILY_INVITE_REVOKED";
    }
    if (row.state === "EXPIRED" || row.expires_at.getTime() <= now.getTime()) {
      return "FAMILY_INVITE_EXPIRED";
    }
    if (row.state !== "PENDING") {
      return "FAMILY_INVITE_ALREADY_USED";
    }
    return undefined;
  }

  private async expireInviteIfNeeded(
    client: PoolClient,
    row: InviteRow,
    correlationId: string,
    now: Date
  ): Promise<InviteRow> {
    if (row.state !== "PENDING" || row.expires_at.getTime() > now.getTime()) {
      return row;
    }
    const updated = await client.query<InviteRow>(
      `update family.household_invite
       set status = 'EXPIRED', terminal_at = $2
       where id = $1 and status = 'PENDING'
       returning id as invite_id, family_id, token_digest, recipient_digest,
                 recipient_hint,
                 requested_role, status as state, expires_at, version,
                 $3::uuid[] as child_profile_ids`,
      [row.invite_id, now, row.child_profile_ids]
    );
    const expired = updated.rows[0];
    if (expired === undefined) {
      throw identityError("FAMILY_INVITE_ALREADY_USED");
    }
    await this.appendEvent(client, {
      eventType: "HouseholdInviteChanged",
      aggregateId: aggregateId("INVITE", row.invite_id),
      aggregateVersion: expired.version,
      actorId: "core-api",
      actorType: "SERVICE",
      correlationId,
      payload: {
        family_id: row.family_id,
        invite_id: row.invite_id,
        state: "EXPIRED",
        version: expired.version
      }
    });
    return expired;
  }

  private async validateChildScope(
    client: PoolClient,
    familyId: string,
    role: Exclude<HouseholdRole, "ACCOUNT_OWNER">,
    childProfileIds: readonly string[]
  ): Promise<boolean> {
    if (role === "FAMILY_ADMIN" && childProfileIds.length > 0) {
      return false;
    }
    if (childProfileIds.length === 0) {
      return true;
    }
    const result = await client.query<{ valid_count: string }>(
      `select count(*)::text as valid_count
       from family.child_profile
       where family_id = $1 and id = any($2::uuid[]) and archived_at is null`,
      [familyId, childProfileIds]
    );
    return Number(result.rows[0]?.valid_count ?? 0) === childProfileIds.length;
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

  public async createFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly recipientDigest: string;
    readonly recipientHint: string;
    readonly inviteProof: string;
    readonly requestedRole: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
    readonly childProfileIds: readonly string[];
    readonly expiresAt: Date;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyInviteProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_INVITE_CREATE",
      targetResource: targetResource("FAMILY", input.familyId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyInviteProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_CREATE",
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
          const existing = await this.findInvite(client, replay.response_reference ?? "", false);
          if (existing === undefined) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return { outcome: "SUCCESS", value: toInviteProjection(existing) };
        }
        if (
          !(await this.validateChildScope(
            client,
            input.familyId,
            input.requestedRole,
            input.childProfileIds
          ))
        ) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_CREATE",
            resourceId: input.familyId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "ALLOW",
            reason: "FAMILY_CHILD_SCOPE_INVALID"
          });
          return { outcome: "DENIED", reason: "FAMILY_CHILD_SCOPE_INVALID" };
        }

        const policy = await client.query<PolicyRow>(
          `select policy_version, max_owned_households_per_account,
                  max_memberships_per_account, max_caregivers_per_household
           from iam.authorization_policy where is_active limit 1`
        );
        const activePolicy = policy.rows[0];
        if (activePolicy?.policy_version !== "IH-SEC-1.0.0") {
          throw identityError("SERVICE_PERMISSION_DENIED");
        }
        const roleCount = await client.query<{ count: string }>(
          `select (
             (select count(*) from family.family_member
              where family_id = $1 and role = $2 and status = 'ACTIVE') +
             (select count(*) from family.household_invite
              where family_id = $1 and requested_role = $2 and status = 'PENDING'
                and expires_at > $3)
           )::text as count`,
          [input.familyId, input.requestedRole, input.now]
        );
        const maximum =
          input.requestedRole === "FAMILY_ADMIN" ? 1 : activePolicy.max_caregivers_per_household;
        if (Number(roleCount.rows[0]?.count ?? 0) >= maximum) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_CREATE",
            resourceId: input.familyId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "ALLOW",
            reason: "FAMILY_MEMBER_LIMIT",
            metadata: { policy_version: activePolicy.policy_version }
          });
          return { outcome: "DENIED", reason: "FAMILY_MEMBER_LIMIT" };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const inviteId = randomUUID();
        const inserted = await client.query<InviteRow>(
          `insert into family.household_invite (
             id, family_id, token_digest, recipient_digest, recipient_hint, requested_role,
             expires_at, created_by_user_id, created_at
           ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9)
           returning id as invite_id, family_id, token_digest, recipient_digest,
                     recipient_hint,
                     requested_role, status as state, expires_at, version,
                     '{}'::uuid[] as child_profile_ids`,
          [
            inviteId,
            input.familyId,
            this.digester.digest(input.inviteProof),
            input.recipientDigest,
            input.recipientHint,
            input.requestedRole,
            input.expiresAt,
            input.actor.accountId,
            input.now
          ]
        );
        if (input.childProfileIds.length > 0) {
          await client.query(
            `insert into family.household_invite_child_scope (
               invite_id, family_id, child_profile_id, created_at
             ) select $1, $2, child_id, $4
               from unnest($3::uuid[]) as child_id`,
            [inviteId, input.familyId, input.childProfileIds, input.now]
          );
        }
        const row = inserted.rows[0];
        if (row === undefined) {
          throw identityError("AUDIT_WRITE_FAILED");
        }
        const projection = toInviteProjection({
          ...row,
          child_profile_ids: [...input.childProfileIds].sort()
        });
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_INVITE_CREATE",
          resourceId: inviteId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            requested_role: input.requestedRole,
            child_scope_count: input.childProfileIds.length,
            policy_version: activePolicy.policy_version,
            before_version: null,
            after_version: 1
          }
        });
        await this.appendEvent(client, {
          eventType: "HouseholdInviteChanged",
          aggregateId: aggregateId("INVITE", inviteId),
          aggregateVersion: 1,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            invite_id: inviteId,
            state: "PENDING",
            version: 1
          }
        });
        await this.completeIdempotency(client, idempotencyId, 201, inviteId, input.now);
        return { outcome: "SUCCESS", value: projection };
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

  public async getFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<FamilyInviteProjection> {
    const outcome = await this.transaction<RepositoryOutcome<FamilyInviteProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const preview = await this.findInvite(client, input.inviteId, false);
        const subjectDigest = input.actor.subjectDigest;
        const previewProofValid =
          preview !== undefined &&
          subjectDigest !== undefined &&
          secureEqual(preview.token_digest, this.digester.digest(input.inviteProof)) &&
          secureEqual(preview.recipient_digest, subjectDigest);
        if (!previewProofValid) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_READ",
            resourceId: input.inviteId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: "AUTH_INVALID_CREDENTIALS"
          });
          return { outcome: "DENIED", reason: "AUTH_INVALID_CREDENTIALS" };
        }
        await client.query("select id from family.family where id = $1 for update", [
          preview.family_id
        ]);
        const row = await this.findInvite(client, input.inviteId, true);
        const proofValid =
          row !== undefined &&
          secureEqual(row.token_digest, this.digester.digest(input.inviteProof)) &&
          secureEqual(row.recipient_digest, subjectDigest);
        if (!proofValid) {
          return { outcome: "DENIED", reason: "AUTH_INVALID_CREDENTIALS" };
        }
        const current = await this.expireInviteIfNeeded(
          client,
          row,
          input.correlationId,
          input.now
        );
        const failure = this.inviteFailure(current, input.now);
        if (failure !== undefined) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_READ",
            resourceId: input.inviteId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "ALLOW",
            reason: failure
          });
          return { outcome: "DENIED", reason: failure };
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_INVITE_READ",
          resourceId: input.inviteId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: { family_id: row.family_id, version: row.version }
        });
        return { outcome: "SUCCESS", value: toInviteProjection(current) };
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

  public async acceptFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<FamilyMemberProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_INVITE_ACCEPT",
      targetResource: targetResource("INVITE", input.inviteId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyMemberProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const preview = await this.findInvite(client, input.inviteId, false);
        const subjectDigest = input.actor.subjectDigest;
        const previewProofValid =
          preview !== undefined &&
          subjectDigest !== undefined &&
          secureEqual(preview.token_digest, this.digester.digest(input.inviteProof)) &&
          secureEqual(preview.recipient_digest, subjectDigest);
        if (!previewProofValid) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_ACCEPT",
            resourceId: input.inviteId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: "AUTH_INVALID_CREDENTIALS"
          });
          return { outcome: "DENIED", reason: "AUTH_INVALID_CREDENTIALS" };
        }
        await client.query("select id from family.family where id = $1 for update", [
          preview.family_id
        ]);
        const row = await this.findInvite(client, input.inviteId, true);
        const proofValid =
          row !== undefined &&
          secureEqual(row.token_digest, this.digester.digest(input.inviteProof)) &&
          secureEqual(row.recipient_digest, subjectDigest);
        if (!proofValid) {
          return { outcome: "DENIED", reason: "AUTH_INVALID_CREDENTIALS" };
        }

        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          const member = await this.findMember(
            client,
            replay.response_reference ?? "",
            row.family_id,
            false
          );
          if (member === undefined) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return { outcome: "SUCCESS", value: toMemberProjection(member) };
        }
        const current = await this.expireInviteIfNeeded(
          client,
          row,
          input.command.correlationId,
          input.now
        );
        const failure = this.inviteFailure(current, input.now);
        if (failure !== undefined) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_ACCEPT",
            resourceId: input.inviteId,
            correlationId: input.command.correlationId,
            outcome: "CONFLICT",
            authorizationDecision: "ALLOW",
            reason: failure
          });
          return { outcome: "DENIED", reason: failure };
        }

        const eligibility = await client.query<{
          existing_count: string;
          membership_count: string;
          household_role_count: string;
          max_memberships: number;
          max_caregivers: number;
          policy_version: string;
        }>(
          `select
             (select count(*)::text from family.family_member
              where family_id = $1 and user_id = $2) as existing_count,
             (select count(*)::text from family.family_member
              where user_id = $2 and status = 'ACTIVE') as membership_count,
             (select count(*)::text from family.family_member
              where family_id = $1 and role = $3 and status = 'ACTIVE') as household_role_count,
             p.max_memberships_per_account as max_memberships,
             p.max_caregivers_per_household as max_caregivers,
             p.policy_version
           from iam.authorization_policy p where p.is_active limit 1`,
          [row.family_id, input.actor.accountId, row.requested_role]
        );
        const limits = eligibility.rows[0];
        if (limits?.policy_version !== "IH-SEC-1.0.0") {
          throw identityError("SERVICE_PERMISSION_DENIED");
        }
        if (Number(limits.existing_count) > 0) {
          return { outcome: "DENIED", reason: "FAMILY_INVITE_ALREADY_USED" };
        }
        const roleMaximum = row.requested_role === "FAMILY_ADMIN" ? 1 : limits.max_caregivers;
        if (
          Number(limits.membership_count) >= limits.max_memberships ||
          Number(limits.household_role_count) >= roleMaximum
        ) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_INVITE_ACCEPT",
            resourceId: input.inviteId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "ALLOW",
            reason: "FAMILY_MEMBER_LIMIT",
            metadata: { policy_version: limits.policy_version }
          });
          return { outcome: "DENIED", reason: "FAMILY_MEMBER_LIMIT" };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const memberId = randomUUID();
        const inserted = await client.query<MemberRow>(
          `insert into family.family_member (
             id, family_id, user_id, role, status, joined_at, created_at
           ) values ($1, $2, $3, $4, 'ACTIVE', $5, $5)
           returning id as member_id, family_id, user_id as account_id, role, status,
                     version, authorization_version, '{}'::uuid[] as child_profile_ids`,
          [memberId, row.family_id, input.actor.accountId, row.requested_role, input.now]
        );
        if (row.child_profile_ids.length > 0) {
          await client.query(
            `insert into family.member_child_scope (membership_id, child_profile_id, created_at)
             select $1, child_id, $3 from unnest($2::uuid[]) as child_id`,
            [memberId, row.child_profile_ids, input.now]
          );
        }
        const consumed = await client.query<InviteRow>(
          `update family.household_invite
           set status = 'ACCEPTED', accepted_by_user_id = $2, terminal_at = $3
           where id = $1 and status = 'PENDING'
           returning id as invite_id, family_id, token_digest, recipient_digest,
                     requested_role, status as state, expires_at, version,
                     $4::uuid[] as child_profile_ids`,
          [input.inviteId, input.actor.accountId, input.now, row.child_profile_ids]
        );
        const member = inserted.rows[0];
        const invite = consumed.rows[0];
        if (member === undefined || invite === undefined) {
          throw identityError("FAMILY_INVITE_ALREADY_USED");
        }
        const persistedMember = await this.findMember(client, memberId, row.family_id, false);
        if (persistedMember === undefined) {
          throw identityError("AUDIT_WRITE_FAILED");
        }
        const projection = toMemberProjection(persistedMember);
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_INVITE_ACCEPT",
          resourceId: input.inviteId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: row.family_id,
            membership_id: memberId,
            requested_role: row.requested_role,
            child_scope_count: row.child_profile_ids.length,
            policy_version: limits.policy_version,
            before_version: row.version,
            after_version: invite.version
          }
        });
        await this.appendEvent(client, {
          eventType: "HouseholdInviteChanged",
          aggregateId: aggregateId("INVITE", input.inviteId),
          aggregateVersion: invite.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: row.family_id,
            invite_id: input.inviteId,
            state: "ACCEPTED",
            version: invite.version,
            membership_id: memberId
          }
        });
        await this.appendEvent(client, {
          eventType: "MembershipChanged",
          aggregateId: aggregateId("MEMBERSHIP", memberId),
          aggregateVersion: 1,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: row.family_id,
            membership_id: memberId,
            change_type: "ACTIVATED",
            role: row.requested_role,
            version: 1,
            authorization_version: 1
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, memberId, input.now);
        return { outcome: "SUCCESS", value: projection };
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

  public async declineFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<FamilyInviteProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_INVITE_DECLINE",
      targetResource: targetResource("INVITE", input.inviteId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyInviteProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const row = await this.findInvite(client, input.inviteId, true);
        const subjectDigest = input.actor.subjectDigest;
        const proofValid =
          row !== undefined &&
          subjectDigest !== undefined &&
          secureEqual(row.token_digest, this.digester.digest(input.inviteProof)) &&
          secureEqual(row.recipient_digest, subjectDigest);
        if (!proofValid) {
          return { outcome: "DENIED", reason: "AUTH_INVALID_CREDENTIALS" };
        }
        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          return { outcome: "SUCCESS", value: toInviteProjection(row) };
        }
        const current = await this.expireInviteIfNeeded(
          client,
          row,
          input.command.correlationId,
          input.now
        );
        const failure = this.inviteFailure(current, input.now);
        if (failure !== undefined) {
          return { outcome: "DENIED", reason: failure };
        }
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const updated = await client.query<InviteRow>(
          `update family.household_invite
           set status = 'DECLINED', terminal_at = $2
           where id = $1 and status = 'PENDING'
           returning id as invite_id, family_id, token_digest, recipient_digest,
                     requested_role, status as state, expires_at, version,
                     $3::uuid[] as child_profile_ids`,
          [input.inviteId, input.now, row.child_profile_ids]
        );
        const declined = updated.rows[0];
        if (declined === undefined) {
          throw identityError("FAMILY_INVITE_ALREADY_USED");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_INVITE_DECLINE",
          resourceId: input.inviteId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: row.family_id,
            before_version: row.version,
            after_version: declined.version
          }
        });
        await this.appendEvent(client, {
          eventType: "HouseholdInviteChanged",
          aggregateId: aggregateId("INVITE", input.inviteId),
          aggregateVersion: declined.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: row.family_id,
            invite_id: input.inviteId,
            state: "DECLINED",
            version: declined.version
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.inviteId, input.now);
        return { outcome: "SUCCESS", value: toInviteProjection(declined) };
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

  public async revokeFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly inviteId: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyInviteProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_INVITE_REVOKE",
      targetResource: targetResource("INVITE", input.inviteId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyInviteProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          return {
            outcome: "DENIED",
            reason:
              decision.reason === "RECENT_AUTH_REQUIRED"
                ? "AUTH_RECENT_LOGIN_REQUIRED"
                : "FAMILY_ACCESS_DENIED"
          };
        }
        const row = await this.findInvite(client, input.inviteId, true);
        if (row?.family_id !== input.familyId) {
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          return { outcome: "SUCCESS", value: toInviteProjection(row) };
        }
        const current = await this.expireInviteIfNeeded(
          client,
          row,
          input.command.correlationId,
          input.now
        );
        const failure = this.inviteFailure(current, input.now);
        if (failure !== undefined) {
          return { outcome: "DENIED", reason: failure };
        }
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const updated = await client.query<InviteRow>(
          `update family.household_invite
           set status = 'REVOKED', terminal_at = $2
           where id = $1 and status = 'PENDING'
           returning id as invite_id, family_id, token_digest, recipient_digest,
                     requested_role, status as state, expires_at, version,
                     $3::uuid[] as child_profile_ids`,
          [input.inviteId, input.now, row.child_profile_ids]
        );
        const revoked = updated.rows[0];
        if (revoked === undefined) {
          throw identityError("FAMILY_INVITE_ALREADY_USED");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_INVITE_REVOKE",
          resourceId: input.inviteId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            before_version: row.version,
            after_version: revoked.version
          }
        });
        await this.appendEvent(client, {
          eventType: "HouseholdInviteChanged",
          aggregateId: aggregateId("INVITE", input.inviteId),
          aggregateVersion: revoked.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            invite_id: input.inviteId,
            state: "REVOKED",
            version: revoked.version
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.inviteId, input.now);
        return { outcome: "SUCCESS", value: toInviteProjection(revoked) };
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

  public async listFamilyMembers(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<readonly FamilyMemberProjection[]> {
    const outcome = await this.transaction<RepositoryOutcome<readonly FamilyMemberProjection[]>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_MEMBER_LIST",
            resourceId: input.familyId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        const result = await client.query<MemberRow>(
          `select fm.id as member_id, fm.family_id, fm.user_id as account_id,
                  p.display_name, fm.role, fm.status, fm.version, fm.authorization_version,
                  coalesce((select array_agg(scope.child_profile_id order by scope.child_profile_id)
                    from family.member_child_scope scope
                    where scope.membership_id = fm.id), '{}')::uuid[] as child_profile_ids
           from family.family_member fm
           left join iam.profile p on p.user_id = fm.user_id
           where fm.family_id = $1 and fm.status in ('ACTIVE', 'REVOKED')
             and ($2::boolean = false or fm.user_id = $3)
           order by fm.created_at, fm.id`,
          [input.familyId, family.role === "CAREGIVER", input.actor.accountId]
        );
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_MEMBER_LIST",
          resourceId: input.familyId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: {
            projection: family.role === "CAREGIVER" ? "SELF_ONLY" : "HOUSEHOLD",
            result_count: result.rows.length
          }
        });
        return { outcome: "SUCCESS", value: result.rows.map(toMemberProjection) };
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

  public async getFamilyDirectory(
    input: Parameters<HouseholdRepository["getFamilyDirectory"]>[0]
  ): Promise<FamilyDirectoryProjection> {
    const outcome = await this.transaction<RepositoryOutcome<FamilyDirectoryProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_DIRECTORY_READ",
            resourceId: input.familyId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        const members = await client.query<MemberRow>(
          `select fm.id as member_id, fm.family_id, fm.user_id as account_id,
                  p.display_name, fm.role, fm.status, fm.version,
                  fm.authorization_version,
                  coalesce((select array_agg(scope.child_profile_id order by scope.child_profile_id)
                    from family.member_child_scope scope
                    where scope.membership_id = fm.id), '{}')::uuid[] as child_profile_ids
           from family.family_member fm
           left join iam.profile p on p.user_id = fm.user_id
           where fm.family_id = $1 and fm.status in ('ACTIVE', 'REVOKED')
           order by fm.created_at, fm.id`,
          [input.familyId]
        );
        const invitations = await client.query<InviteRow>(
          `select i.id as invite_id, i.family_id, i.token_digest, i.recipient_digest,
                  i.recipient_hint, i.requested_role, i.status as state, i.expires_at,
                  i.version,
                  coalesce((select array_agg(scope.child_profile_id order by scope.child_profile_id)
                    from family.household_invite_child_scope scope
                    where scope.invite_id = i.id), '{}')::uuid[] as child_profile_ids
           from family.household_invite i
           where i.family_id = $1 and i.status = 'PENDING' and i.expires_at > $2
           order by i.created_at, i.id`,
          [input.familyId, input.now]
        );
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_DIRECTORY_READ",
          resourceId: input.familyId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: {
            member_count: members.rows.length,
            pending_invitation_count: invitations.rows.length
          }
        });
        return {
          outcome: "SUCCESS",
          value: {
            family_id: input.familyId,
            members: members.rows.map(toMemberProjection),
            pending_invitations: invitations.rows.map(toInviteProjection),
            can_invite: true
          }
        };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", {
        current_version: outcome.currentVersion
      });
    }
    throw identityError(outcome.reason);
  }

  public async updateFamilyMember(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly memberId: string;
    readonly role: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
    readonly childProfileIds: readonly string[];
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (
      actorRole: HouseholdRole,
      targetRole: HouseholdRole
    ) => HouseholdAuthorizationDecision;
  }): Promise<FamilyMemberProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_MEMBER_UPDATE",
      targetResource: targetResource("MEMBERSHIP", input.memberId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<FamilyMemberProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const target = await this.findMember(client, input.memberId, input.familyId, true);
        if (target?.role === "ACCOUNT_OWNER") {
          return { outcome: "DENIED", reason: "FAMILY_LAST_OWNER_REQUIRED" };
        }
        const decision =
          family?.membership_status !== "ACTIVE" || target?.status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role, target.role);
        if (
          family?.membership_status !== "ACTIVE" ||
          target?.status !== "ACTIVE" ||
          !decision.allowed
        ) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_MEMBER_UPDATE",
            resourceId: input.memberId,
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
          return { outcome: "SUCCESS", value: toMemberProjection(target) };
        }
        if (target.version !== input.expectedVersion) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_MEMBER_UPDATE",
            resourceId: input.memberId,
            correlationId: input.command.correlationId,
            outcome: "CONFLICT",
            authorizationDecision: "ALLOW",
            reason: "STALE_RESOURCE_VERSION",
            metadata: {
              expected_version: input.expectedVersion,
              current_version: target.version
            }
          });
          return { outcome: "STALE", currentVersion: target.version };
        }
        if (
          !(await this.validateChildScope(
            client,
            input.familyId,
            input.role,
            input.childProfileIds
          ))
        ) {
          return { outcome: "DENIED", reason: "FAMILY_CHILD_SCOPE_INVALID" };
        }
        const requestedScope = [...input.childProfileIds].sort();
        const currentScope = [...target.child_profile_ids].sort();
        const roleChanged = target.role !== input.role;
        const scopeChanged = JSON.stringify(currentScope) !== JSON.stringify(requestedScope);
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        if (!roleChanged && !scopeChanged) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_MEMBER_UPDATE",
            resourceId: input.memberId,
            correlationId: input.command.correlationId,
            outcome: "SUCCESS",
            authorizationDecision: "ALLOW",
            idempotencyReference: idempotencyId,
            metadata: {
              family_id: input.familyId,
              before_version: target.version,
              after_version: target.version,
              changed: false
            }
          });
          await this.completeIdempotency(client, idempotencyId, 200, input.memberId, input.now);
          return { outcome: "SUCCESS", value: toMemberProjection(target) };
        }

        const updated = await client.query<MemberRow>(
          `update family.family_member
           set role = $3, version = version + 1,
               authorization_version = authorization_version + 1
           where id = $1 and family_id = $2 and version = $4 and status = 'ACTIVE'
           returning id as member_id, family_id, user_id as account_id, role, status,
                     version, authorization_version, $5::uuid[] as child_profile_ids`,
          [input.memberId, input.familyId, input.role, target.version, requestedScope]
        );
        const member = updated.rows[0];
        if (member === undefined) {
          throw identityError("STALE_RESOURCE_VERSION");
        }
        await client.query("delete from family.member_child_scope where membership_id = $1", [
          input.memberId
        ]);
        if (requestedScope.length > 0) {
          await client.query(
            `insert into family.member_child_scope (membership_id, child_profile_id, created_at)
             select $1, child_id, $3 from unnest($2::uuid[]) as child_id`,
            [input.memberId, requestedScope, input.now]
          );
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_MEMBER_UPDATE",
          resourceId: input.memberId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            before_role: target.role,
            after_role: member.role,
            before_scope_count: currentScope.length,
            after_scope_count: requestedScope.length,
            before_version: target.version,
            after_version: member.version
          }
        });
        await this.appendEvent(client, {
          eventType: "MembershipChanged",
          aggregateId: aggregateId("MEMBERSHIP", input.memberId),
          aggregateVersion: member.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            membership_id: input.memberId,
            change_type: roleChanged ? "ROLE_CHANGED" : "SCOPE_CHANGED",
            role: member.role,
            version: member.version,
            authorization_version: asNumber(member.authorization_version)
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.memberId, input.now);
        return { outcome: "SUCCESS", value: toMemberProjection(member) };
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

  public async revokeFamilyMember(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly memberId: string;
    readonly expectedAuthorizationVersion: number;
    readonly reasonCode: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (
      actorRole: HouseholdRole,
      targetRole: HouseholdRole
    ) => HouseholdAuthorizationDecision;
  }): Promise<VersionedCommandResult> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_MEMBER_REVOKE",
      targetResource: targetResource("MEMBERSHIP", input.memberId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<VersionedCommandResult>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const target = await this.findMember(client, input.memberId, input.familyId, true);
        if (target?.role === "ACCOUNT_OWNER") {
          return { outcome: "DENIED", reason: "FAMILY_LAST_OWNER_REQUIRED" };
        }
        const decision =
          family?.membership_status !== "ACTIVE" || target === undefined
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role, target.role);
        if (family?.membership_status !== "ACTIVE" || target === undefined || !decision.allowed) {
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
          return {
            outcome: "SUCCESS",
            value: {
              resource_id: target.member_id,
              version: target.version,
              authorization_version: asNumber(target.authorization_version)
            }
          };
        }
        if (target.status !== "ACTIVE") {
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        if (asNumber(target.authorization_version) !== input.expectedAuthorizationVersion) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_MEMBER_REVOKE",
            resourceId: input.memberId,
            correlationId: input.command.correlationId,
            outcome: "CONFLICT",
            authorizationDecision: "ALLOW",
            reason: "STALE_RESOURCE_VERSION",
            metadata: {
              expected_authorization_version: input.expectedAuthorizationVersion,
              current_authorization_version: asNumber(target.authorization_version)
            }
          });
          return {
            outcome: "STALE",
            currentVersion: asNumber(target.authorization_version)
          };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const updated = await client.query<MemberRow>(
          `update family.family_member
           set status = 'REVOKED', revoked_at = $3, version = version + 1,
               authorization_version = authorization_version + 1
           where id = $1 and family_id = $2 and status = 'ACTIVE'
           returning id as member_id, family_id, user_id as account_id, role, status,
                     version, authorization_version, '{}'::uuid[] as child_profile_ids`,
          [input.memberId, input.familyId, input.now]
        );
        const revoked = updated.rows[0];
        if (revoked === undefined) {
          throw identityError("STALE_RESOURCE_VERSION");
        }
        await client.query("delete from family.member_child_scope where membership_id = $1", [
          input.memberId
        ]);
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_MEMBER_REVOKE",
          resourceId: input.memberId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            role: revoked.role,
            reason_code: input.reasonCode,
            before_version: target.version,
            after_version: revoked.version,
            before_authorization_version: asNumber(target.authorization_version),
            after_authorization_version: asNumber(revoked.authorization_version)
          }
        });
        await this.appendEvent(client, {
          eventType: "MembershipChanged",
          aggregateId: aggregateId("MEMBERSHIP", input.memberId),
          aggregateVersion: revoked.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            membership_id: input.memberId,
            change_type: "REVOKED",
            role: revoked.role,
            version: revoked.version,
            authorization_version: asNumber(revoked.authorization_version)
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.memberId, input.now);
        return {
          outcome: "SUCCESS",
          value: {
            resource_id: input.memberId,
            version: revoked.version,
            authorization_version: asNumber(revoked.authorization_version)
          }
        };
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

  public async createChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly nickname?: string | null | undefined;
    readonly ageBand: ChildAgeBand;
    readonly languageMode: ChildLanguageMode;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_CHILD_CREATE",
      targetResource: targetResource("FAMILY", input.familyId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<ChildProfileProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_CREATE",
            resourceId: input.familyId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }

        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          const child = await this.findChildProfile(
            client,
            replay.response_reference ?? "",
            input.familyId,
            false
          );
          if (child === undefined) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const childProfileId = randomUUID();
        const created = await client.query<ChildProfileRow>(
          `insert into family.child_profile (
             id, family_id, nickname, age_band, language_mode, preferences,
             created_at, updated_at
           ) values ($1, $2, $3, $4, $5, '{}'::jsonb, $6, $6)
           returning id as child_profile_id, family_id, nickname, age_band,
                     language_mode, archived_at, version`,
          [
            childProfileId,
            input.familyId,
            input.nickname ?? null,
            input.ageBand,
            input.languageMode,
            input.now
          ]
        );
        const child = created.rows[0];
        if (child === undefined) {
          throw identityError("AUDIT_WRITE_FAILED");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_CHILD_CREATE",
          resourceId: childProfileId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            before_version: null,
            after_version: child.version,
            changed_field_classes: ["NICKNAME", "AGE_BAND", "LANGUAGE_MODE"]
          }
        });
        await this.appendEvent(client, {
          eventType: "ChildProfileChanged",
          aggregateId: aggregateId("CHILD_PROFILE", childProfileId),
          aggregateVersion: child.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            child_profile_id: childProfileId,
            change_type: "CREATED",
            version: child.version
          }
        });
        await this.completeIdempotency(client, idempotencyId, 201, childProfileId, input.now);
        return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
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

  public async getChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly childProfileId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (
      role: HouseholdRole,
      childScopeGranted: boolean,
      childProfileActive: boolean
    ) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection> {
    const outcome = await this.transaction<RepositoryOutcome<ChildProfileProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const child = await this.findChildProfile(
          client,
          input.childProfileId,
          input.familyId,
          false
        );
        let childScopeGranted = false;
        if (family !== undefined && child !== undefined) {
          const scope = await client.query<{ granted: boolean }>(
            `select exists(
               select 1 from family.member_child_scope
               where membership_id = $1 and child_profile_id = $2
             ) as granted`,
            [family.membership_id, input.childProfileId]
          );
          childScopeGranted = scope.rows[0]?.granted === true;
        }
        const decision =
          family?.membership_status !== "ACTIVE" || child === undefined
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role, childScopeGranted, child.archived_at === null);
        if (family?.membership_status !== "ACTIVE" || child === undefined || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_READ",
            resourceId: input.childProfileId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_CHILD_READ",
          resourceId: input.childProfileId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: {
            family_id: input.familyId,
            role: family.role,
            child_scope_granted: childScopeGranted,
            version: child.version
          }
        });
        return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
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

  public async listChildProfiles(
    input: Parameters<HouseholdRepository["listChildProfiles"]>[0]
  ): Promise<readonly ChildProfileProjection[]> {
    const outcome = await this.transaction<RepositoryOutcome<readonly ChildProfileProjection[]>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role, false, true);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_LIST",
            resourceId: input.familyId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        const result = await client.query<ChildProfileRow>(
          `select cp.id as child_profile_id, cp.family_id, cp.nickname, cp.age_band,
                cp.language_mode, cp.archived_at, cp.version
         from family.child_profile cp
         where cp.family_id = $1 and cp.archived_at is null
           and (
             $2::boolean = false
             or exists (
               select 1
               from family.member_child_scope scope
               where scope.membership_id = $3 and scope.child_profile_id = cp.id
             )
           )
         order by cp.created_at, cp.id`,
          [input.familyId, family.role === "CAREGIVER", family.membership_id]
        );
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_CHILD_LIST",
          resourceId: input.familyId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: {
            projection: family.role === "CAREGIVER" ? "EXPLICIT_SCOPE" : "HOUSEHOLD",
            result_count: result.rows.length
          }
        });
        return { outcome: "SUCCESS", value: result.rows.map(toChildProfileProjection) };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    throw identityError(outcome.outcome === "STALE" ? "STALE_RESOURCE_VERSION" : outcome.reason);
  }

  public async updateChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly childProfileId: string;
    readonly nickname?: string | null | undefined;
    readonly ageBand: ChildAgeBand;
    readonly languageMode: ChildLanguageMode;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_CHILD_UPDATE",
      targetResource: targetResource("CHILD_PROFILE", input.childProfileId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<ChildProfileProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const child = await this.findChildProfile(
          client,
          input.childProfileId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE" || child === undefined
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || child === undefined || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_UPDATE",
            resourceId: input.childProfileId,
            correlationId: input.command.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: decision.reason
          });
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }

        const replay = await this.findIdempotency(client, idempotencyInput);
        if (replay !== undefined) {
          return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
        }
        if (child.archived_at !== null) {
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        if (child.version !== input.expectedVersion) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_UPDATE",
            resourceId: input.childProfileId,
            correlationId: input.command.correlationId,
            outcome: "CONFLICT",
            authorizationDecision: "ALLOW",
            reason: "STALE_RESOURCE_VERSION",
            metadata: {
              expected_version: input.expectedVersion,
              current_version: child.version
            }
          });
          return { outcome: "STALE", currentVersion: child.version };
        }

        const nextNickname = input.nickname === undefined ? child.nickname : input.nickname;
        const changedFieldClasses = [
          ...(nextNickname === child.nickname ? [] : ["NICKNAME"]),
          ...(input.ageBand === child.age_band ? [] : ["AGE_BAND"]),
          ...(input.languageMode === child.language_mode ? [] : ["LANGUAGE_MODE"])
        ];
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        if (changedFieldClasses.length === 0) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_UPDATE",
            resourceId: input.childProfileId,
            correlationId: input.command.correlationId,
            outcome: "SUCCESS",
            authorizationDecision: "ALLOW",
            idempotencyReference: idempotencyId,
            metadata: {
              family_id: input.familyId,
              before_version: child.version,
              after_version: child.version,
              changed_field_classes: []
            }
          });
          await this.completeIdempotency(
            client,
            idempotencyId,
            200,
            input.childProfileId,
            input.now
          );
          return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
        }

        const updated = await client.query<ChildProfileRow>(
          `update family.child_profile
           set nickname = $3, age_band = $4, language_mode = $5,
               version = version + 1, updated_at = $6
           where id = $1 and family_id = $2 and version = $7 and archived_at is null
           returning id as child_profile_id, family_id, nickname, age_band,
                     language_mode, archived_at, version`,
          [
            input.childProfileId,
            input.familyId,
            nextNickname,
            input.ageBand,
            input.languageMode,
            input.now,
            child.version
          ]
        );
        const next = updated.rows[0];
        if (next === undefined) {
          throw identityError("STALE_RESOURCE_VERSION");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_CHILD_UPDATE",
          resourceId: input.childProfileId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            before_version: child.version,
            after_version: next.version,
            changed_field_classes: changedFieldClasses
          }
        });
        await this.appendEvent(client, {
          eventType: "ChildProfileChanged",
          aggregateId: aggregateId("CHILD_PROFILE", input.childProfileId),
          aggregateVersion: next.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            child_profile_id: input.childProfileId,
            change_type: "UPDATED",
            version: next.version
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.childProfileId, input.now);
        return { outcome: "SUCCESS", value: toChildProfileProjection(next) };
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

  public async archiveChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly childProfileId: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_CHILD_ARCHIVE",
      targetResource: targetResource("CHILD_PROFILE", input.childProfileId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<ChildProfileProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const child = await this.findChildProfile(
          client,
          input.childProfileId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE" || child === undefined
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || child === undefined || !decision.allowed) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_ARCHIVE",
            resourceId: input.childProfileId,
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
          return { outcome: "SUCCESS", value: toChildProfileProjection(child) };
        }
        if (child.archived_at !== null) {
          return { outcome: "DENIED", reason: "FAMILY_ACCESS_DENIED" };
        }
        if (child.version !== input.expectedVersion) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_CHILD_ARCHIVE",
            resourceId: input.childProfileId,
            correlationId: input.command.correlationId,
            outcome: "CONFLICT",
            authorizationDecision: "ALLOW",
            reason: "STALE_RESOURCE_VERSION",
            metadata: {
              expected_version: input.expectedVersion,
              current_version: child.version
            }
          });
          return { outcome: "STALE", currentVersion: child.version };
        }

        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const archived = await client.query<ChildProfileRow>(
          `update family.child_profile
           set archived_at = $3, updated_at = $3, version = version + 1
           where id = $1 and family_id = $2 and version = $4 and archived_at is null
           returning id as child_profile_id, family_id, nickname, age_band,
                     language_mode, archived_at, version`,
          [input.childProfileId, input.familyId, input.now, child.version]
        );
        const next = archived.rows[0];
        if (next === undefined) {
          throw identityError("STALE_RESOURCE_VERSION");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_CHILD_ARCHIVE",
          resourceId: input.childProfileId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            before_version: child.version,
            after_version: next.version,
            changed_field_classes: ["LIFECYCLE_STATUS"]
          }
        });
        await this.appendEvent(client, {
          eventType: "ChildProfileChanged",
          aggregateId: aggregateId("CHILD_PROFILE", input.childProfileId),
          aggregateVersion: next.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            child_profile_id: input.childProfileId,
            change_type: "ARCHIVED",
            version: next.version
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, input.childProfileId, input.now);
        return { outcome: "SUCCESS", value: toChildProfileProjection(next) };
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

  public async getSharedDeviceMode(
    input: Parameters<HouseholdRepository["getSharedDeviceMode"]>[0]
  ): Promise<SharedDeviceModeProjection> {
    const outcome = await this.transaction<RepositoryOutcome<SharedDeviceModeProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        const mode = await this.findSharedDeviceMode(client, input.familyId, input.deviceId, false);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed || mode === undefined) {
          await this.appendAudit(client, {
            actorId: input.actor.accountId,
            action: "IH_SHARED_DEVICE_READ",
            resourceId: input.deviceId,
            correlationId: input.correlationId,
            outcome: "DENY",
            authorizationDecision: "DENY",
            reason: mode === undefined ? "RESOURCE_NOT_FOUND" : decision.reason
          });
          return {
            outcome: "DENIED",
            reason:
              mode === undefined && family?.membership_status === "ACTIVE" && decision.allowed
                ? "RESOURCE_NOT_FOUND"
                : "FAMILY_ACCESS_DENIED"
          };
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_SHARED_DEVICE_READ",
          resourceId: input.deviceId,
          correlationId: input.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          metadata: { family_id: input.familyId, state: mode.state }
        });
        return {
          outcome: "SUCCESS",
          value: toSharedDeviceModeProjection(mode, family.role, input.now)
        };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    throw identityError(outcome.outcome === "STALE" ? "STALE_RESOURCE_VERSION" : outcome.reason);
  }

  public async enableSharedDeviceMode(
    input: Parameters<HouseholdRepository["enableSharedDeviceMode"]>[0]
  ): Promise<SharedDeviceModeProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId: "IH_SHARED_DEVICE_ENABLE",
      targetResource: targetResource("SHARED_DEVICE", input.deviceId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<SharedDeviceModeProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          true
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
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
          const existing = await this.findSharedDeviceMode(
            client,
            input.familyId,
            input.deviceId,
            false
          );
          if (existing === undefined) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return {
            outcome: "SUCCESS",
            value: toSharedDeviceModeProjection(existing, family.role, input.now)
          };
        }
        const device = await client.query<{ id: string }>(
          `select id
           from iam.device_registration
           where id = $1 and user_id = $2 and trust_state = 'TRUSTED'
           for update`,
          [input.deviceId, input.actor.accountId]
        );
        if (device.rows[0] === undefined) {
          return { outcome: "DENIED", reason: "SHARED_DEVICE_MODE_POLICY_DENIED" };
        }
        const existing = await this.findSharedDeviceMode(
          client,
          input.familyId,
          input.deviceId,
          true
        );
        if (existing !== undefined) {
          throw identityError("SHARED_DEVICE_STATE_CONFLICT", {
            current_state: existing.state
          });
        }
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const modeId = randomUUID();
        const inserted = await client.query<SharedDeviceModeRow>(
          `insert into iam.shared_device_mode (
             id, family_id, device_id, state, configured_by_user_id,
             authorization_version, created_at, updated_at
           ) values ($1, $2, $3, 'ADULT_READY', $4, $5, $6, $6)
           returning id as mode_id, family_id, device_id, state,
                     parent_mode_expires_at, version, authorization_version`,
          [
            modeId,
            input.familyId,
            input.deviceId,
            input.actor.accountId,
            family.authorization_version,
            input.now
          ]
        );
        const mode = inserted.rows[0];
        if (mode === undefined) {
          throw identityError("AUDIT_WRITE_FAILED");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: "IH_SHARED_DEVICE_ENABLE",
          resourceId: input.deviceId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: { family_id: input.familyId, from_state: null, to_state: mode.state }
        });
        await this.appendEvent(client, {
          eventType: "SharedDeviceModeChanged",
          aggregateId: aggregateId("SHARED_DEVICE", input.deviceId),
          aggregateVersion: mode.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            device_id: input.deviceId,
            from_state: null,
            to_state: mode.state,
            version: mode.version,
            authorization_version: asNumber(mode.authorization_version)
          }
        });
        await this.completeIdempotency(client, idempotencyId, 201, modeId, input.now);
        return {
          outcome: "SUCCESS",
          value: toSharedDeviceModeProjection(mode, family.role, input.now)
        };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", {
        current_version: outcome.currentVersion
      });
    }
    throw identityError(
      outcome.reason === "AUTH_RECENT_LOGIN_REQUIRED"
        ? "AUTH_RECENT_LOGIN_REQUIRED"
        : "FAMILY_ACCESS_DENIED"
    );
  }

  private async transitionSharedDeviceMode(
    input: SharedDeviceTransitionInput,
    commandId:
      "IH_SHARED_DEVICE_ENTER_PARENT" | "IH_SHARED_DEVICE_EXIT_PARENT" | "IH_SHARED_DEVICE_DISABLE",
    toState: "PARENT_MODE" | "ADULT_READY" | "DISABLED"
  ): Promise<SharedDeviceModeProjection> {
    const idempotencyInput = {
      actorId: input.actor.accountId,
      commandId,
      targetResource: targetResource("SHARED_DEVICE", input.deviceId),
      command: input.command,
      fingerprint: input.fingerprint,
      now: input.now
    };
    const outcome = await this.transaction<RepositoryOutcome<SharedDeviceModeProjection>>(
      async (client) => {
        await this.requireActiveActor(client, input.actor, input.now);
        const family = await this.findFamilyForActor(
          client,
          input.actor.accountId,
          input.familyId,
          false
        );
        const decision =
          family?.membership_status !== "ACTIVE"
            ? { allowed: false, reason: "ACTIVE_MEMBERSHIP_REQUIRED" }
            : input.authorize(family.role);
        if (family?.membership_status !== "ACTIVE" || !decision.allowed) {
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
          const replayed = await this.findSharedDeviceMode(
            client,
            input.familyId,
            input.deviceId,
            false
          );
          if (replayed === undefined) {
            throw identityError("AUDIT_WRITE_FAILED");
          }
          return {
            outcome: "SUCCESS",
            value: toSharedDeviceModeProjection(replayed, family.role, input.now)
          };
        }
        const current = await this.findSharedDeviceMode(
          client,
          input.familyId,
          input.deviceId,
          true
        );
        if (current === undefined) {
          throw identityError("RESOURCE_NOT_FOUND");
        }
        if (current.version !== input.expectedVersion) {
          return { outcome: "STALE", currentVersion: current.version };
        }
        const parentExpired =
          current.state === "PARENT_MODE" &&
          current.parent_mode_expires_at !== null &&
          current.parent_mode_expires_at.getTime() <= input.now.getTime();
        const stateAllowed =
          toState === "PARENT_MODE"
            ? current.state === "ADULT_READY" || parentExpired
            : toState === "ADULT_READY"
              ? current.state === "PARENT_MODE"
              : current.state !== "DISABLED" && current.state !== "REVOKED";
        if (!stateAllowed) {
          if (current.state === "DISABLED") {
            throw identityError("SHARED_DEVICE_MODE_DISABLED");
          }
          throw identityError("SHARED_DEVICE_STATE_CONFLICT", {
            current_state: current.state
          });
        }
        if (commandId === "IH_SHARED_DEVICE_DISABLE") {
          if (input.stepUpIntentId === undefined || input.actionDigest === undefined) {
            throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
          }
          const stepUpResult = await client.query<SharedDeviceStepUpRow>(
            `select id, purpose, secret_digest, status, account_user_id, expires_at
             from iam.auth_challenge where id = $1 for update`,
            [input.stepUpIntentId]
          );
          const stepUp = stepUpResult.rows[0];
          if (
            stepUp?.purpose !== "STEP_UP" ||
            stepUp.status !== "VERIFIED" ||
            stepUp.account_user_id !== input.actor.accountId ||
            stepUp.secret_digest !== input.actionDigest ||
            stepUp.expires_at.getTime() <= input.now.getTime()
          ) {
            throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
          }
          const consumed = await client.query(
            `update iam.auth_challenge
             set status = 'CONSUMED', consumed_at = $2, version = version + 1
             where id = $1 and status = 'VERIFIED'`,
            [input.stepUpIntentId, input.now]
          );
          if (consumed.rowCount !== 1) {
            throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
          }
        }
        const idempotencyId = await this.beginIdempotency(client, idempotencyInput);
        const parentModeExpiresAt =
          toState === "PARENT_MODE" ? new Date(input.now.getTime() + 300 * 1000) : null;
        const updated = await client.query<SharedDeviceModeRow>(
          `update iam.shared_device_mode
           set state = $3,
               active_adult_user_id = $4,
               parent_mode_expires_at = $5,
               offline_authorization_digest = null,
               offline_authorization_expires_at = null,
               version = version + 1,
               authorization_version = authorization_version + 1,
               updated_at = $6
           where family_id = $1 and device_id = $2 and version = $7
           returning id as mode_id, family_id, device_id, state,
                     parent_mode_expires_at, version, authorization_version`,
          [
            input.familyId,
            input.deviceId,
            toState,
            toState === "PARENT_MODE" ? input.actor.accountId : null,
            parentModeExpiresAt,
            input.now,
            current.version
          ]
        );
        const mode = updated.rows[0];
        if (mode === undefined) {
          throw identityError("STALE_RESOURCE_VERSION");
        }
        await this.appendAudit(client, {
          actorId: input.actor.accountId,
          action: commandId,
          resourceId: input.deviceId,
          correlationId: input.command.correlationId,
          outcome: "SUCCESS",
          authorizationDecision: "ALLOW",
          idempotencyReference: idempotencyId,
          metadata: {
            family_id: input.familyId,
            from_state: current.state,
            to_state: mode.state,
            parent_inactivity_seconds: 300,
            ...(input.stepUpIntentId === undefined
              ? {}
              : { step_up_intent_id: input.stepUpIntentId })
          }
        });
        await this.appendEvent(client, {
          eventType: "SharedDeviceModeChanged",
          aggregateId: aggregateId("SHARED_DEVICE", input.deviceId),
          aggregateVersion: mode.version,
          actorId: input.actor.accountId,
          correlationId: input.command.correlationId,
          payload: {
            family_id: input.familyId,
            device_id: input.deviceId,
            from_state: current.state,
            to_state: mode.state,
            version: mode.version,
            authorization_version: asNumber(mode.authorization_version)
          }
        });
        await this.completeIdempotency(client, idempotencyId, 200, mode.mode_id, input.now);
        return {
          outcome: "SUCCESS",
          value: toSharedDeviceModeProjection(mode, family.role, input.now)
        };
      }
    );
    if (outcome.outcome === "SUCCESS") {
      return outcome.value;
    }
    if (outcome.outcome === "STALE") {
      throw identityError("STALE_RESOURCE_VERSION", {
        current_version: outcome.currentVersion
      });
    }
    throw identityError(
      outcome.reason === "AUTH_RECENT_LOGIN_REQUIRED"
        ? "AUTH_RECENT_LOGIN_REQUIRED"
        : "FAMILY_ACCESS_DENIED"
    );
  }

  public enterSharedDeviceParentMode(
    input: Parameters<HouseholdRepository["enterSharedDeviceParentMode"]>[0]
  ): Promise<SharedDeviceModeProjection> {
    return this.transitionSharedDeviceMode(input, "IH_SHARED_DEVICE_ENTER_PARENT", "PARENT_MODE");
  }

  public exitSharedDeviceParentMode(
    input: Parameters<HouseholdRepository["exitSharedDeviceParentMode"]>[0]
  ): Promise<SharedDeviceModeProjection> {
    return this.transitionSharedDeviceMode(input, "IH_SHARED_DEVICE_EXIT_PARENT", "ADULT_READY");
  }

  public disableSharedDeviceMode(
    input: Parameters<HouseholdRepository["disableSharedDeviceMode"]>[0]
  ): Promise<SharedDeviceModeProjection> {
    return this.transitionSharedDeviceMode(input, "IH_SHARED_DEVICE_DISABLE", "DISABLED");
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

  public createFamilyInvite(): Promise<FamilyInviteProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public getFamilyInvite(): Promise<FamilyInviteProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public acceptFamilyInvite(): Promise<FamilyMemberProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public declineFamilyInvite(): Promise<FamilyInviteProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public revokeFamilyInvite(): Promise<FamilyInviteProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public listFamilyMembers(): Promise<readonly FamilyMemberProjection[]> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public getFamilyDirectory(): Promise<FamilyDirectoryProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public updateFamilyMember(): Promise<FamilyMemberProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public revokeFamilyMember(): Promise<VersionedCommandResult> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public createChildProfile(): Promise<ChildProfileProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public getChildProfile(): Promise<ChildProfileProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public listChildProfiles(): Promise<readonly ChildProfileProjection[]> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public updateChildProfile(): Promise<ChildProfileProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public archiveChildProfile(): Promise<ChildProfileProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public getSharedDeviceMode(): Promise<SharedDeviceModeProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public enableSharedDeviceMode(): Promise<SharedDeviceModeProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public enterSharedDeviceParentMode(): Promise<SharedDeviceModeProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public exitSharedDeviceParentMode(): Promise<SharedDeviceModeProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public disableSharedDeviceMode(): Promise<SharedDeviceModeProjection> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }
}

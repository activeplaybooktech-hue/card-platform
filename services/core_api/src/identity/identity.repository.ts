import type {
  AccountPreferencesProjection,
  AdultAccountProjection,
  AdultSessionProjection,
  AuthChallengeAcknowledgement,
  AuthSessionResult,
  AuthenticatedAdult,
  AuthenticationMethod,
  DevicePlatform,
  DeviceProjection,
  DeviceTrustState,
  FamilySummary,
  IdentityPurpose,
  SecurityAlertProjection,
  StepUpIntentProjection,
  VersionedCommandResult
} from "@active-playbook/domain";
import { randomUUID } from "node:crypto";
import { Pool, type PoolClient } from "pg";
import { identityError, IdentityHttpError } from "./identity.errors.js";
import type {
  CommandMetadata,
  IdentityDigester,
  IdentityRepository,
  StoredChallenge
} from "./identity.ports.js";

interface IdempotencyInput {
  readonly actorId: string;
  readonly commandId: string;
  readonly targetResource: string;
  readonly command: CommandMetadata;
  readonly fingerprint: string;
  readonly now: Date;
}

interface IdempotencyState {
  readonly id: string;
  readonly replayed: boolean;
  readonly responseReference: string | null;
}

interface ProfileRow {
  readonly user_id: string;
  readonly display_name: string | null;
  readonly locale: string;
  readonly status: "ACTIVE" | "SUSPENDED" | "CLOSED";
  readonly authorization_version: string | number;
  readonly version: number;
}

interface ChallengeRow {
  readonly id: string;
  readonly purpose: IdentityPurpose;
  readonly method: AuthenticationMethod;
  readonly subject_digest: string;
  readonly secret_digest: string;
  readonly status: StoredChallenge["status"];
  readonly attempt_count: number;
  readonly max_attempts: number;
  readonly expires_at: Date;
  readonly account_user_id: string | null;
  readonly version: number;
}

interface SessionRow {
  readonly id: string;
  readonly user_id: string;
  readonly state: "ACTIVE" | "REVOKED" | "EXPIRED";
  readonly version: number;
  readonly authorization_version: string | number;
  readonly expires_at: Date;
}

interface AdultSessionRow extends SessionRow {
  readonly device_id: string | null;
  readonly issued_at: Date;
  readonly last_seen_at: Date | null;
}

interface DeviceRow {
  readonly id: string;
  readonly user_id: string;
  readonly installation_reference_digest: string;
  readonly display_name: string | null;
  readonly platform: DevicePlatform;
  readonly app_version: string;
  readonly trust_state: DeviceTrustState;
  readonly version: number;
  readonly authorization_version: string | number;
  readonly last_seen_at: Date | null;
  readonly revoked_at: Date | null;
  readonly created_at: Date;
}

interface FamilySummaryRow {
  readonly family_id: string;
  readonly display_name: string | null;
  readonly role: FamilySummary["role"];
  readonly version: number;
  readonly authorization_version: string | number;
}

interface SecurityAlertRow {
  readonly id: string;
  readonly alert_type: "NEW_DEVICE";
  readonly channel: "IN_APP";
  readonly device_id: string;
  readonly device_platform: DevicePlatform;
  readonly occurred_at: Date;
  readonly observed_at: Date;
  readonly seen_at: Date | null;
  readonly status: SecurityAlertProjection["status"];
  readonly version: number;
}

interface AccountPreferenceRow {
  readonly text_size: AccountPreferencesProjection["text_size"];
  readonly reduce_motion: boolean;
  readonly captions: boolean;
  readonly language: AccountPreferencesProjection["language"];
  readonly data_saver: boolean;
  readonly version: number;
}

const asNumber = (value: string | number): number => Number(value);

const requireConsistentRow = <Row>(row: Row | undefined): Row => {
  if (row === undefined) {
    throw identityError("AUDIT_WRITE_FAILED");
  }
  return row;
};

const aggregateId = (kind: string, id: string): string => `${kind}:${id}`.toUpperCase();

const toStoredChallenge = (row: ChallengeRow): StoredChallenge => ({
  id: row.id,
  purpose: row.purpose,
  method: row.method,
  subjectDigest: row.subject_digest,
  status: row.status,
  attemptCount: row.attempt_count,
  maxAttempts: row.max_attempts,
  expiresAt: row.expires_at,
  accountId: row.account_user_id,
  version: row.version
});

const toDeviceProjection = (row: DeviceRow): DeviceProjection => ({
  device_id: row.id,
  display_name: row.display_name,
  platform: row.platform,
  app_version: row.app_version,
  trust_state: row.trust_state,
  last_seen_at: row.last_seen_at?.toISOString() ?? null,
  version: row.version,
  authorization_version: asNumber(row.authorization_version)
});

const toSessionProjection = (row: AdultSessionRow, now: Date): AdultSessionProjection => ({
  session_id: row.id,
  device_id: row.device_id,
  state:
    row.state === "ACTIVE" && row.expires_at.getTime() <= now.getTime() ? "EXPIRED" : row.state,
  issued_at: row.issued_at.toISOString(),
  last_seen_at: row.last_seen_at?.toISOString() ?? null,
  expires_at: row.expires_at.toISOString(),
  authorization_version: asNumber(row.authorization_version),
  version: row.version
});

const toSecurityAlertProjection = (row: SecurityAlertRow): SecurityAlertProjection => ({
  alert_id: row.id,
  alert_type: row.alert_type,
  channel: row.channel,
  device_id: row.device_id,
  device_platform: row.device_platform,
  occurred_at: row.occurred_at.toISOString(),
  observed_at: row.observed_at.toISOString(),
  seen_at: row.seen_at?.toISOString() ?? null,
  status: row.status,
  access: "MANAGE",
  version: row.version
});

const toAccountPreferencesProjection = (
  row: AccountPreferenceRow
): AccountPreferencesProjection => ({
  text_size: row.text_size,
  reduce_motion: row.reduce_motion,
  captions: row.captions,
  language: row.language,
  data_saver: row.data_saver,
  access: "MANAGE",
  version: row.version
});

export class PostgresIdentityRepository implements IdentityRepository {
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
      const databaseError = error as { code?: string; message?: string };
      if (/DEVICE_LIMIT_REACHED/iu.test(databaseError.message ?? "")) {
        throw identityError("DEVICE_LIMIT_REACHED");
      }
      if (databaseError.code === "23505") {
        throw identityError("AUTH_ACCOUNT_CONFLICT");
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

  private async beginIdempotency(
    client: PoolClient,
    input: IdempotencyInput
  ): Promise<IdempotencyState> {
    const keyDigest = this.digester.digest(input.command.idempotencyKey);
    const expiresAt = new Date(input.now.getTime() + 24 * 60 * 60 * 1000);
    const inserted = await client.query<{ id: string }>(
      `insert into iam.idempotency_record (
         actor_id, command_id, target_resource, idempotency_key_digest,
         request_fingerprint, status, correlation_id, expires_at
       ) values ($1, $2, $3, $4, $5, 'IN_PROGRESS', $6, $7)
       on conflict (actor_id, command_id, target_resource, idempotency_key_digest) do nothing
       returning id`,
      [
        input.actorId,
        input.commandId,
        input.targetResource,
        keyDigest,
        input.fingerprint,
        input.command.correlationId,
        expiresAt
      ]
    );

    const state = await client.query<{
      id: string;
      request_fingerprint: string;
      status: "IN_PROGRESS" | "COMPLETED" | "FAILED";
      response_reference: string | null;
      expires_at: Date;
    }>(
      `select id, request_fingerprint, status, response_reference, expires_at
       from iam.idempotency_record
       where actor_id = $1 and command_id = $2 and target_resource = $3
         and idempotency_key_digest = $4
       for update`,
      [input.actorId, input.commandId, input.targetResource, keyDigest]
    );
    let row = state.rows[0];
    if (row === undefined) {
      throw identityError("AUDIT_WRITE_FAILED");
    }

    if (inserted.rowCount === 0 && row.expires_at.getTime() <= input.now.getTime()) {
      await client.query("delete from iam.idempotency_record where id = $1", [row.id]);
      const replacement = await client.query<{ id: string }>(
        `insert into iam.idempotency_record (
           actor_id, command_id, target_resource, idempotency_key_digest,
           request_fingerprint, status, correlation_id, expires_at
         ) values ($1, $2, $3, $4, $5, 'IN_PROGRESS', $6, $7)
         returning id`,
        [
          input.actorId,
          input.commandId,
          input.targetResource,
          keyDigest,
          input.fingerprint,
          input.command.correlationId,
          expiresAt
        ]
      );
      row = {
        id: requireConsistentRow(replacement.rows[0]).id,
        request_fingerprint: input.fingerprint,
        status: "IN_PROGRESS",
        response_reference: null,
        expires_at: expiresAt
      };
    }

    if (row.request_fingerprint !== input.fingerprint) {
      throw identityError("IDEMPOTENCY_KEY_REUSED");
    }
    if (inserted.rowCount === 0 && row.status !== "COMPLETED") {
      throw identityError("RATE_LIMITED", { retry_after_seconds: 1 });
    }
    return {
      id: row.id,
      replayed: inserted.rowCount === 0,
      responseReference: row.response_reference
    };
  }

  private async findCompletedIdempotency(
    client: PoolClient,
    input: IdempotencyInput
  ): Promise<IdempotencyState | undefined> {
    const keyDigest = this.digester.digest(input.command.idempotencyKey);
    const result = await client.query<{
      id: string;
      request_fingerprint: string;
      status: "IN_PROGRESS" | "COMPLETED" | "FAILED";
      response_reference: string | null;
      expires_at: Date;
    }>(
      `select id, request_fingerprint, status, response_reference, expires_at
       from iam.idempotency_record
       where actor_id = $1 and command_id = $2 and target_resource = $3
         and idempotency_key_digest = $4`,
      [input.actorId, input.commandId, input.targetResource, keyDigest]
    );
    const row = result.rows[0];
    if (row === undefined || row.expires_at.getTime() <= input.now.getTime()) {
      return undefined;
    }
    if (row.request_fingerprint !== input.fingerprint) {
      throw identityError("IDEMPOTENCY_KEY_REUSED");
    }
    if (row.status !== "COMPLETED") {
      throw identityError("RATE_LIMITED", { retry_after_seconds: 1 });
    }
    if (row.response_reference === null) {
      throw identityError("AUDIT_WRITE_FAILED");
    }
    return { id: row.id, replayed: true, responseReference: row.response_reference };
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
      readonly actorType: "USER" | "SERVICE";
      readonly actorId: string;
      readonly action: string;
      readonly resourceType: string;
      readonly resourceId: string;
      readonly correlationId: string;
      readonly idempotencyReference?: string;
      readonly metadata?: Readonly<Record<string, unknown>>;
    }
  ): Promise<void> {
    await client.query(
      `insert into audit.audit_log (
         actor_type, actor_id, action, resource_type, resource_id,
         correlation_id, metadata
       ) values ($1, $2, $3, $4, $5, $6, $7::jsonb)`,
      [
        input.actorType,
        input.actorId,
        input.action,
        input.resourceType,
        input.resourceId,
        input.correlationId,
        JSON.stringify({
          outcome: "SUCCESS",
          authorization_decision: "ALLOW",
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
        | "IdentityAccountChanged"
        | "AuthenticationFactorChanged"
        | "RecoveryChanged"
        | "DeviceTrustChanged"
        | "SessionRevoked"
        | "SecurityAlertChanged"
        | "AccountPreferencesChanged"
        | "SharedDeviceModeChanged";
      readonly aggregateId: string;
      readonly aggregateVersion: number;
      readonly actorId: string;
      readonly correlationId: string;
      readonly payload: Readonly<Record<string, unknown>>;
    }
  ): Promise<string> {
    const eventId = randomUUID();
    await client.query(
      `insert into audit.domain_event_outbox (
         id, event_type, event_version, aggregate_id, aggregate_version,
         actor, correlation_id, payload
       ) values ($1, $2, 1, $3, $4, $5::jsonb, $6, $7::jsonb)`,
      [
        eventId,
        input.eventType,
        input.aggregateId,
        input.aggregateVersion,
        JSON.stringify({ type: "USER", id: input.actorId }),
        input.correlationId,
        JSON.stringify(input.payload)
      ]
    );
    return eventId;
  }

  private async requireActiveActor(
    client: PoolClient,
    actor: AuthenticatedAdult,
    now: Date
  ): Promise<{ readonly profile: ProfileRow; readonly session: SessionRow }> {
    const result = await client.query<ProfileRow & SessionRow>(
      `select p.user_id, p.display_name, p.locale, p.status,
              p.authorization_version, p.version,
              s.id, s.user_id as session_user_id, s.state,
              s.version as session_version,
              s.authorization_version as session_authorization_version,
              s.expires_at
       from iam.profile p
       join iam.adult_session s on s.user_id = p.user_id
       where p.user_id = $1 and s.id = $2
       for update of p, s`,
      [actor.accountId, actor.sessionId]
    );
    const row = result.rows[0] as
      | (ProfileRow & {
          id: string;
          session_user_id: string;
          state: SessionRow["state"];
          session_version: number;
          session_authorization_version: string | number;
          expires_at: Date;
        })
      | undefined;
    if (
      row?.status !== "ACTIVE" ||
      row.state !== "ACTIVE" ||
      row.expires_at.getTime() <= now.getTime() ||
      actor.authorizationVersion !== asNumber(row.authorization_version) ||
      asNumber(row.session_authorization_version) !== asNumber(row.authorization_version)
    ) {
      throw identityError("SESSION_REVOKED");
    }
    return {
      profile: row,
      session: {
        id: row.id,
        user_id: row.session_user_id,
        state: row.state,
        version: row.session_version,
        authorization_version: row.session_authorization_version,
        expires_at: row.expires_at
      }
    };
  }

  public async authenticateSessionToken(
    input: Parameters<IdentityRepository["authenticateSessionToken"]>[0]
  ): Promise<AuthenticatedAdult> {
    return this.transaction(async (client) => {
      const result = await client.query<{
        user_id: string;
        session_id: string;
        issued_at: Date;
        expires_at: Date;
        state: SessionRow["state"];
        subject_digest: string | null;
        profile_status: ProfileRow["status"];
        profile_authorization_version: string | number;
        session_authorization_version: string | number;
      }>(
        `select s.user_id, s.id as session_id, s.issued_at, s.expires_at, s.state,
                s.subject_digest, p.status as profile_status,
                p.authorization_version as profile_authorization_version,
                s.authorization_version as session_authorization_version
         from iam.adult_session s
         join iam.profile p on p.user_id = s.user_id
         where s.session_reference_digest = $1`,
        [input.tokenDigest]
      );
      const row = result.rows[0];
      if (
        row?.profile_status !== "ACTIVE" ||
        row.state !== "ACTIVE" ||
        row.expires_at.getTime() <= input.now.getTime() ||
        asNumber(row.profile_authorization_version) !== asNumber(row.session_authorization_version)
      ) {
        throw identityError("AUTH_INVALID_CREDENTIALS");
      }
      return {
        accountId: row.user_id,
        sessionId: row.session_id,
        authenticatedAt: row.issued_at,
        authorizationVersion: asNumber(row.profile_authorization_version),
        ...(row.subject_digest === null ? {} : { subjectDigest: row.subject_digest })
      };
    });
  }

  public async getAdult(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<AdultAccountProjection> {
    void correlationId;
    return this.transaction(async (client) => {
      const { profile } = await this.requireActiveActor(client, actor, new Date());
      return {
        account_id: profile.user_id,
        display_name: profile.display_name,
        locale: profile.locale,
        status: profile.status,
        authorization_version: asNumber(profile.authorization_version),
        version: profile.version
      };
    });
  }

  public async listFamilies(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly FamilySummary[]> {
    void correlationId;
    return this.transaction(async (client) => {
      await this.requireActiveActor(client, actor, new Date());
      const result = await client.query<FamilySummaryRow>(
        `select f.id as family_id, f.display_name, fm.role, f.version,
                f.authorization_version
         from family.family_member fm
         join family.family f on f.id = fm.family_id
         where fm.user_id = $1 and fm.status = 'ACTIVE'
         order by fm.joined_at nulls last, fm.created_at, f.id
         limit 5`,
        [actor.accountId]
      );
      return result.rows.map((row) => ({
        family_id: row.family_id,
        display_name: row.display_name,
        role: row.role,
        version: row.version,
        authorization_version: asNumber(row.authorization_version)
      }));
    });
  }

  public async listDevices(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly DeviceProjection[]> {
    void correlationId;
    return this.transaction(async (client) => {
      await this.requireActiveActor(client, actor, new Date());
      const result = await client.query<DeviceRow>(
        `select id, user_id, installation_reference_digest, display_name, platform,
                app_version, trust_state, version, authorization_version,
                last_seen_at, revoked_at, created_at
         from iam.device_registration
         where user_id = $1
         order by created_at desc, id
         limit 50`,
        [actor.accountId]
      );
      return result.rows.map(toDeviceProjection);
    });
  }

  public async registerDevice(
    input: Parameters<IdentityRepository["registerDevice"]>[0]
  ): Promise<DeviceProjection> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_DEVICE_REGISTER",
        targetResource: input.actor.accountId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const replay = await client.query<DeviceRow>(
          `select id, user_id, installation_reference_digest, display_name, platform,
                  app_version, trust_state, version, authorization_version,
                  last_seen_at, revoked_at, created_at
           from iam.device_registration where id = $1 and user_id = $2`,
          [idempotency.responseReference, input.actor.accountId]
        );
        return toDeviceProjection(requireConsistentRow(replay.rows[0]));
      }

      const { profile, session } = await this.requireActiveActor(client, input.actor, input.now);
      const policy = requireConsistentRow(
        (
          await client.query<{
            policy_version: string;
            max_trusted_devices_per_account: number;
            max_trusted_devices_per_household: number;
          }>(
            `select policy_version, max_trusted_devices_per_account,
                    max_trusted_devices_per_household
             from iam.authorization_policy where is_active limit 1`
          )
        ).rows[0]
      );
      const existing = await client.query<DeviceRow>(
        `select id, user_id, installation_reference_digest, display_name, platform,
                app_version, trust_state, version, authorization_version,
                last_seen_at, revoked_at, created_at
         from iam.device_registration
         where user_id = $1 and installation_reference_digest = $2
         for update`,
        [profile.user_id, input.installationReferenceDigest]
      );
      let device = existing.rows[0];
      let created = false;
      if (device?.trust_state === "REVOKED") {
        throw identityError("DEVICE_ALREADY_REVOKED");
      }
      if (device === undefined) {
        const inserted = await client.query<DeviceRow>(
          `insert into iam.device_registration (
             user_id, installation_reference_digest, display_name, platform,
             app_version, integrity_state, trust_state, authorization_version,
             last_seen_at, created_at
           ) values ($1, $2, $3, $4, $5, 'UNKNOWN', 'UNTRUSTED', $6, $7, $7)
           returning id, user_id, installation_reference_digest, display_name, platform,
                     app_version, trust_state, version, authorization_version,
                     last_seen_at, revoked_at, created_at`,
          [
            profile.user_id,
            input.installationReferenceDigest,
            input.displayName,
            input.platform,
            input.appVersion,
            asNumber(profile.authorization_version),
            input.now
          ]
        );
        device = requireConsistentRow(inserted.rows[0]);
        created = true;
      }

      await client.query(
        `update iam.adult_session
         set device_id = $2, last_seen_at = $3, version = version + 1
         where id = $1 and device_id is distinct from $2`,
        [session.id, device.id, input.now]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_DEVICE_REGISTER",
        resourceType: "device_registration",
        resourceId: device.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          created,
          platform: input.platform,
          integrity_result_provided: input.integrityResultProvided,
          trust_state: device.trust_state,
          policy_version: policy.policy_version,
          max_trusted_devices_per_account: policy.max_trusted_devices_per_account,
          max_trusted_devices_per_household: policy.max_trusted_devices_per_household
        }
      });
      if (created) {
        await this.appendEvent(client, {
          eventType: "DeviceTrustChanged",
          aggregateId: aggregateId("DEVICE", device.id),
          aggregateVersion: device.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            device_id: device.id,
            state: device.trust_state,
            version: device.version,
            authorization_version: asNumber(device.authorization_version)
          }
        });
        const alert = requireConsistentRow(
          (
            await client.query<{ id: string; version: number }>(
              `insert into iam.security_alert (
                 user_id, alert_type, channel, device_id, occurred_at, observed_at
               ) values ($1, 'NEW_DEVICE', 'IN_APP', $2, $3, $3)
               returning id, version`,
              [profile.user_id, device.id, input.now]
            )
          ).rows[0]
        );
        await this.appendEvent(client, {
          eventType: "SecurityAlertChanged",
          aggregateId: aggregateId("SECURITY_ALERT", alert.id),
          aggregateVersion: alert.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            alert_id: alert.id,
            alert_type: "NEW_DEVICE",
            channel: "IN_APP",
            change_type: "CREATED",
            version: alert.version
          }
        });
      }
      await this.completeIdempotency(client, idempotency.id, 201, device.id, input.now);
      return toDeviceProjection(device);
    });
  }

  public async listSessions(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly AdultSessionProjection[]> {
    void correlationId;
    return this.transaction(async (client) => {
      const now = new Date();
      await this.requireActiveActor(client, actor, now);
      const result = await client.query<AdultSessionRow>(
        `select id, user_id, device_id, state, issued_at, last_seen_at, expires_at,
                version, authorization_version
         from iam.adult_session
         where user_id = $1
         order by issued_at desc, id
         limit 100`,
        [actor.accountId]
      );
      return result.rows.map((row) => toSessionProjection(row, now));
    });
  }

  public async getSecurityAlert(
    input: Parameters<IdentityRepository["getSecurityAlert"]>[0]
  ): Promise<SecurityAlertProjection> {
    return this.transaction(async (client) => {
      await this.requireActiveActor(client, input.actor, input.now);
      const result = await client.query<SecurityAlertRow>(
        `select a.id, a.alert_type, a.channel, a.device_id, d.platform as device_platform,
                a.occurred_at, a.observed_at, a.seen_at, a.status, a.version
         from iam.security_alert a
         join iam.device_registration d on d.id = a.device_id
         where a.id = $1 and a.user_id = $2`,
        [input.alertId, input.actor.accountId]
      );
      const row = result.rows[0];
      if (row === undefined) {
        throw identityError("RESOURCE_NOT_FOUND");
      }
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: input.actor.accountId,
        action: "IH_SECURITY_ALERT_READ",
        resourceType: "security_alert",
        resourceId: row.id,
        correlationId: input.correlationId
      });
      return toSecurityAlertProjection(row);
    });
  }

  public async acknowledgeSecurityAlert(
    input: Parameters<IdentityRepository["acknowledgeSecurityAlert"]>[0]
  ): Promise<SecurityAlertProjection> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_SECURITY_ALERT_ACKNOWLEDGE",
        targetResource: input.alertId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      await this.requireActiveActor(client, input.actor, input.now);
      if (idempotency.replayed) {
        const replay = await client.query<SecurityAlertRow>(
          `select a.id, a.alert_type, a.channel, a.device_id, d.platform as device_platform,
                  a.occurred_at, a.observed_at, a.seen_at, a.status, a.version
           from iam.security_alert a
           join iam.device_registration d on d.id = a.device_id
           where a.id = $1 and a.user_id = $2`,
          [idempotency.responseReference, input.actor.accountId]
        );
        return toSecurityAlertProjection(requireConsistentRow(replay.rows[0]));
      }

      const current = await client.query<SecurityAlertRow>(
        `select a.id, a.alert_type, a.channel, a.device_id, d.platform as device_platform,
                a.occurred_at, a.observed_at, a.seen_at, a.status, a.version
         from iam.security_alert a
         join iam.device_registration d on d.id = a.device_id
         where a.id = $1 and a.user_id = $2
         for update of a`,
        [input.alertId, input.actor.accountId]
      );
      const alert = current.rows[0];
      if (alert === undefined) {
        throw identityError("RESOURCE_NOT_FOUND");
      }
      if (alert.version !== input.expectedVersion) {
        throw identityError("STALE_RESOURCE_VERSION");
      }
      if (alert.status !== "UNREAD") {
        throw identityError("SECURITY_ALERT_ALREADY_ACKNOWLEDGED");
      }
      const updated = requireConsistentRow(
        (
          await client.query<SecurityAlertRow>(
            `update iam.security_alert a
             set status = 'ACKNOWLEDGED', seen_at = $2, version = version + 1
             from iam.device_registration d
             where a.id = $1 and d.id = a.device_id
             returning a.id, a.alert_type, a.channel, a.device_id,
                       d.platform as device_platform, a.occurred_at, a.observed_at,
                       a.seen_at, a.status, a.version`,
            [alert.id, input.now]
          )
        ).rows[0]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: input.actor.accountId,
        action: "IH_SECURITY_ALERT_ACKNOWLEDGE",
        resourceType: "security_alert",
        resourceId: updated.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id
      });
      await this.appendEvent(client, {
        eventType: "SecurityAlertChanged",
        aggregateId: aggregateId("SECURITY_ALERT", updated.id),
        aggregateVersion: updated.version,
        actorId: input.actor.accountId,
        correlationId: input.command.correlationId,
        payload: {
          alert_id: updated.id,
          alert_type: updated.alert_type,
          channel: updated.channel,
          change_type: "ACKNOWLEDGED",
          version: updated.version
        }
      });
      await this.completeIdempotency(client, idempotency.id, 200, updated.id, input.now);
      return toSecurityAlertProjection(updated);
    });
  }

  public async getAccountPreferences(
    input: Parameters<IdentityRepository["getAccountPreferences"]>[0]
  ): Promise<AccountPreferencesProjection> {
    return this.transaction(async (client) => {
      await this.requireActiveActor(client, input.actor, input.now);
      await client.query(
        `insert into iam.account_preference (user_id)
         values ($1)
         on conflict (user_id) do nothing`,
        [input.actor.accountId]
      );
      const row = requireConsistentRow(
        (
          await client.query<AccountPreferenceRow>(
            `select text_size, reduce_motion, captions, language, data_saver, version
             from iam.account_preference
             where user_id = $1`,
            [input.actor.accountId]
          )
        ).rows[0]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: input.actor.accountId,
        action: "IH_ACCOUNT_PREFERENCES_READ",
        resourceType: "account_preference",
        resourceId: input.actor.accountId,
        correlationId: input.correlationId
      });
      return toAccountPreferencesProjection(row);
    });
  }

  public async saveAccountPreferences(
    input: Parameters<IdentityRepository["saveAccountPreferences"]>[0]
  ): Promise<AccountPreferencesProjection> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_ACCOUNT_PREFERENCES_SAVE",
        targetResource: input.actor.accountId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      await this.requireActiveActor(client, input.actor, input.now);
      await client.query(
        `insert into iam.account_preference (user_id)
         values ($1)
         on conflict (user_id) do nothing`,
        [input.actor.accountId]
      );
      if (idempotency.replayed) {
        const replay = await client.query<AccountPreferenceRow>(
          `select text_size, reduce_motion, captions, language, data_saver, version
           from iam.account_preference where user_id = $1`,
          [input.actor.accountId]
        );
        return toAccountPreferencesProjection(requireConsistentRow(replay.rows[0]));
      }
      const before = requireConsistentRow(
        (
          await client.query<AccountPreferenceRow>(
            `select text_size, reduce_motion, captions, language, data_saver, version
             from iam.account_preference
             where user_id = $1
             for update`,
            [input.actor.accountId]
          )
        ).rows[0]
      );
      if (before.version !== input.expectedVersion) {
        throw identityError("STALE_RESOURCE_VERSION");
      }
      const changedFields = [
        ...(before.text_size === input.textSize ? [] : ["TEXT_SIZE"]),
        ...(before.reduce_motion === input.reduceMotion ? [] : ["REDUCE_MOTION"]),
        ...(before.captions === input.captions ? [] : ["CAPTIONS"]),
        ...(before.language === input.language ? [] : ["LANGUAGE"]),
        ...(before.data_saver === input.dataSaver ? [] : ["DATA_SAVER"])
      ];
      const updated = requireConsistentRow(
        (
          await client.query<AccountPreferenceRow>(
            `update iam.account_preference
             set text_size = $2, reduce_motion = $3, captions = $4,
                 language = $5, data_saver = $6, version = version + 1,
                 updated_at = $7
             where user_id = $1
             returning text_size, reduce_motion, captions, language, data_saver, version`,
            [
              input.actor.accountId,
              input.textSize,
              input.reduceMotion,
              input.captions,
              input.language,
              input.dataSaver,
              input.now
            ]
          )
        ).rows[0]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: input.actor.accountId,
        action: "IH_ACCOUNT_PREFERENCES_SAVE",
        resourceType: "account_preference",
        resourceId: input.actor.accountId,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: { changed_fields: changedFields }
      });
      await this.appendEvent(client, {
        eventType: "AccountPreferencesChanged",
        aggregateId: aggregateId("ACCOUNT_PREFERENCES", input.actor.accountId),
        aggregateVersion: updated.version,
        actorId: input.actor.accountId,
        correlationId: input.command.correlationId,
        payload: {
          account_id: input.actor.accountId,
          changed_fields: changedFields,
          version: updated.version
        }
      });
      await this.completeIdempotency(client, idempotency.id, 200, input.actor.accountId, input.now);
      return toAccountPreferencesProjection(updated);
    });
  }

  public async replayChallengeRequest(
    input: Parameters<IdentityRepository["replayChallengeRequest"]>[0]
  ): Promise<AuthChallengeAcknowledgement | undefined> {
    return this.transaction(async (client) => {
      const idempotency = await this.findCompletedIdempotency(client, {
        actorId: `public:${input.subjectDigest}`,
        commandId: "IH_AUTH_CHALLENGE_REQUEST",
        targetResource: `${input.purpose}:${input.subjectDigest}`,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency === undefined) {
        return undefined;
      }
      const replay = await client.query<{ id: string; expires_at: Date }>(
        "select id, expires_at from iam.auth_challenge where id = $1",
        [idempotency.responseReference]
      );
      const row = requireConsistentRow(replay.rows[0]);
      return { challenge_id: row.id, expires_at: row.expires_at.toISOString(), accepted: true };
    });
  }

  public async storeChallenge(input: {
    readonly challengeId: string;
    readonly purpose: IdentityPurpose;
    readonly method: AuthenticationMethod;
    readonly subjectDigest: string;
    readonly providerReferenceDigest: string;
    readonly expiresAt: Date;
    readonly maxAttempts: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthChallengeAcknowledgement> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: `public:${input.subjectDigest}`,
        commandId: "IH_AUTH_CHALLENGE_REQUEST",
        targetResource: `${input.purpose}:${input.subjectDigest}`,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed && idempotency.responseReference !== null) {
        const replay = await client.query<{ id: string; expires_at: Date }>(
          "select id, expires_at from iam.auth_challenge where id = $1",
          [idempotency.responseReference]
        );
        const row = replay.rows[0];
        if (row !== undefined) {
          return { challenge_id: row.id, expires_at: row.expires_at.toISOString(), accepted: true };
        }
      }

      await client.query(
        `insert into iam.auth_challenge (
           id, purpose, method, subject_digest, secret_digest, max_attempts,
           expires_at, correlation_id, created_at
         ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
        [
          input.challengeId,
          input.purpose,
          input.method,
          input.subjectDigest,
          input.providerReferenceDigest,
          input.maxAttempts,
          input.expiresAt,
          input.command.correlationId,
          input.now
        ]
      );
      await this.appendAudit(client, {
        actorType: "SERVICE",
        actorId: `public:${input.subjectDigest}`,
        action: "IH_AUTH_CHALLENGE_REQUEST",
        resourceType: "auth_challenge",
        resourceId: input.challengeId,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: { purpose: input.purpose, method: input.method }
      });
      await this.completeIdempotency(client, idempotency.id, 202, input.challengeId, input.now);
      return {
        challenge_id: input.challengeId,
        expires_at: input.expiresAt.toISOString(),
        accepted: true
      };
    });
  }

  public async getChallenge(challengeId: string): Promise<StoredChallenge | undefined> {
    return this.transaction(async (client) => {
      const result = await client.query<ChallengeRow>(
        `select id, purpose, method, subject_digest, secret_digest, status,
                attempt_count, max_attempts, expires_at, account_user_id, version
         from iam.auth_challenge where id = $1`,
        [challengeId]
      );
      const row = result.rows[0];
      return row === undefined ? undefined : toStoredChallenge(row);
    });
  }

  public async replayChallengeVerification(
    input: Parameters<IdentityRepository["replayChallengeVerification"]>[0]
  ): Promise<AuthSessionResult | undefined> {
    return this.transaction(async (client) => {
      const idempotency = await this.findCompletedIdempotency(client, {
        actorId: `public:${input.challenge.subjectDigest}`,
        commandId: "IH_AUTH_CHALLENGE_VERIFY",
        targetResource: input.challenge.id,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency === undefined) {
        return undefined;
      }
      const replayToken = `ap_${this.digester.digest(
        `session:${input.challenge.id}:${input.command.idempotencyKey}`
      )}`;
      const session = await client.query<SessionRow>(
        `select id, user_id, state, version, authorization_version, expires_at
         from iam.adult_session where id = $1`,
        [idempotency.responseReference]
      );
      const replayedSession = session.rows[0];
      if (replayedSession !== undefined) {
        return {
          account_id: replayedSession.user_id,
          session_id: replayedSession.id,
          authorization_version: asNumber(replayedSession.authorization_version),
          ...(input.challenge.purpose === "STEP_UP"
            ? {}
            : {
                access_token: replayToken,
                expires_at: replayedSession.expires_at.toISOString()
              })
        };
      }
      const recovery = await client.query<ChallengeRow>(
        `select id, purpose, method, subject_digest, secret_digest, status,
                attempt_count, max_attempts, expires_at, account_user_id, version
         from iam.auth_challenge where id = $1`,
        [idempotency.responseReference]
      );
      const recoveryRow = recovery.rows[0];
      if (recoveryRow?.account_user_id == null) {
        throw identityError("AUDIT_WRITE_FAILED");
      }
      const profile = await client.query<ProfileRow>(
        `select user_id, display_name, locale, status, authorization_version, version
         from iam.profile where user_id = $1`,
        [recoveryRow.account_user_id]
      );
      return {
        account_id: recoveryRow.account_user_id,
        session_id: recoveryRow.id,
        authorization_version: asNumber(requireConsistentRow(profile.rows[0]).authorization_version)
      };
    });
  }

  public async recordChallengeFailure(input: {
    readonly challengeId: string;
    readonly expectedVersion: number;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<void> {
    await this.transaction(async (client) => {
      const result = await client.query<ChallengeRow>(
        `select id, purpose, method, subject_digest, secret_digest, status,
                attempt_count, max_attempts, expires_at, account_user_id, version
         from iam.auth_challenge where id = $1 for update`,
        [input.challengeId]
      );
      const row = result.rows[0];
      if (row?.version !== input.expectedVersion) {
        throw identityError("AUTH_INVALID_CREDENTIALS");
      }
      const nextAttempts = row.attempt_count + 1;
      const nextStatus =
        row.expires_at.getTime() <= input.now.getTime()
          ? "EXPIRED"
          : nextAttempts >= row.max_attempts
            ? "REJECTED"
            : row.status;
      await client.query(
        `update iam.auth_challenge
         set attempt_count = $2, status = $3, version = version + 1
         where id = $1`,
        [input.challengeId, nextAttempts, nextStatus]
      );
      await client.query(
        `insert into audit.audit_log (
           actor_type, actor_id, action, resource_type, resource_id,
           correlation_id, metadata
         ) values ('SERVICE', $1, 'IH_AUTH_CHALLENGE_VERIFY', 'auth_challenge', $2, $3, $4::jsonb)`,
        [
          `public:${row.subject_digest}`,
          row.id,
          input.correlationId,
          JSON.stringify({ outcome: "DENIED", reason_code: "AUTH_INVALID_CREDENTIALS" })
        ]
      );
    });
  }

  public async completeChallenge(input: {
    readonly challenge: StoredChallenge;
    readonly accountId: string;
    readonly factorReference?: string;
    readonly providerSessionId?: string;
    readonly authenticatedAt: Date;
    readonly sessionExpiresAt: Date;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthSessionResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: `public:${input.challenge.subjectDigest}`,
        commandId: "IH_AUTH_CHALLENGE_VERIFY",
        targetResource: input.challenge.id,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed && idempotency.responseReference !== null) {
        const replayToken = `ap_${this.digester.digest(
          `session:${input.challenge.id}:${input.command.idempotencyKey}`
        )}`;
        const session = await client.query<SessionRow>(
          `select id, user_id, state, version, authorization_version, expires_at
           from iam.adult_session where id = $1`,
          [idempotency.responseReference]
        );
        const replayedSession = session.rows[0];
        if (replayedSession !== undefined) {
          return {
            account_id: replayedSession.user_id,
            session_id: replayedSession.id,
            authorization_version: asNumber(replayedSession.authorization_version),
            ...(input.challenge.purpose === "STEP_UP"
              ? {}
              : {
                  access_token: replayToken,
                  expires_at: replayedSession.expires_at.toISOString()
                })
          };
        }
        const recovery = await client.query<ChallengeRow>(
          `select id, purpose, method, subject_digest, secret_digest, status,
                  attempt_count, max_attempts, expires_at, account_user_id, version
           from iam.auth_challenge where id = $1`,
          [idempotency.responseReference]
        );
        const recoveryRow = recovery.rows[0];
        if (recoveryRow?.account_user_id !== null && recoveryRow?.account_user_id !== undefined) {
          const profile = await client.query<ProfileRow>(
            `select user_id, display_name, locale, status, authorization_version, version
             from iam.profile where user_id = $1`,
            [recoveryRow.account_user_id]
          );
          return {
            account_id: recoveryRow.account_user_id,
            session_id: recoveryRow.id,
            authorization_version: asNumber(
              requireConsistentRow(profile.rows[0]).authorization_version
            )
          };
        }
      }

      const challengeResult = await client.query<ChallengeRow>(
        `select id, purpose, method, subject_digest, secret_digest, status,
                attempt_count, max_attempts, expires_at, account_user_id, version
         from iam.auth_challenge where id = $1 for update`,
        [input.challenge.id]
      );
      const challenge = challengeResult.rows[0];
      if (challenge?.version !== input.challenge.version) {
        throw identityError("AUTH_OTP_REPLAYED");
      }
      if (challenge.expires_at.getTime() <= input.now.getTime() || challenge.status === "EXPIRED") {
        throw identityError("AUTH_OTP_EXPIRED");
      }
      if (challenge.status !== "PENDING") {
        throw identityError("AUTH_OTP_REPLAYED");
      }
      if (challenge.purpose === "STEP_UP" && challenge.account_user_id !== input.accountId) {
        throw identityError("AUTH_INVALID_CREDENTIALS");
      }

      let profileResult = await client.query<ProfileRow>(
        `select user_id, display_name, locale, status, authorization_version, version
         from iam.profile where user_id = $1 for update`,
        [input.accountId]
      );
      let createdAccount = false;
      if (profileResult.rows[0] === undefined && challenge.purpose === "REGISTER") {
        profileResult = await client.query<ProfileRow>(
          `insert into iam.profile (user_id)
           values ($1)
           returning user_id, display_name, locale, status, authorization_version, version`,
          [input.accountId]
        );
        createdAccount = true;
      }
      const profile = profileResult.rows[0];
      if (profile === undefined) {
        throw identityError("AUTH_INVALID_CREDENTIALS");
      }
      if (profile.status !== "ACTIVE") {
        throw identityError("AUTH_ACCOUNT_SUSPENDED");
      }

      if (challenge.purpose === "RECOVERY") {
        await client.query(
          `update iam.auth_challenge
           set status = 'VERIFIED', verified_at = $2, account_user_id = $3,
               version = version + 1
           where id = $1`,
          [challenge.id, input.authenticatedAt, profile.user_id]
        );
        await this.appendAudit(client, {
          actorType: "USER",
          actorId: profile.user_id,
          action: "IH_AUTH_CHALLENGE_VERIFY",
          resourceType: "recovery",
          resourceId: challenge.id,
          correlationId: input.command.correlationId,
          idempotencyReference: idempotency.id,
          metadata: { purpose: "RECOVERY" }
        });
        await this.appendEvent(client, {
          eventType: "RecoveryChanged",
          aggregateId: aggregateId("RECOVERY", challenge.id),
          aggregateVersion: challenge.version + 1,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            recovery_id: challenge.id,
            state: "VERIFIED",
            authorization_version: asNumber(profile.authorization_version)
          }
        });
        await this.completeIdempotency(client, idempotency.id, 200, challenge.id, input.now);
        return {
          account_id: profile.user_id,
          session_id: challenge.id,
          authorization_version: asNumber(profile.authorization_version)
        };
      }

      if (challenge.purpose === "STEP_UP") {
        if (input.providerSessionId === undefined) {
          throw identityError("AUTH_INVALID_CREDENTIALS");
        }
        const session = await client.query<SessionRow>(
          `select id, user_id, state, version, authorization_version, expires_at
           from iam.adult_session
           where id = $1 and user_id = $2 and state = 'ACTIVE' and expires_at > $3
           for update`,
          [input.providerSessionId, profile.user_id, input.now]
        );
        const activeSession = session.rows[0];
        if (activeSession === undefined) {
          throw identityError("SESSION_REVOKED");
        }
        await client.query(
          `update iam.auth_challenge
           set status = 'VERIFIED', verified_at = $2,
               account_user_id = $3, version = version + 1
           where id = $1`,
          [challenge.id, input.authenticatedAt, profile.user_id]
        );
        await this.appendAudit(client, {
          actorType: "USER",
          actorId: profile.user_id,
          action: "IH_AUTH_CHALLENGE_VERIFY",
          resourceType: "step_up_intent",
          resourceId: challenge.id,
          correlationId: input.command.correlationId,
          idempotencyReference: idempotency.id,
          metadata: { purpose: "STEP_UP" }
        });
        await this.completeIdempotency(client, idempotency.id, 200, activeSession.id, input.now);
        return {
          account_id: profile.user_id,
          session_id: activeSession.id,
          authorization_version: asNumber(profile.authorization_version)
        };
      }

      const sessionId = randomUUID();
      const accessToken = `ap_${this.digester.digest(
        `session:${challenge.id}:${input.command.idempotencyKey}`
      )}`;
      await client.query(
        `insert into iam.adult_session (
           id, user_id, session_reference_digest, issued_at, expires_at,
           authorization_version, subject_digest
         ) values ($1, $2, $3, $4, $5, $6, $7)`,
        [
          sessionId,
          profile.user_id,
          this.digester.digest(accessToken),
          input.authenticatedAt,
          input.sessionExpiresAt,
          profile.authorization_version,
          challenge.subject_digest
        ]
      );
      await client.query(
        `update iam.auth_challenge
         set status = 'CONSUMED', verified_at = $2, consumed_at = $2,
             account_user_id = $3, version = version + 1
         where id = $1`,
        [challenge.id, input.authenticatedAt, profile.user_id]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_AUTH_CHALLENGE_VERIFY",
        resourceType: "adult_session",
        resourceId: sessionId,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: { purpose: challenge.purpose, method: challenge.method }
      });
      if (createdAccount) {
        await this.appendEvent(client, {
          eventType: "IdentityAccountChanged",
          aggregateId: aggregateId("ACCOUNT", profile.user_id),
          aggregateVersion: profile.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            change_type: "CREATED",
            account_status: profile.status,
            authorization_version: asNumber(profile.authorization_version)
          }
        });
        await this.appendEvent(client, {
          eventType: "AuthenticationFactorChanged",
          aggregateId: aggregateId("ACCOUNT", profile.user_id),
          aggregateVersion: profile.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            change_type: "ENROLLED",
            factor_type: challenge.method,
            ...(input.factorReference === undefined
              ? {}
              : { factor_reference: input.factorReference }),
            authorization_version: asNumber(profile.authorization_version)
          }
        });
      }
      await this.completeIdempotency(client, idempotency.id, 200, sessionId, input.now);
      return {
        account_id: profile.user_id,
        session_id: sessionId,
        authorization_version: asNumber(profile.authorization_version),
        access_token: accessToken,
        expires_at: input.sessionExpiresAt.toISOString()
      };
    });
  }

  public async createStepUpIntent(
    input: Parameters<IdentityRepository["createStepUpIntent"]>[0]
  ): Promise<StepUpIntentProjection> {
    return this.transaction(async (client) => {
      await this.requireActiveActor(client, input.actor, input.now);
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_AUTH_STEP_UP_CREATE",
        targetResource: input.purpose,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed && idempotency.responseReference !== null) {
        const replay = await client.query<ChallengeRow>(
          `select id, purpose, method, subject_digest, secret_digest, status,
                  attempt_count, max_attempts, expires_at, account_user_id, version
           from iam.auth_challenge where id = $1`,
          [idempotency.responseReference]
        );
        const row = replay.rows[0];
        if (row !== undefined) {
          return {
            step_up_intent_id: row.id,
            purpose: input.purpose,
            expires_at: row.expires_at.toISOString(),
            methods: input.methods
          };
        }
      }
      await client.query(
        `insert into iam.auth_challenge (
           id, purpose, method, subject_digest, secret_digest, max_attempts,
           expires_at, account_user_id, correlation_id, created_at
         ) values ($1, 'STEP_UP', $2, $3, $4, 5, $5, $6, $7, $8)`,
        [
          input.intentId,
          input.method,
          input.returnIntentDigest,
          input.actionDigest,
          input.expiresAt,
          input.actor.accountId,
          input.command.correlationId,
          input.now
        ]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: input.actor.accountId,
        action: "IH_AUTH_STEP_UP_CREATE",
        resourceType: "step_up_intent",
        resourceId: input.intentId,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: { purpose: input.purpose }
      });
      await this.completeIdempotency(client, idempotency.id, 201, input.intentId, input.now);
      return {
        step_up_intent_id: input.intentId,
        purpose: input.purpose,
        expires_at: input.expiresAt.toISOString(),
        methods: input.methods
      };
    });
  }

  private async requireUnusedStepUp(
    client: PoolClient,
    input: {
      readonly intentId: string;
      readonly accountId: string;
      readonly actionDigest: string;
      readonly now: Date;
    }
  ): Promise<void> {
    const result = await client.query<ChallengeRow>(
      `select id, purpose, method, subject_digest, secret_digest, status,
              attempt_count, max_attempts, expires_at, account_user_id, version
       from iam.auth_challenge where id = $1 for update`,
      [input.intentId]
    );
    const row = result.rows[0];
    if (
      row?.purpose !== "STEP_UP" ||
      row.status !== "VERIFIED" ||
      row.account_user_id !== input.accountId ||
      row.secret_digest !== input.actionDigest ||
      row.expires_at.getTime() <= input.now.getTime()
    ) {
      throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
    }
    const consumed = await client.query(
      `update iam.auth_challenge
       set status = 'CONSUMED', consumed_at = $2, version = version + 1
       where id = $1 and status = 'VERIFIED'`,
      [input.intentId, input.now]
    );
    if (consumed.rowCount !== 1) {
      throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
    }
  }

  public async addAuthenticationFactor(
    input: Parameters<IdentityRepository["addAuthenticationFactor"]>[0]
  ): Promise<VersionedCommandResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_IDENTITY_FACTOR_CHANGE",
        targetResource: input.actor.accountId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const profile = await client.query<ProfileRow>(
          `select user_id, display_name, locale, status, authorization_version, version
           from iam.profile where user_id = $1`,
          [input.actor.accountId]
        );
        const row = requireConsistentRow(profile.rows[0]);
        return {
          resource_id: row.user_id,
          version: row.version,
          authorization_version: asNumber(row.authorization_version)
        };
      }
      await this.requireActiveActor(client, input.actor, input.now);
      await this.requireUnusedStepUp(client, {
        intentId: input.stepUpIntentId,
        accountId: input.actor.accountId,
        actionDigest: input.actionDigest,
        now: input.now
      });
      const profile = await client.query<ProfileRow>(
        `select user_id, display_name, locale, status, authorization_version, version
         from iam.profile where user_id = $1 for update`,
        [input.actor.accountId]
      );
      const current = profile.rows[0];
      if (current?.version !== input.expectedVersion) {
        throw identityError("STALE_RESOURCE_VERSION", {
          current_version: current?.version
        });
      }
      const nextVersion = current.version + 1;
      const nextAuthorizationVersion = asNumber(current.authorization_version) + 1;
      await client.query(
        `update iam.profile
         set version = $2, authorization_version = $3, updated_at = $4
         where user_id = $1`,
        [current.user_id, nextVersion, nextAuthorizationVersion, input.now]
      );
      await client.query(
        `update iam.adult_session
         set authorization_version = $2, version = version + 1
         where id = $1 and state = 'ACTIVE'`,
        [input.actor.sessionId, nextAuthorizationVersion]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: current.user_id,
        action: "IH_IDENTITY_FACTOR_CHANGE",
        resourceType: "adult_identity",
        resourceId: current.user_id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          step_up_intent_id: input.stepUpIntentId,
          factor_type: input.factorType,
          before_version: current.version,
          after_version: nextVersion
        }
      });
      await this.appendEvent(client, {
        eventType: "AuthenticationFactorChanged",
        aggregateId: aggregateId("ACCOUNT", current.user_id),
        aggregateVersion: nextVersion,
        actorId: current.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: current.user_id,
          change_type: "ENROLLED",
          factor_type: input.factorType,
          factor_reference: input.factorReference,
          authorization_version: nextAuthorizationVersion
        }
      });
      await this.completeIdempotency(client, idempotency.id, 201, current.user_id, input.now);
      return {
        resource_id: current.user_id,
        version: nextVersion,
        authorization_version: nextAuthorizationVersion
      };
    });
  }

  public async completeRecovery(
    input: Parameters<IdentityRepository["completeRecovery"]>[0]
  ): Promise<AuthSessionResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: `recovery:${input.recoveryId}`,
        commandId: "IH_IDENTITY_RECOVERY_COMPLETE",
        targetResource: input.recoveryId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed && idempotency.responseReference !== null) {
        const replayToken = `ap_${this.digester.digest(
          `recovery-session:${input.recoveryId}:${input.command.idempotencyKey}`
        )}`;
        const replay = await client.query<SessionRow>(
          `select id, user_id, state, version, authorization_version, expires_at
           from iam.adult_session where id = $1`,
          [idempotency.responseReference]
        );
        const row = requireConsistentRow(replay.rows[0]);
        return {
          account_id: row.user_id,
          session_id: row.id,
          authorization_version: asNumber(row.authorization_version),
          access_token: replayToken,
          expires_at: row.expires_at.toISOString()
        };
      }
      if (input.verificationReference !== input.recoveryId) {
        throw identityError("AUTH_RECOVERY_CONFLICT");
      }
      const recovery = await client.query<ChallengeRow>(
        `select id, purpose, method, subject_digest, secret_digest, status,
                attempt_count, max_attempts, expires_at, account_user_id, version
         from iam.auth_challenge where id = $1 for update`,
        [input.recoveryId]
      );
      const challenge = recovery.rows[0];
      if (
        challenge?.purpose !== "RECOVERY" ||
        challenge.status !== "VERIFIED" ||
        challenge.account_user_id === null ||
        challenge.expires_at.getTime() <= input.now.getTime()
      ) {
        throw identityError("AUTH_RECOVERY_CONFLICT");
      }
      const profileResult = await client.query<ProfileRow>(
        `select user_id, display_name, locale, status, authorization_version, version
         from iam.profile where user_id = $1 for update`,
        [challenge.account_user_id]
      );
      const profile = profileResult.rows[0];
      if (profile?.version !== input.expectedVersion) {
        throw identityError("AUTH_RECOVERY_CONFLICT", {
          current_version: profile?.version
        });
      }
      const nextVersion = profile.version + 1;
      const nextAuthorizationVersion = asNumber(profile.authorization_version) + 1;
      const revoked = await client.query<{ id: string; version: number }>(
        `update iam.adult_session
         set state = 'REVOKED', revoked_at = $2, version = version + 1
         where user_id = $1 and state = 'ACTIVE'
         returning id, version`,
        [profile.user_id, input.now]
      );
      await client.query(
        `update iam.profile
         set version = $2, authorization_version = $3, updated_at = $4
         where user_id = $1`,
        [profile.user_id, nextVersion, nextAuthorizationVersion, input.now]
      );
      const sessionId = randomUUID();
      const accessToken = `ap_${this.digester.digest(
        `recovery-session:${challenge.id}:${input.command.idempotencyKey}`
      )}`;
      await client.query(
        `insert into iam.adult_session (
           id, user_id, session_reference_digest, issued_at, expires_at,
           authorization_version, subject_digest
         ) values ($1, $2, $3, $4, $5, $6, $7)`,
        [
          sessionId,
          profile.user_id,
          this.digester.digest(accessToken),
          input.now,
          input.sessionExpiresAt,
          nextAuthorizationVersion,
          challenge.subject_digest
        ]
      );
      await client.query(
        `update iam.auth_challenge
         set status = 'CONSUMED', consumed_at = $2, version = version + 1
         where id = $1`,
        [challenge.id, input.now]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_IDENTITY_RECOVERY_COMPLETE",
        resourceType: "recovery",
        resourceId: challenge.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          before_version: profile.version,
          after_version: nextVersion,
          revoked_session_count: revoked.rowCount
        }
      });
      await this.appendEvent(client, {
        eventType: "RecoveryChanged",
        aggregateId: aggregateId("RECOVERY", challenge.id),
        aggregateVersion: challenge.version + 1,
        actorId: profile.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: profile.user_id,
          recovery_id: challenge.id,
          state: "RECOVERED",
          authorization_version: nextAuthorizationVersion
        }
      });
      await this.appendEvent(client, {
        eventType: "AuthenticationFactorChanged",
        aggregateId: aggregateId("ACCOUNT", profile.user_id),
        aggregateVersion: nextVersion,
        actorId: profile.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: profile.user_id,
          change_type: "ROTATED",
          factor_type: challenge.method,
          factor_reference: input.factorReference,
          authorization_version: nextAuthorizationVersion
        }
      });
      for (const session of revoked.rows) {
        await this.appendEvent(client, {
          eventType: "SessionRevoked",
          aggregateId: aggregateId("SESSION", session.id),
          aggregateVersion: session.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            session_id: session.id,
            authorization_version: nextAuthorizationVersion,
            reason_code: "RECOVERY_ROTATION"
          }
        });
      }
      await this.completeIdempotency(client, idempotency.id, 200, sessionId, input.now);
      return {
        account_id: profile.user_id,
        session_id: sessionId,
        authorization_version: nextAuthorizationVersion,
        access_token: accessToken,
        expires_at: input.sessionExpiresAt.toISOString()
      };
    });
  }

  public async revokeDevice(
    input: Parameters<IdentityRepository["revokeDevice"]>[0]
  ): Promise<VersionedCommandResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_DEVICE_REVOKE",
        targetResource: input.deviceId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const replay = await client.query<DeviceRow>(
          `select id, user_id, installation_reference_digest, display_name, platform,
                  app_version, trust_state, version, authorization_version,
                  last_seen_at, revoked_at, created_at
           from iam.device_registration where id = $1 and user_id = $2`,
          [input.deviceId, input.actor.accountId]
        );
        const row = requireConsistentRow(replay.rows[0]);
        return {
          resource_id: row.id,
          version: row.version,
          authorization_version: asNumber(row.authorization_version)
        };
      }

      const { profile } = await this.requireActiveActor(client, input.actor, input.now);
      const selected = await client.query<DeviceRow>(
        `select id, user_id, installation_reference_digest, display_name, platform,
                app_version, trust_state, version, authorization_version,
                last_seen_at, revoked_at, created_at
         from iam.device_registration where id = $1 and user_id = $2 for update`,
        [input.deviceId, profile.user_id]
      );
      const device = selected.rows[0];
      if (device === undefined) {
        throw identityError("SERVICE_PERMISSION_DENIED");
      }
      if (device.trust_state === "REVOKED") {
        throw identityError("DEVICE_ALREADY_REVOKED");
      }
      if (asNumber(device.authorization_version) !== input.expectedAuthorizationVersion) {
        throw identityError("STALE_RESOURCE_VERSION", {
          current_version: asNumber(device.authorization_version)
        });
      }
      if (input.stepUpIntentId !== undefined) {
        await this.requireUnusedStepUp(client, {
          intentId: input.stepUpIntentId,
          accountId: profile.user_id,
          actionDigest: input.actionDigest,
          now: input.now
        });
      }

      const nextVersion = device.version + 1;
      const nextAuthorizationVersion = asNumber(device.authorization_version) + 1;
      await client.query(
        `update iam.device_registration
         set trust_state = 'REVOKED', revoked_at = $2, version = $3,
             authorization_version = $4
         where id = $1`,
        [device.id, input.now, nextVersion, nextAuthorizationVersion]
      );
      const revokedSessions = await client.query<{
        id: string;
        device_id: string | null;
        version: number;
        authorization_version: string | number;
      }>(
        `update iam.adult_session
         set state = 'REVOKED', revoked_at = $2, version = version + 1,
             authorization_version = authorization_version + 1
         where device_id = $1 and user_id = $3 and state = 'ACTIVE'
         returning id, device_id, version, authorization_version`,
        [device.id, input.now, profile.user_id]
      );
      const revokedSharedModes = await client.query<{
        mode_id: string;
        family_id: string;
        device_id: string;
        from_state: "ADULT_READY" | "PARENT_MODE" | "DISABLED";
        state: "REVOKED";
        version: number;
        authorization_version: string | number;
      }>(
        `with current_mode as (
           select id, state
           from iam.shared_device_mode
           where device_id = $1 and state <> 'REVOKED'
           for update
         )
         update iam.shared_device_mode as mode
         set state = 'REVOKED',
             active_adult_user_id = null,
             parent_mode_expires_at = null,
             offline_authorization_digest = null,
             offline_authorization_expires_at = null,
             version = mode.version + 1,
             authorization_version = mode.authorization_version + 1,
             updated_at = $2
         from current_mode
         where mode.id = current_mode.id
         returning mode.id as mode_id, mode.family_id, mode.device_id,
                   current_mode.state as from_state, mode.state,
                   mode.version, mode.authorization_version`,
        [device.id, input.now]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_DEVICE_REVOKE",
        resourceType: "device_registration",
        resourceId: device.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          ...(input.stepUpIntentId === undefined
            ? {}
            : { step_up_intent_id: input.stepUpIntentId }),
          reason_code: input.reasonCode,
          before_version: device.version,
          after_version: nextVersion,
          revoked_session_count: revokedSessions.rowCount,
          revoked_shared_device_mode_count: revokedSharedModes.rowCount
        }
      });
      await this.appendEvent(client, {
        eventType: "DeviceTrustChanged",
        aggregateId: aggregateId("DEVICE", device.id),
        aggregateVersion: nextVersion,
        actorId: profile.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: profile.user_id,
          device_id: device.id,
          state: "REVOKED",
          version: nextVersion,
          authorization_version: nextAuthorizationVersion,
          reason_code: input.reasonCode
        }
      });
      for (const session of revokedSessions.rows) {
        await this.appendEvent(client, {
          eventType: "SessionRevoked",
          aggregateId: aggregateId("SESSION", session.id),
          aggregateVersion: session.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            session_id: session.id,
            ...(session.device_id === null ? {} : { device_id: session.device_id }),
            authorization_version: asNumber(session.authorization_version),
            reason_code: "DEVICE_REVOKED"
          }
        });
      }
      for (const mode of revokedSharedModes.rows) {
        await this.appendEvent(client, {
          eventType: "SharedDeviceModeChanged",
          aggregateId: aggregateId("SHARED_DEVICE", mode.device_id),
          aggregateVersion: mode.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            family_id: mode.family_id,
            device_id: mode.device_id,
            from_state: mode.from_state,
            to_state: mode.state,
            version: mode.version,
            authorization_version: asNumber(mode.authorization_version)
          }
        });
      }
      await this.completeIdempotency(client, idempotency.id, 200, device.id, input.now);
      return {
        resource_id: device.id,
        version: nextVersion,
        authorization_version: nextAuthorizationVersion
      };
    });
  }

  public async revokeSession(
    input: Parameters<IdentityRepository["revokeSession"]>[0]
  ): Promise<VersionedCommandResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_SESSION_REVOKE",
        targetResource: input.sessionId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const replay = await client.query<AdultSessionRow>(
          `select id, user_id, device_id, state, issued_at, last_seen_at, expires_at,
                  version, authorization_version
           from iam.adult_session where id = $1 and user_id = $2`,
          [input.sessionId, input.actor.accountId]
        );
        const row = requireConsistentRow(replay.rows[0]);
        return {
          resource_id: row.id,
          version: row.version,
          authorization_version: asNumber(row.authorization_version)
        };
      }

      const { profile } = await this.requireActiveActor(client, input.actor, input.now);
      const selected = await client.query<AdultSessionRow>(
        `select id, user_id, device_id, state, issued_at, last_seen_at, expires_at,
                version, authorization_version
         from iam.adult_session where id = $1 and user_id = $2 for update`,
        [input.sessionId, profile.user_id]
      );
      const session = selected.rows[0];
      if (session === undefined) {
        throw identityError("SERVICE_PERMISSION_DENIED");
      }
      if (session.state !== "ACTIVE" || session.expires_at.getTime() <= input.now.getTime()) {
        throw identityError("SESSION_ALREADY_REVOKED");
      }
      if (asNumber(session.authorization_version) !== input.expectedAuthorizationVersion) {
        throw identityError("STALE_RESOURCE_VERSION", {
          current_version: asNumber(session.authorization_version)
        });
      }
      if (input.stepUpIntentId !== undefined) {
        await this.requireUnusedStepUp(client, {
          intentId: input.stepUpIntentId,
          accountId: profile.user_id,
          actionDigest: input.actionDigest,
          now: input.now
        });
      }

      const nextVersion = session.version + 1;
      const nextAuthorizationVersion = asNumber(session.authorization_version) + 1;
      await client.query(
        `update iam.adult_session
         set state = 'REVOKED', revoked_at = $2, version = $3,
             authorization_version = $4
         where id = $1`,
        [session.id, input.now, nextVersion, nextAuthorizationVersion]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_SESSION_REVOKE",
        resourceType: "adult_session",
        resourceId: session.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          ...(input.stepUpIntentId === undefined
            ? {}
            : { step_up_intent_id: input.stepUpIntentId }),
          reason_code: input.reasonCode,
          before_version: session.version,
          after_version: nextVersion
        }
      });
      await this.appendEvent(client, {
        eventType: "SessionRevoked",
        aggregateId: aggregateId("SESSION", session.id),
        aggregateVersion: nextVersion,
        actorId: profile.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: profile.user_id,
          session_id: session.id,
          ...(session.device_id === null ? {} : { device_id: session.device_id }),
          authorization_version: nextAuthorizationVersion,
          reason_code: "SECURITY_ACTION"
        }
      });
      await this.completeIdempotency(client, idempotency.id, 200, session.id, input.now);
      return {
        resource_id: session.id,
        version: nextVersion,
        authorization_version: nextAuthorizationVersion
      };
    });
  }

  public async revokeCurrentSession(
    input: Parameters<IdentityRepository["revokeCurrentSession"]>[0]
  ): Promise<VersionedCommandResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_AUTH_LOGOUT_CURRENT",
        targetResource: input.actor.sessionId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const replay = await client.query<SessionRow>(
          `select id, user_id, state, version, authorization_version, expires_at
           from iam.adult_session where id = $1`,
          [input.actor.sessionId]
        );
        const row = requireConsistentRow(replay.rows[0]);
        return {
          resource_id: row.id,
          version: row.version,
          authorization_version: asNumber(row.authorization_version)
        };
      }
      const { profile, session } = await this.requireActiveActor(client, input.actor, input.now);
      const nextVersion = session.version + 1;
      const nextAuthorizationVersion = asNumber(session.authorization_version) + 1;
      await client.query(
        `update iam.adult_session
         set state = 'REVOKED', revoked_at = $2, version = $3,
             authorization_version = $4
         where id = $1`,
        [session.id, input.now, nextVersion, nextAuthorizationVersion]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_AUTH_LOGOUT_CURRENT",
        resourceType: "adult_session",
        resourceId: session.id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id
      });
      await this.appendEvent(client, {
        eventType: "SessionRevoked",
        aggregateId: aggregateId("SESSION", session.id),
        aggregateVersion: nextVersion,
        actorId: profile.user_id,
        correlationId: input.command.correlationId,
        payload: {
          account_id: profile.user_id,
          session_id: session.id,
          authorization_version: nextAuthorizationVersion,
          reason_code: "CURRENT_LOGOUT"
        }
      });
      await this.completeIdempotency(client, idempotency.id, 200, session.id, input.now);
      return {
        resource_id: session.id,
        version: nextVersion,
        authorization_version: nextAuthorizationVersion
      };
    });
  }

  public async revokeAllSessions(
    input: Parameters<IdentityRepository["revokeAllSessions"]>[0]
  ): Promise<VersionedCommandResult> {
    return this.transaction(async (client) => {
      const idempotency = await this.beginIdempotency(client, {
        actorId: input.actor.accountId,
        commandId: "IH_AUTH_REVOKE_ALL",
        targetResource: input.actor.accountId,
        command: input.command,
        fingerprint: input.fingerprint,
        now: input.now
      });
      if (idempotency.replayed) {
        const replay = await client.query<ProfileRow>(
          `select user_id, display_name, locale, status, authorization_version, version
           from iam.profile where user_id = $1`,
          [input.actor.accountId]
        );
        const row = requireConsistentRow(replay.rows[0]);
        return {
          resource_id: row.user_id,
          version: row.version,
          authorization_version: asNumber(row.authorization_version)
        };
      }
      const { profile } = await this.requireActiveActor(client, input.actor, input.now);
      if (asNumber(profile.authorization_version) !== input.expectedAuthorizationVersion) {
        throw identityError("STALE_RESOURCE_VERSION", {
          current_version: asNumber(profile.authorization_version)
        });
      }
      if (input.stepUpIntentId !== undefined) {
        await this.requireUnusedStepUp(client, {
          intentId: input.stepUpIntentId,
          accountId: input.actor.accountId,
          actionDigest: input.actionDigest,
          now: input.now
        });
      }
      const nextVersion = profile.version + 1;
      const nextAuthorizationVersion = asNumber(profile.authorization_version) + 1;
      const revoked = await client.query<{ id: string; version: number }>(
        `update iam.adult_session
         set state = 'REVOKED', revoked_at = $2, version = version + 1,
             authorization_version = $3
         where user_id = $1 and state = 'ACTIVE'
         returning id, version`,
        [profile.user_id, input.now, nextAuthorizationVersion]
      );
      await client.query(
        `update iam.profile
         set version = $2, authorization_version = $3, updated_at = $4
         where user_id = $1`,
        [profile.user_id, nextVersion, nextAuthorizationVersion, input.now]
      );
      await this.appendAudit(client, {
        actorType: "USER",
        actorId: profile.user_id,
        action: "IH_AUTH_REVOKE_ALL",
        resourceType: "adult_identity",
        resourceId: profile.user_id,
        correlationId: input.command.correlationId,
        idempotencyReference: idempotency.id,
        metadata: {
          ...(input.stepUpIntentId === undefined
            ? {}
            : { step_up_intent_id: input.stepUpIntentId }),
          reason_code: input.reasonCode,
          revoked_session_count: revoked.rowCount
        }
      });
      for (const session of revoked.rows) {
        await this.appendEvent(client, {
          eventType: "SessionRevoked",
          aggregateId: aggregateId("SESSION", session.id),
          aggregateVersion: session.version,
          actorId: profile.user_id,
          correlationId: input.command.correlationId,
          payload: {
            account_id: profile.user_id,
            session_id: session.id,
            authorization_version: nextAuthorizationVersion,
            reason_code: "REVOKE_ALL"
          }
        });
      }
      await this.completeIdempotency(client, idempotency.id, 200, profile.user_id, input.now);
      return {
        resource_id: profile.user_id,
        version: nextVersion,
        authorization_version: nextAuthorizationVersion
      };
    });
  }
}

export class UnavailableIdentityRepository implements IdentityRepository {
  private unavailable<Result>(): Promise<Result> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public authenticateSessionToken(): Promise<AuthenticatedAdult> {
    return Promise.reject(identityError("AUTH_INVALID_CREDENTIALS"));
  }

  public getAdult(): Promise<AdultAccountProjection> {
    return this.unavailable();
  }

  public listFamilies(): Promise<readonly FamilySummary[]> {
    return this.unavailable();
  }

  public listDevices(): Promise<readonly DeviceProjection[]> {
    return this.unavailable();
  }

  public registerDevice(): Promise<DeviceProjection> {
    return this.unavailable();
  }

  public revokeDevice(): Promise<VersionedCommandResult> {
    return this.unavailable();
  }

  public listSessions(): Promise<readonly AdultSessionProjection[]> {
    return this.unavailable();
  }

  public getSecurityAlert(): Promise<SecurityAlertProjection> {
    return this.unavailable();
  }

  public acknowledgeSecurityAlert(): Promise<SecurityAlertProjection> {
    return this.unavailable();
  }

  public getAccountPreferences(): Promise<AccountPreferencesProjection> {
    return this.unavailable();
  }

  public saveAccountPreferences(): Promise<AccountPreferencesProjection> {
    return this.unavailable();
  }

  public revokeSession(): Promise<VersionedCommandResult> {
    return this.unavailable();
  }

  public replayChallengeRequest(): Promise<AuthChallengeAcknowledgement | undefined> {
    return this.unavailable();
  }

  public storeChallenge(): Promise<AuthChallengeAcknowledgement> {
    return this.unavailable();
  }

  public getChallenge(): Promise<StoredChallenge | undefined> {
    return this.unavailable();
  }

  public replayChallengeVerification(): Promise<AuthSessionResult | undefined> {
    return this.unavailable();
  }

  public recordChallengeFailure(): Promise<void> {
    return this.unavailable();
  }

  public completeChallenge(): Promise<AuthSessionResult> {
    return this.unavailable();
  }

  public createStepUpIntent(): Promise<StepUpIntentProjection> {
    return this.unavailable();
  }

  public addAuthenticationFactor(): Promise<VersionedCommandResult> {
    return this.unavailable();
  }

  public completeRecovery(): Promise<AuthSessionResult> {
    return this.unavailable();
  }

  public revokeCurrentSession(): Promise<VersionedCommandResult> {
    return this.unavailable();
  }

  public revokeAllSessions(): Promise<VersionedCommandResult> {
    return this.unavailable();
  }
}

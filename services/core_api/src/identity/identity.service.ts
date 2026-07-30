import {
  deviceSessionSliceCommands,
  evaluateIdentityCommand,
  firstIdentitySliceCommands,
  identityPolicyVersion,
  type IdentityCommandId
} from "@active-playbook/authz";
import {
  normalizeIdentitySubject,
  type AccountPreferencesProjection,
  type AdultAccountProjection,
  type AdultSessionProjection,
  type AuthChallengeAcknowledgement,
  type AuthSessionResult,
  type AuthenticatedAdult,
  type AuthenticationMethod,
  type DevicePlatform,
  type DeviceProjection,
  type FamilySummary,
  type IdentityPurpose,
  type PermissionProjection,
  type SecurityAlertProjection,
  type StepUpIntentProjection,
  type StepUpPurpose,
  type VersionedCommandResult
} from "@active-playbook/domain";
import { Inject, Injectable } from "@nestjs/common";
import { randomUUID } from "node:crypto";
import { z } from "zod";
import { identityError } from "./identity.errors.js";
import {
  IDENTITY_CLOCK,
  IDENTITY_DIGESTER,
  IDENTITY_PROVIDER_REGISTRY,
  IDENTITY_REPOSITORY,
  type CommandMetadata,
  type IdentityClock,
  type IdentityDigester,
  type IdentityProviderRegistry,
  type IdentityRepository
} from "./identity.ports.js";

const authenticatedAdultSchema = z.object({
  accountId: z.uuid(),
  sessionId: z.uuid(),
  authenticatedAt: z.date(),
  authorizationVersion: z.number().int().min(1),
  subjectDigest: z.string().min(32).max(256).optional()
});
const challengeReceiptSchema = z.object({
  reference: z.string().min(1),
  expiresAt: z.date(),
  maxAttempts: z.number().int().min(1).max(20)
});
const verifiedChallengeSchema = z.object({
  verified: z.literal(true),
  accountId: z.uuid(),
  factorReference: z.uuid().optional(),
  authenticatedAt: z.date(),
  sessionId: z.uuid().optional(),
  sessionExpiresAt: z.date()
});
const factorReceiptSchema = z.object({ factorReference: z.uuid() });
const recoveryReceiptSchema = z.object({
  factorReference: z.uuid(),
  sessionExpiresAt: z.date()
});

const normalizeReasonCode = (reasonCode: string): string =>
  /^[A-Z][A-Z0-9_]{0,79}$/u.test(reasonCode) ? reasonCode : "UNSPECIFIED";

@Injectable()
export class IdentityService {
  public constructor(
    @Inject(IDENTITY_REPOSITORY) private readonly repository: IdentityRepository,
    @Inject(IDENTITY_PROVIDER_REGISTRY)
    private readonly providerRegistry: IdentityProviderRegistry,
    @Inject(IDENTITY_CLOCK) private readonly clock: IdentityClock,
    @Inject(IDENTITY_DIGESTER) private readonly digester: IdentityDigester
  ) {}

  private assertAllowed(
    commandId: IdentityCommandId,
    actor: {
      readonly actorType: "ADULT_PUBLIC" | "ADULT_AUTHENTICATED";
      readonly authenticatedAt?: Date;
    }
  ): void {
    const decision = evaluateIdentityCommand(commandId, actor, this.clock.now());
    if (!decision.allowed) {
      throw decision.reason === "RECENT_AUTH_REQUIRED"
        ? identityError("AUTH_RECENT_LOGIN_REQUIRED")
        : identityError("AUTH_INVALID_CREDENTIALS");
    }
  }

  public async authenticate(authorizationHeader: string | undefined): Promise<AuthenticatedAdult> {
    if (!authorizationHeader?.startsWith("Bearer ")) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const token = authorizationHeader.slice("Bearer ".length).trim();
    if (token.length === 0) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const candidate = await this.repository.authenticateSessionToken({
      tokenDigest: this.digester.digest(token),
      now: this.clock.now()
    });
    const actor = authenticatedAdultSchema.safeParse(candidate);
    if (!actor.success) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    return actor.data;
  }

  public async getCurrentAdult(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<AdultAccountProjection> {
    return this.repository.getAdult(actor, correlationId);
  }

  public async getCurrentPermissions(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<PermissionProjection> {
    await this.repository.getAdult(actor, correlationId);
    const now = this.clock.now();
    return {
      policy_version: identityPolicyVersion,
      permissions: [...firstIdentitySliceCommands, ...deviceSessionSliceCommands].map(
        (commandId) => {
          const decision = evaluateIdentityCommand(
            commandId,
            { actorType: "ADULT_AUTHENTICATED", authenticatedAt: actor.authenticatedAt },
            now
          );
          return {
            command_id: commandId,
            decision: decision.allowed ? "ALLOW" : "DENY",
            guard: decision.reason
          };
        }
      )
    };
  }

  public async listCurrentAdultFamilies(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly FamilySummary[]> {
    return this.repository.listFamilies(actor, correlationId);
  }

  public async requestChallenge(
    body: {
      readonly purpose: IdentityPurpose;
      readonly method: AuthenticationMethod;
      readonly subject: string;
    },
    command: CommandMetadata
  ): Promise<AuthChallengeAcknowledgement> {
    this.assertAllowed("IH_AUTH_CHALLENGE_REQUEST", { actorType: "ADULT_PUBLIC" });
    const methods = this.providerRegistry.enabledMethods();
    if (!methods.includes(body.method)) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    const normalizedSubject = normalizeIdentitySubject(body.subject);
    const subjectDigest = this.digester.digest(normalizedSubject);
    const fingerprint = this.digester.fingerprint(body);
    const now = this.clock.now();
    const replay = await this.repository.replayChallengeRequest({
      purpose: body.purpose,
      subjectDigest,
      command,
      fingerprint,
      now
    });
    if (replay !== undefined) {
      return replay;
    }
    const challengeId = this.digester.stableUuid(
      `challenge:${subjectDigest}:${body.purpose}:${command.idempotencyKey}`
    );
    const providerReceipt = challengeReceiptSchema.safeParse(
      await this.providerRegistry.requestChallenge({
        challengeId,
        purpose: body.purpose,
        method: body.method,
        subject: normalizedSubject
      })
    );
    if (!providerReceipt.success || providerReceipt.data.expiresAt.getTime() <= now.getTime()) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    return this.repository.storeChallenge({
      challengeId,
      purpose: body.purpose,
      method: body.method,
      subjectDigest,
      providerReferenceDigest: this.digester.digest(providerReceipt.data.reference),
      expiresAt: providerReceipt.data.expiresAt,
      maxAttempts: providerReceipt.data.maxAttempts,
      command,
      fingerprint,
      now
    });
  }

  public async verifyChallenge(
    challengeId: string,
    body: { readonly proof: string; readonly subject?: string },
    command: CommandMetadata
  ): Promise<AuthSessionResult> {
    this.assertAllowed("IH_AUTH_CHALLENGE_VERIFY", { actorType: "ADULT_PUBLIC" });
    const now = this.clock.now();
    const fingerprint = this.digester.fingerprint({ challengeId, ...body });
    const challenge = await this.repository.getChallenge(challengeId);
    if (challenge === undefined) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const replay = await this.repository.replayChallengeVerification({
      challenge,
      command,
      fingerprint,
      now
    });
    if (replay !== undefined) {
      return replay;
    }
    if (challenge.expiresAt.getTime() <= now.getTime() || challenge.status === "EXPIRED") {
      throw identityError("AUTH_OTP_EXPIRED");
    }
    if (challenge.status !== "PENDING") {
      throw identityError("AUTH_OTP_REPLAYED");
    }
    const normalizedSubject =
      body.subject === undefined ? undefined : normalizeIdentitySubject(body.subject);
    if (
      normalizedSubject !== undefined &&
      this.digester.digest(normalizedSubject) !== challenge.subjectDigest
    ) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const providerVerification = await this.providerRegistry.verifyChallenge({
      challengeId,
      purpose: challenge.purpose,
      method: challenge.method,
      subjectDigest: challenge.subjectDigest,
      proof: body.proof,
      ...(normalizedSubject === undefined ? {} : { subject: normalizedSubject })
    });
    if (!providerVerification.verified) {
      await this.repository.recordChallengeFailure({
        challengeId,
        expectedVersion: challenge.version,
        correlationId: command.correlationId,
        now
      });
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const verification = verifiedChallengeSchema.safeParse(providerVerification);
    if (!verification.success || verification.data.sessionExpiresAt.getTime() <= now.getTime()) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    return this.repository.completeChallenge({
      challenge,
      accountId: verification.data.accountId,
      ...(verification.data.factorReference === undefined
        ? {}
        : { factorReference: verification.data.factorReference }),
      ...(verification.data.sessionId === undefined
        ? {}
        : { providerSessionId: verification.data.sessionId }),
      authenticatedAt: verification.data.authenticatedAt,
      sessionExpiresAt: verification.data.sessionExpiresAt,
      command,
      fingerprint,
      now
    });
  }

  public async createStepUpIntent(
    actor: AuthenticatedAdult,
    body: { readonly purpose: StepUpPurpose; readonly return_intent: string },
    command: CommandMetadata
  ): Promise<StepUpIntentProjection> {
    this.assertAllowed("IH_AUTH_STEP_UP_CREATE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    const methods = this.providerRegistry.enabledMethods();
    const primaryMethod = methods[0];
    if (primaryMethod === undefined) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    const highRisk = new Set<StepUpPurpose>([
      "RECOVERY",
      "FACTOR_CHANGE",
      "OWNER_TRANSFER",
      "REVOKE_ALL",
      "DEVICE_REVOKE",
      "SHARED_DEVICE_DISABLE"
    ]);
    const ttlMilliseconds = (highRisk.has(body.purpose) ? 300 : 900) * 1000;
    const now = this.clock.now();
    return this.repository.createStepUpIntent({
      actor,
      intentId: randomUUID(),
      purpose: body.purpose,
      method: primaryMethod,
      methods,
      actionDigest: this.digester.digest(`step-up:${body.purpose}`),
      returnIntentDigest: this.digester.digest(body.return_intent),
      expiresAt: new Date(now.getTime() + ttlMilliseconds),
      command,
      fingerprint: this.digester.fingerprint(body),
      now
    });
  }

  public async addAuthenticationFactor(
    actor: AuthenticatedAdult,
    body: {
      readonly factor_type: AuthenticationMethod;
      readonly step_up_intent_id: string;
      readonly expected_version: number;
    },
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    this.assertAllowed("IH_IDENTITY_FACTOR_CHANGE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: this.clock.now()
    });
    const providerResult = factorReceiptSchema.safeParse(
      await this.providerRegistry.enrollFactor({
        actor,
        factorType: body.factor_type
      })
    );
    if (!providerResult.success) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    return this.repository.addAuthenticationFactor({
      actor,
      factorType: body.factor_type,
      factorReference: providerResult.data.factorReference,
      stepUpIntentId: body.step_up_intent_id,
      actionDigest: this.digester.digest("step-up:FACTOR_CHANGE"),
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint(body),
      now: this.clock.now()
    });
  }

  public async completeRecovery(
    recoveryId: string,
    body: { readonly verification_reference: string; readonly expected_version: number },
    command: CommandMetadata
  ): Promise<AuthSessionResult> {
    this.assertAllowed("IH_IDENTITY_RECOVERY_COMPLETE", { actorType: "ADULT_PUBLIC" });
    const challenge = await this.repository.getChallenge(recoveryId);
    if (challenge?.accountId === null || challenge?.accountId === undefined) {
      throw identityError("AUTH_RECOVERY_CONFLICT");
    }
    const now = this.clock.now();
    const providerResult = recoveryReceiptSchema.safeParse(
      await this.providerRegistry.completeRecovery({
        accountId: challenge.accountId,
        recoveryId
      })
    );
    if (
      !providerResult.success ||
      providerResult.data.sessionExpiresAt.getTime() <= now.getTime()
    ) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    return this.repository.completeRecovery({
      recoveryId,
      verificationReference: body.verification_reference,
      factorReference: providerResult.data.factorReference,
      sessionExpiresAt: providerResult.data.sessionExpiresAt,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ recoveryId, ...body }),
      now
    });
  }

  public async revokeCurrentSession(
    actor: AuthenticatedAdult,
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    this.assertAllowed("IH_AUTH_LOGOUT_CURRENT", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.revokeCurrentSession({
      actor,
      command,
      fingerprint: this.digester.fingerprint({ sessionId: actor.sessionId }),
      now: this.clock.now()
    });
  }

  public async listCurrentAdultDevices(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly DeviceProjection[]> {
    this.assertAllowed("IH_DEVICE_LIST", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.listDevices(actor, correlationId);
  }

  public async registerCurrentAdultDevice(
    actor: AuthenticatedAdult,
    body: {
      readonly installation_reference: string;
      readonly platform: DevicePlatform;
      readonly app_version: string;
      readonly display_name?: string | null;
      readonly integrity_result_reference?: string | null;
    },
    command: CommandMetadata
  ): Promise<DeviceProjection> {
    this.assertAllowed("IH_DEVICE_REGISTER", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.registerDevice({
      actor,
      installationReferenceDigest: this.digester.digest(body.installation_reference),
      platform: body.platform,
      appVersion: body.app_version,
      displayName: body.display_name ?? null,
      integrityResultProvided: body.integrity_result_reference != null,
      command,
      fingerprint: this.digester.fingerprint(body),
      now: this.clock.now()
    });
  }

  public async revokeCurrentAdultDevice(
    actor: AuthenticatedAdult,
    deviceId: string,
    body: {
      readonly expected_authorization_version: number;
      readonly reason_code: string;
      readonly step_up_intent_id?: string;
    },
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    this.assertAllowed("IH_DEVICE_REVOKE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt:
        body.step_up_intent_id === undefined ? actor.authenticatedAt : this.clock.now()
    });
    return this.repository.revokeDevice({
      actor,
      deviceId,
      expectedAuthorizationVersion: body.expected_authorization_version,
      reasonCode: normalizeReasonCode(body.reason_code),
      ...(body.step_up_intent_id === undefined ? {} : { stepUpIntentId: body.step_up_intent_id }),
      actionDigest: this.digester.digest("step-up:DEVICE_REVOKE"),
      command,
      fingerprint: this.digester.fingerprint({ deviceId, ...body }),
      now: this.clock.now()
    });
  }

  public async listCurrentAdultSessions(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly AdultSessionProjection[]> {
    this.assertAllowed("IH_SESSION_LIST", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.listSessions(actor, correlationId);
  }

  public async getSecurityAlert(
    actor: AuthenticatedAdult,
    alertId: string,
    correlationId: string
  ): Promise<SecurityAlertProjection> {
    this.assertAllowed("IH_SECURITY_ALERT_READ", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.getSecurityAlert({
      actor,
      alertId,
      correlationId,
      now: this.clock.now()
    });
  }

  public async acknowledgeSecurityAlert(
    actor: AuthenticatedAdult,
    alertId: string,
    body: { readonly expected_version: number },
    command: CommandMetadata
  ): Promise<SecurityAlertProjection> {
    this.assertAllowed("IH_SECURITY_ALERT_ACKNOWLEDGE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.acknowledgeSecurityAlert({
      actor,
      alertId,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ alertId, ...body }),
      now: this.clock.now()
    });
  }

  public async getAccountPreferences(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<AccountPreferencesProjection> {
    this.assertAllowed("IH_ACCOUNT_PREFERENCES_READ", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.getAccountPreferences({
      actor,
      correlationId,
      now: this.clock.now()
    });
  }

  public async saveAccountPreferences(
    actor: AuthenticatedAdult,
    body: {
      readonly text_size: AccountPreferencesProjection["text_size"];
      readonly reduce_motion: boolean;
      readonly captions: boolean;
      readonly language: AccountPreferencesProjection["language"];
      readonly data_saver: boolean;
      readonly expected_version: number;
    },
    command: CommandMetadata
  ): Promise<AccountPreferencesProjection> {
    this.assertAllowed("IH_ACCOUNT_PREFERENCES_SAVE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt: actor.authenticatedAt
    });
    return this.repository.saveAccountPreferences({
      actor,
      textSize: body.text_size,
      reduceMotion: body.reduce_motion,
      captions: body.captions,
      language: body.language,
      dataSaver: body.data_saver,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint(body),
      now: this.clock.now()
    });
  }

  public async revokeCurrentAdultSession(
    actor: AuthenticatedAdult,
    sessionId: string,
    body: {
      readonly expected_authorization_version: number;
      readonly reason_code: string;
      readonly step_up_intent_id?: string;
    },
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    this.assertAllowed("IH_SESSION_REVOKE", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt:
        body.step_up_intent_id === undefined ? actor.authenticatedAt : this.clock.now()
    });
    return this.repository.revokeSession({
      actor,
      sessionId,
      expectedAuthorizationVersion: body.expected_authorization_version,
      reasonCode: normalizeReasonCode(body.reason_code),
      ...(body.step_up_intent_id === undefined ? {} : { stepUpIntentId: body.step_up_intent_id }),
      actionDigest: this.digester.digest("step-up:SESSION_REVOKE"),
      command,
      fingerprint: this.digester.fingerprint({ sessionId, ...body }),
      now: this.clock.now()
    });
  }

  public async revokeAllSessions(
    actor: AuthenticatedAdult,
    body: {
      readonly expected_authorization_version: number;
      readonly reason_code: string;
      readonly step_up_intent_id?: string;
    },
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    this.assertAllowed("IH_AUTH_REVOKE_ALL", {
      actorType: "ADULT_AUTHENTICATED",
      authenticatedAt:
        body.step_up_intent_id === undefined ? actor.authenticatedAt : this.clock.now()
    });
    return this.repository.revokeAllSessions({
      actor,
      expectedAuthorizationVersion: body.expected_authorization_version,
      reasonCode: normalizeReasonCode(body.reason_code),
      ...(body.step_up_intent_id === undefined ? {} : { stepUpIntentId: body.step_up_intent_id }),
      actionDigest: this.digester.digest("step-up:REVOKE_ALL"),
      command,
      fingerprint: this.digester.fingerprint(body),
      now: this.clock.now()
    });
  }
}

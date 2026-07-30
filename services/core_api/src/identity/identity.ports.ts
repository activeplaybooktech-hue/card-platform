import type {
  AdultAccountProjection,
  AdultSessionProjection,
  AccountPreferencesProjection,
  AuthChallengeAcknowledgement,
  AuthSessionResult,
  AuthenticatedAdult,
  AuthenticationMethod,
  DevicePlatform,
  DeviceProjection,
  FamilySummary,
  IdentityPurpose,
  SecurityAlertProjection,
  StepUpIntentProjection,
  StepUpPurpose,
  VersionedCommandResult
} from "@active-playbook/domain";

export const IDENTITY_REPOSITORY = Symbol("IDENTITY_REPOSITORY");
export const IDENTITY_PROVIDER_REGISTRY = Symbol("IDENTITY_PROVIDER_REGISTRY");
export const IDENTITY_CLOCK = Symbol("IDENTITY_CLOCK");
export const IDENTITY_DIGESTER = Symbol("IDENTITY_DIGESTER");

export interface IdentityClock {
  now(): Date;
}

export interface IdentityDigester {
  digest(value: string): string;
  fingerprint(value: unknown): string;
  stableUuid(value: string): string;
}

export interface CommandMetadata {
  readonly idempotencyKey: string;
  readonly correlationId: string;
}

export interface ProviderChallengeRequest {
  readonly challengeId: string;
  readonly purpose: IdentityPurpose;
  readonly method: AuthenticationMethod;
  readonly subject: string;
}

export interface ProviderChallengeReceipt {
  readonly reference: string;
  readonly expiresAt: Date;
  readonly maxAttempts: number;
}

export interface ProviderChallengeVerification {
  readonly challengeId: string;
  readonly purpose: IdentityPurpose;
  readonly method: AuthenticationMethod;
  readonly subjectDigest: string;
  readonly proof: string;
  readonly subject?: string;
}

export interface ProviderVerificationResult {
  readonly verified: boolean;
  readonly accountId?: string;
  readonly factorReference?: string;
  readonly authenticatedAt?: Date;
  readonly sessionId?: string;
  readonly sessionExpiresAt?: Date;
}

export interface IdentityProviderRegistry {
  enabledMethods(): readonly AuthenticationMethod[];
  /** Provider adapters must treat challengeId as their idempotency key. */
  requestChallenge(request: ProviderChallengeRequest): Promise<ProviderChallengeReceipt>;
  verifyChallenge(request: ProviderChallengeVerification): Promise<ProviderVerificationResult>;
  verifyBearerToken(token: string): Promise<AuthenticatedAdult>;
  enrollFactor(input: {
    readonly actor: AuthenticatedAdult;
    readonly factorType: AuthenticationMethod;
  }): Promise<{ readonly factorReference: string }>;
  completeRecovery(input: {
    readonly accountId: string;
    readonly recoveryId: string;
  }): Promise<{ readonly factorReference: string; readonly sessionExpiresAt: Date }>;
}

export interface StoredChallenge {
  readonly id: string;
  readonly purpose: IdentityPurpose;
  readonly method: AuthenticationMethod;
  readonly subjectDigest: string;
  readonly status: "PENDING" | "VERIFIED" | "CONSUMED" | "EXPIRED" | "REJECTED";
  readonly attemptCount: number;
  readonly maxAttempts: number;
  readonly expiresAt: Date;
  readonly accountId: string | null;
  readonly version: number;
}

export interface IdentityRepository {
  authenticateSessionToken(input: {
    readonly tokenDigest: string;
    readonly now: Date;
  }): Promise<AuthenticatedAdult>;
  getAdult(actor: AuthenticatedAdult, correlationId: string): Promise<AdultAccountProjection>;
  listFamilies(actor: AuthenticatedAdult, correlationId: string): Promise<readonly FamilySummary[]>;
  listDevices(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly DeviceProjection[]>;
  registerDevice(input: {
    readonly actor: AuthenticatedAdult;
    readonly installationReferenceDigest: string;
    readonly platform: DevicePlatform;
    readonly appVersion: string;
    readonly displayName: string | null;
    readonly integrityResultProvided: boolean;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<DeviceProjection>;
  revokeDevice(input: {
    readonly actor: AuthenticatedAdult;
    readonly deviceId: string;
    readonly expectedAuthorizationVersion: number;
    readonly reasonCode: string;
    readonly stepUpIntentId?: string;
    readonly actionDigest: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<VersionedCommandResult>;
  listSessions(
    actor: AuthenticatedAdult,
    correlationId: string
  ): Promise<readonly AdultSessionProjection[]>;
  getSecurityAlert(input: {
    readonly actor: AuthenticatedAdult;
    readonly alertId: string;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<SecurityAlertProjection>;
  acknowledgeSecurityAlert(input: {
    readonly actor: AuthenticatedAdult;
    readonly alertId: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<SecurityAlertProjection>;
  getAccountPreferences(input: {
    readonly actor: AuthenticatedAdult;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<AccountPreferencesProjection>;
  saveAccountPreferences(input: {
    readonly actor: AuthenticatedAdult;
    readonly textSize: "STANDARD" | "LARGE";
    readonly reduceMotion: boolean;
    readonly captions: boolean;
    readonly language: "VI" | "EN";
    readonly dataSaver: boolean;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AccountPreferencesProjection>;
  revokeSession(input: {
    readonly actor: AuthenticatedAdult;
    readonly sessionId: string;
    readonly expectedAuthorizationVersion: number;
    readonly reasonCode: string;
    readonly stepUpIntentId?: string;
    readonly actionDigest: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<VersionedCommandResult>;
  replayChallengeRequest(input: {
    readonly purpose: IdentityPurpose;
    readonly subjectDigest: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthChallengeAcknowledgement | undefined>;
  storeChallenge(input: {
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
  }): Promise<AuthChallengeAcknowledgement>;
  getChallenge(challengeId: string): Promise<StoredChallenge | undefined>;
  replayChallengeVerification(input: {
    readonly challenge: StoredChallenge;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthSessionResult | undefined>;
  recordChallengeFailure(input: {
    readonly challengeId: string;
    readonly expectedVersion: number;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<void>;
  completeChallenge(input: {
    readonly challenge: StoredChallenge;
    readonly accountId: string;
    readonly factorReference?: string;
    readonly providerSessionId?: string;
    readonly authenticatedAt: Date;
    readonly sessionExpiresAt: Date;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthSessionResult>;
  createStepUpIntent(input: {
    readonly actor: AuthenticatedAdult;
    readonly intentId: string;
    readonly purpose: StepUpPurpose;
    readonly method: AuthenticationMethod;
    readonly methods: readonly AuthenticationMethod[];
    readonly actionDigest: string;
    readonly returnIntentDigest: string;
    readonly expiresAt: Date;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<StepUpIntentProjection>;
  addAuthenticationFactor(input: {
    readonly actor: AuthenticatedAdult;
    readonly factorType: AuthenticationMethod;
    readonly factorReference: string;
    readonly stepUpIntentId: string;
    readonly actionDigest: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<VersionedCommandResult>;
  completeRecovery(input: {
    readonly recoveryId: string;
    readonly verificationReference: string;
    readonly factorReference: string;
    readonly sessionExpiresAt: Date;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<AuthSessionResult>;
  revokeCurrentSession(input: {
    readonly actor: AuthenticatedAdult;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<VersionedCommandResult>;
  revokeAllSessions(input: {
    readonly actor: AuthenticatedAdult;
    readonly expectedAuthorizationVersion: number;
    readonly reasonCode: string;
    readonly stepUpIntentId?: string;
    readonly actionDigest: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<VersionedCommandResult>;
}

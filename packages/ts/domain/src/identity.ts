export const identityPurposes = ["REGISTER", "LOGIN", "RECOVERY", "STEP_UP"] as const;
export type IdentityPurpose = (typeof identityPurposes)[number];

export const authenticationMethods = ["PASSKEY", "EMAIL_OTP"] as const;
export type AuthenticationMethod = (typeof authenticationMethods)[number];

export const stepUpPurposes = [
  "RECOVERY",
  "FACTOR_CHANGE",
  "OWNER_TRANSFER",
  "REVOKE_ALL",
  "MEMBER_CHANGE",
  "CHILD_ARCHIVE",
  "DEVICE_REVOKE",
  "SESSION_REVOKE",
  "SHARED_DEVICE_DISABLE"
] as const;
export type StepUpPurpose = (typeof stepUpPurposes)[number];

export interface AdultAccountProjection {
  readonly account_id: string;
  readonly display_name: string | null;
  readonly locale: string;
  readonly status: "ACTIVE" | "SUSPENDED" | "CLOSED";
  readonly authorization_version: number;
  readonly version: number;
}

export interface PermissionProjection {
  readonly policy_version: "IH-SEC-1.0.0";
  readonly permissions: readonly {
    readonly command_id: string;
    readonly decision: "ALLOW" | "LIMITED" | "DENY";
    readonly guard?: string;
  }[];
}

export interface FamilySummary {
  readonly family_id: string;
  readonly display_name: string | null;
  readonly role: "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";
  readonly version: number;
  readonly authorization_version: number;
}

export interface AuthChallengeAcknowledgement {
  readonly challenge_id: string;
  readonly expires_at: string;
  readonly accepted: true;
}

export interface AuthSessionResult {
  readonly account_id: string;
  readonly session_id: string;
  readonly authorization_version: number;
  /** Opaque Core API credential returned only when a new session is issued. */
  readonly access_token?: string;
  readonly expires_at?: string;
}

export interface StepUpIntentProjection {
  readonly step_up_intent_id: string;
  readonly purpose: StepUpPurpose;
  readonly expires_at: string;
  readonly methods: readonly AuthenticationMethod[];
}

export interface VersionedCommandResult {
  readonly resource_id: string;
  readonly version: number;
  readonly authorization_version: number;
}

export const devicePlatforms = ["IOS", "ANDROID", "WEB"] as const;
export type DevicePlatform = (typeof devicePlatforms)[number];

export const deviceTrustStates = ["UNTRUSTED", "TRUST_PENDING", "TRUSTED", "REVOKED"] as const;
export type DeviceTrustState = (typeof deviceTrustStates)[number];

export interface DeviceProjection {
  readonly device_id: string;
  readonly display_name: string | null;
  readonly platform: DevicePlatform;
  readonly app_version: string;
  readonly trust_state: DeviceTrustState;
  readonly last_seen_at: string | null;
  readonly version: number;
  readonly authorization_version: number;
}

export interface AdultSessionProjection {
  readonly session_id: string;
  readonly device_id: string | null;
  readonly state: "ACTIVE" | "REVOKED" | "EXPIRED";
  readonly issued_at: string;
  readonly last_seen_at: string | null;
  readonly expires_at: string;
  readonly authorization_version: number;
  readonly version: number;
}

export interface SecurityAlertProjection {
  readonly alert_id: string;
  readonly alert_type: "NEW_DEVICE";
  readonly channel: "IN_APP";
  readonly device_id: string;
  readonly device_platform: DevicePlatform;
  readonly occurred_at: string;
  readonly observed_at: string;
  readonly seen_at: string | null;
  readonly status: "UNREAD" | "ACKNOWLEDGED" | "RESOLVED" | "EXPIRED";
  readonly access: "MANAGE" | "READ_ONLY";
  readonly version: number;
}

export interface AccountPreferencesProjection {
  readonly text_size: "STANDARD" | "LARGE";
  readonly reduce_motion: boolean;
  readonly captions: boolean;
  readonly language: "VI" | "EN";
  readonly data_saver: boolean;
  readonly access: "MANAGE" | "READ_ONLY";
  readonly version: number;
}

export interface AuthenticatedAdult {
  readonly accountId: string;
  readonly sessionId: string;
  readonly authenticatedAt: Date;
  readonly authorizationVersion: number;
  /** Purpose-bound digest used to bind adult-only invitations without exposing a raw identifier. */
  readonly subjectDigest?: string | undefined;
}

export interface IdentityDomainEvent<Payload extends Readonly<Record<string, unknown>>> {
  readonly eventId: string;
  readonly eventType:
    | "IdentityAccountChanged"
    | "AuthenticationFactorChanged"
    | "RecoveryChanged"
    | "DeviceTrustChanged"
    | "SessionRevoked"
    | "SecurityAlertChanged"
    | "AccountPreferencesChanged";
  readonly eventVersion: 1;
  readonly aggregateId: string;
  readonly aggregateVersion: number;
  readonly occurredAt: string;
  readonly actor: Readonly<{ type: "USER" | "SERVICE"; id: string }>;
  readonly correlationId: string;
  readonly causationId?: string;
  readonly payload: Payload;
}

export const normalizeIdentitySubject = (subject: string): string =>
  subject.trim().normalize("NFKC").toLocaleLowerCase("en-US");

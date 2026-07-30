export const householdRoles = ["ACCOUNT_OWNER", "FAMILY_ADMIN", "CAREGIVER"] as const;
export type HouseholdRole = (typeof householdRoles)[number];

export interface FamilyProjection {
  readonly family_id: string;
  readonly display_name: string | null;
  readonly role: HouseholdRole;
  readonly owner_account_id: string;
  readonly version: number;
  readonly authorization_version: number;
}

export interface CreateFamilyResult {
  readonly family_id: string;
}

export const familyInviteStates = [
  "PENDING",
  "ACCEPTED",
  "DECLINED",
  "REVOKED",
  "EXPIRED"
] as const;
export type FamilyInviteState = (typeof familyInviteStates)[number];

export interface FamilyInviteProjection {
  readonly invite_id: string;
  readonly family_id: string;
  readonly requested_role: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
  readonly child_profile_ids: readonly string[];
  readonly state: FamilyInviteState;
  readonly expires_at: string;
  readonly version: number;
  readonly masked_recipient?: string | null;
}

export interface FamilyMemberProjection {
  readonly member_id: string;
  readonly family_id: string;
  readonly account_id: string;
  readonly role: HouseholdRole;
  readonly status: "ACTIVE" | "REVOKED";
  readonly child_profile_ids: readonly string[];
  readonly version: number;
  readonly authorization_version: number;
  readonly display_name?: string | null;
}

export interface FamilyDirectoryProjection {
  readonly family_id: string;
  readonly members: readonly FamilyMemberProjection[];
  readonly pending_invitations: readonly FamilyInviteProjection[];
  readonly can_invite: boolean;
}

export const childAgeBands = [
  "0_5_MONTHS",
  "6_11_MONTHS",
  "12_17_MONTHS",
  "18_23_MONTHS",
  "24_35_MONTHS",
  "36_47_MONTHS",
  "48_59_MONTHS"
] as const;
export type ChildAgeBand = (typeof childAgeBands)[number];

export const childLanguageModes = ["VI", "BRIDGE_VI_EN", "EN"] as const;
export type ChildLanguageMode = (typeof childLanguageModes)[number];

export interface ChildProfileProjection {
  readonly child_profile_id: string;
  readonly family_id: string;
  readonly nickname: string | null;
  readonly age_band: ChildAgeBand;
  readonly language_mode: ChildLanguageMode;
  readonly status: "ACTIVE" | "ARCHIVED";
  readonly version: number;
}

export const sharedDeviceModeStates = [
  "ADULT_READY",
  "PARENT_MODE",
  "DISABLED",
  "REVOKED"
] as const;
export type SharedDeviceModeState = (typeof sharedDeviceModeStates)[number];

export interface SharedDeviceModeProjection {
  readonly mode_id: string;
  readonly family_id: string;
  readonly device_id: string;
  readonly state: SharedDeviceModeState;
  readonly parent_mode_expires_at: string | null;
  readonly offline_authorization: Readonly<{
    readonly token: string;
    readonly expires_at: string;
  }> | null;
  readonly parent_inactivity_seconds: 300;
  readonly access: "CONFIGURE" | "USE" | "READ_ONLY";
  readonly version: number;
  readonly authorization_version: number;
}

export interface HouseholdDomainEvent<Payload extends Readonly<Record<string, unknown>>> {
  readonly eventId: string;
  readonly eventType:
    | "HouseholdChanged"
    | "HouseholdInviteChanged"
    | "MembershipChanged"
    | "ChildProfileChanged"
    | "SharedDeviceModeChanged";
  readonly eventVersion: 1;
  readonly aggregateId: string;
  readonly aggregateVersion: number;
  readonly occurredAt: string;
  readonly actor: Readonly<{ type: "USER"; id: string }>;
  readonly correlationId: string;
  readonly payload: Payload;
}

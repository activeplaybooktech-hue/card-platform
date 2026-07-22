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
}

export interface HouseholdDomainEvent<Payload extends Readonly<Record<string, unknown>>> {
  readonly eventId: string;
  readonly eventType: "HouseholdChanged" | "HouseholdInviteChanged" | "MembershipChanged";
  readonly eventVersion: 1;
  readonly aggregateId: string;
  readonly aggregateVersion: number;
  readonly occurredAt: string;
  readonly actor: Readonly<{ type: "USER"; id: string }>;
  readonly correlationId: string;
  readonly payload: Payload;
}

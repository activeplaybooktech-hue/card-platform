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

export interface HouseholdDomainEvent<Payload extends Readonly<Record<string, unknown>>> {
  readonly eventId: string;
  readonly eventType: "HouseholdChanged" | "MembershipChanged";
  readonly eventVersion: 1;
  readonly aggregateId: string;
  readonly aggregateVersion: number;
  readonly occurredAt: string;
  readonly actor: Readonly<{ type: "USER"; id: string }>;
  readonly correlationId: string;
  readonly payload: Payload;
}

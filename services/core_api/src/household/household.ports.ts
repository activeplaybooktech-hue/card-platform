import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyInviteProjection,
  FamilyMemberProjection,
  FamilyProjection,
  HouseholdRole,
  VersionedCommandResult
} from "@active-playbook/domain";
import type {
  CommandMetadata,
  IdentityClock,
  IdentityDigester
} from "../identity/identity.ports.js";

export const HOUSEHOLD_REPOSITORY = Symbol("HOUSEHOLD_REPOSITORY");

export interface HouseholdAuthorizationDecision {
  readonly allowed: boolean;
  readonly reason: string;
}

export interface HouseholdRepository {
  createFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly displayName?: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<CreateFamilyResult>;
  getFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyProjection>;
  updateFamily(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly displayName?: string | null;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyProjection>;
  createFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly recipientDigest: string;
    readonly inviteProof: string;
    readonly requestedRole: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
    readonly childProfileIds: readonly string[];
    readonly expiresAt: Date;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyInviteProjection>;
  getFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly correlationId: string;
    readonly now: Date;
  }): Promise<FamilyInviteProjection>;
  acceptFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<FamilyMemberProjection>;
  declineFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly inviteId: string;
    readonly inviteProof: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
  }): Promise<FamilyInviteProjection>;
  /** Internal until the approved IH_INVITE_REVOKE operation is added to OpenAPI. */
  revokeFamilyInvite(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly inviteId: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyInviteProjection>;
  listFamilyMembers(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<readonly FamilyMemberProjection[]>;
  updateFamilyMember(input: {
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
  }): Promise<FamilyMemberProjection>;
  revokeFamilyMember(input: {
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
  }): Promise<VersionedCommandResult>;
}

export type HouseholdClock = IdentityClock;
export type HouseholdDigester = IdentityDigester;

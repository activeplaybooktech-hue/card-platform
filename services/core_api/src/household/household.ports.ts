import type {
  AuthenticatedAdult,
  ChildAgeBand,
  ChildLanguageMode,
  ChildProfileProjection,
  CreateFamilyResult,
  FamilyInviteProjection,
  FamilyDirectoryProjection,
  FamilyMemberProjection,
  FamilyProjection,
  HouseholdRole,
  SharedDeviceModeProjection,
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
    readonly recipientHint: string;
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
  getFamilyDirectory(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<FamilyDirectoryProjection>;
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
  createChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly nickname?: string | null | undefined;
    readonly ageBand: ChildAgeBand;
    readonly languageMode: ChildLanguageMode;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection>;
  getChildProfile(input: {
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
  }): Promise<ChildProfileProjection>;
  listChildProfiles(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (
      role: HouseholdRole,
      childScopeGranted: boolean,
      childProfileActive: boolean
    ) => HouseholdAuthorizationDecision;
  }): Promise<readonly ChildProfileProjection[]>;
  updateChildProfile(input: {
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
  }): Promise<ChildProfileProjection>;
  archiveChildProfile(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly childProfileId: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<ChildProfileProjection>;
  getSharedDeviceMode(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly deviceId: string;
    readonly correlationId: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<SharedDeviceModeProjection>;
  enableSharedDeviceMode(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly deviceId: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<SharedDeviceModeProjection>;
  enterSharedDeviceParentMode(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly deviceId: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<SharedDeviceModeProjection>;
  exitSharedDeviceParentMode(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly deviceId: string;
    readonly expectedVersion: number;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<SharedDeviceModeProjection>;
  disableSharedDeviceMode(input: {
    readonly actor: AuthenticatedAdult;
    readonly familyId: string;
    readonly deviceId: string;
    readonly expectedVersion: number;
    readonly stepUpIntentId: string;
    readonly actionDigest: string;
    readonly command: CommandMetadata;
    readonly fingerprint: string;
    readonly now: Date;
    readonly authorize: (role: HouseholdRole) => HouseholdAuthorizationDecision;
  }): Promise<SharedDeviceModeProjection>;
}

export type HouseholdClock = IdentityClock;
export type HouseholdDigester = IdentityDigester;

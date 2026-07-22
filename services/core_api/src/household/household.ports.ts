import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyProjection,
  HouseholdRole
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
}

export type HouseholdClock = IdentityClock;
export type HouseholdDigester = IdentityDigester;

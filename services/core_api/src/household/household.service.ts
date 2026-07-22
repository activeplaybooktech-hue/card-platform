import { evaluateHouseholdCommand } from "@active-playbook/authz";
import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyInviteProjection,
  FamilyMemberProjection,
  FamilyProjection,
  HouseholdRole,
  VersionedCommandResult
} from "@active-playbook/domain";
import { normalizeIdentitySubject } from "@active-playbook/domain";
import { Inject, Injectable } from "@nestjs/common";
import { randomBytes } from "node:crypto";
import { identityError } from "../identity/identity.errors.js";
import {
  IDENTITY_CLOCK,
  IDENTITY_DIGESTER,
  type CommandMetadata,
  type IdentityClock,
  type IdentityDigester
} from "../identity/identity.ports.js";
import { HOUSEHOLD_REPOSITORY, type HouseholdRepository } from "./household.ports.js";

@Injectable()
export class HouseholdService {
  public constructor(
    @Inject(HOUSEHOLD_REPOSITORY) private readonly repository: HouseholdRepository,
    @Inject(IDENTITY_CLOCK) private readonly clock: IdentityClock,
    @Inject(IDENTITY_DIGESTER) private readonly digester: IdentityDigester
  ) {}

  public createFamily(
    actor: AuthenticatedAdult,
    body: { readonly display_name?: string },
    command: CommandMetadata
  ): Promise<CreateFamilyResult> {
    const now = this.clock.now();
    const decision = evaluateHouseholdCommand(
      "IH_HOUSEHOLD_CREATE",
      { actorType: "ADULT_AUTHENTICATED", authenticatedAt: actor.authenticatedAt },
      now
    );
    if (!decision.allowed) {
      throw identityError("FAMILY_ACCESS_DENIED");
    }
    return this.repository.createFamily({
      actor,
      ...(body.display_name === undefined ? {} : { displayName: body.display_name }),
      command,
      fingerprint: this.digester.fingerprint(body),
      now
    });
  }

  public getFamily(
    actor: AuthenticatedAdult,
    familyId: string,
    correlationId: string
  ): Promise<FamilyProjection> {
    const now = this.clock.now();
    return this.repository.getFamily({
      actor,
      familyId,
      correlationId,
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_HOUSEHOLD_READ",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    });
  }

  public updateFamily(
    actor: AuthenticatedAdult,
    familyId: string,
    body: { readonly display_name?: string | null; readonly expected_version: number },
    command: CommandMetadata
  ): Promise<FamilyProjection> {
    const now = this.clock.now();
    return this.repository.updateFamily({
      actor,
      familyId,
      ...(body.display_name === undefined ? {} : { displayName: body.display_name }),
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ familyId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_HOUSEHOLD_UPDATE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            authenticatedAt: actor.authenticatedAt
          },
          now
        )
    });
  }

  public createFamilyInvite(
    actor: AuthenticatedAdult,
    familyId: string,
    body: {
      readonly recipient: string;
      readonly requested_role: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
      readonly child_profile_ids: readonly string[];
      readonly expires_in_hours: number;
      readonly step_up_intent_id?: string | undefined;
    },
    command: CommandMetadata
  ): Promise<FamilyInviteProjection> {
    const now = this.clock.now();
    return this.repository.createFamilyInvite({
      actor,
      familyId,
      recipientDigest: this.digester.digest(normalizeIdentitySubject(body.recipient)),
      inviteProof: randomBytes(32).toString("base64url"),
      requestedRole: body.requested_role,
      childProfileIds: body.child_profile_ids,
      expiresAt: new Date(now.getTime() + body.expires_in_hours * 60 * 60 * 1000),
      command,
      fingerprint: this.digester.fingerprint({ familyId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_INVITE_CREATE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            authenticatedAt: actor.authenticatedAt
          },
          now
        )
    });
  }

  public getFamilyInvite(
    actor: AuthenticatedAdult,
    inviteId: string,
    inviteProof: string,
    correlationId: string
  ): Promise<FamilyInviteProjection> {
    const decision = evaluateHouseholdCommand(
      "IH_INVITE_READ",
      { actorType: "INVITED_ADULT" },
      this.clock.now()
    );
    if (!decision.allowed || actor.subjectDigest === undefined) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    return this.repository.getFamilyInvite({
      actor,
      inviteId,
      inviteProof,
      correlationId,
      now: this.clock.now()
    });
  }

  public acceptFamilyInvite(
    actor: AuthenticatedAdult,
    inviteId: string,
    inviteProof: string,
    command: CommandMetadata
  ): Promise<FamilyMemberProjection> {
    const now = this.clock.now();
    const decision = evaluateHouseholdCommand(
      "IH_INVITE_ACCEPT",
      { actorType: "INVITED_ADULT" },
      now
    );
    if (!decision.allowed || actor.subjectDigest === undefined) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    return this.repository.acceptFamilyInvite({
      actor,
      inviteId,
      inviteProof,
      command,
      fingerprint: this.digester.fingerprint({ inviteId, inviteProof }),
      now
    });
  }

  public declineFamilyInvite(
    actor: AuthenticatedAdult,
    inviteId: string,
    inviteProof: string,
    command: CommandMetadata
  ): Promise<FamilyInviteProjection> {
    const now = this.clock.now();
    const decision = evaluateHouseholdCommand(
      "IH_INVITE_DECLINE",
      { actorType: "INVITED_ADULT" },
      now
    );
    if (!decision.allowed || actor.subjectDigest === undefined) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    return this.repository.declineFamilyInvite({
      actor,
      inviteId,
      inviteProof,
      command,
      fingerprint: this.digester.fingerprint({ inviteId, inviteProof }),
      now
    });
  }

  public listFamilyMembers(
    actor: AuthenticatedAdult,
    familyId: string,
    correlationId: string
  ): Promise<readonly FamilyMemberProjection[]> {
    const now = this.clock.now();
    return this.repository.listFamilyMembers({
      actor,
      familyId,
      correlationId,
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_MEMBER_LIST",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    });
  }

  public updateFamilyMember(
    actor: AuthenticatedAdult,
    familyId: string,
    memberId: string,
    body: {
      readonly expected_version: number;
      readonly role: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
      readonly child_profile_ids: readonly string[];
      readonly step_up_intent_id?: string | undefined;
    },
    command: CommandMetadata
  ): Promise<FamilyMemberProjection> {
    const now = this.clock.now();
    return this.repository.updateFamilyMember({
      actor,
      familyId,
      memberId,
      role: body.role,
      childProfileIds: body.child_profile_ids,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ familyId, memberId, ...body }),
      now,
      authorize: (actorRole: HouseholdRole, targetRole: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_MEMBER_UPDATE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role: actorRole,
            targetRole,
            requestedRole: body.role,
            authenticatedAt: actor.authenticatedAt
          },
          now
        )
    });
  }

  public revokeFamilyMember(
    actor: AuthenticatedAdult,
    familyId: string,
    memberId: string,
    body: {
      readonly expected_authorization_version: number;
      readonly reason_code: string;
      readonly step_up_intent_id?: string | undefined;
    },
    command: CommandMetadata
  ): Promise<VersionedCommandResult> {
    const now = this.clock.now();
    return this.repository.revokeFamilyMember({
      actor,
      familyId,
      memberId,
      expectedAuthorizationVersion: body.expected_authorization_version,
      reasonCode: body.reason_code,
      command,
      fingerprint: this.digester.fingerprint({ familyId, memberId, ...body }),
      now,
      authorize: (actorRole: HouseholdRole, targetRole: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_MEMBER_REVOKE",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role: actorRole,
            targetRole,
            authenticatedAt: actor.authenticatedAt
          },
          now
        )
    });
  }
}

import { evaluateHouseholdCommand } from "@active-playbook/authz";
import type {
  AuthenticatedAdult,
  ChildAgeBand,
  ChildLanguageMode,
  ChildProfileProjection,
  CreateFamilyResult,
  FamilyDirectoryProjection,
  FamilyInviteProjection,
  FamilyMemberProjection,
  FamilyProjection,
  HouseholdRole,
  SharedDeviceModeProjection,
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

const maskInviteRecipient = (normalizedRecipient: string): string => {
  const separator = normalizedRecipient.indexOf("@");
  if (separator > 0) {
    const local = normalizedRecipient.slice(0, separator);
    const domain = normalizedRecipient.slice(separator + 1);
    return `${local.slice(0, Math.min(3, local.length))}***@${domain}`;
  }
  if (normalizedRecipient.length <= 4) {
    return `${normalizedRecipient.slice(0, 1)}***`;
  }
  return `${normalizedRecipient.slice(0, 2)}***${normalizedRecipient.slice(-2)}`;
};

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
    const normalizedRecipient = normalizeIdentitySubject(body.recipient);
    return this.repository.createFamilyInvite({
      actor,
      familyId,
      recipientDigest: this.digester.digest(normalizedRecipient),
      recipientHint: maskInviteRecipient(normalizedRecipient),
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

  public getFamilyDirectory(
    actor: AuthenticatedAdult,
    familyId: string,
    correlationId: string
  ): Promise<FamilyDirectoryProjection> {
    const now = this.clock.now();
    return this.repository.getFamilyDirectory({
      actor,
      familyId,
      correlationId,
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_DIRECTORY_READ",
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

  public createChildProfile(
    actor: AuthenticatedAdult,
    familyId: string,
    body: {
      readonly nickname?: string | null | undefined;
      readonly age_band: ChildAgeBand;
      readonly language_mode: ChildLanguageMode;
    },
    command: CommandMetadata
  ): Promise<ChildProfileProjection> {
    const now = this.clock.now();
    return this.repository.createChildProfile({
      actor,
      familyId,
      ...(body.nickname === undefined ? {} : { nickname: body.nickname }),
      ageBand: body.age_band,
      languageMode: body.language_mode,
      command,
      fingerprint: this.digester.fingerprint({ familyId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_CHILD_CREATE",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    });
  }

  public getChildProfile(
    actor: AuthenticatedAdult,
    familyId: string,
    childProfileId: string,
    correlationId: string
  ): Promise<ChildProfileProjection> {
    const now = this.clock.now();
    return this.repository.getChildProfile({
      actor,
      familyId,
      childProfileId,
      correlationId,
      now,
      authorize: (role: HouseholdRole, childScopeGranted: boolean, childProfileActive: boolean) =>
        evaluateHouseholdCommand(
          "IH_CHILD_READ",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            childScopeGranted,
            childProfileActive
          },
          now
        )
    });
  }

  public listChildProfiles(
    actor: AuthenticatedAdult,
    familyId: string,
    correlationId: string
  ): Promise<readonly ChildProfileProjection[]> {
    const now = this.clock.now();
    return this.repository.listChildProfiles({
      actor,
      familyId,
      correlationId,
      now,
      authorize: (role: HouseholdRole, childScopeGranted: boolean, childProfileActive: boolean) =>
        evaluateHouseholdCommand(
          "IH_CHILD_LIST",
          {
            actorType: "HOUSEHOLD_MEMBER",
            membershipActive: true,
            role,
            childScopeGranted,
            childProfileActive
          },
          now
        )
    });
  }

  public updateChildProfile(
    actor: AuthenticatedAdult,
    familyId: string,
    childProfileId: string,
    body: {
      readonly nickname?: string | null | undefined;
      readonly age_band: ChildAgeBand;
      readonly language_mode: ChildLanguageMode;
      readonly expected_version: number;
    },
    command: CommandMetadata
  ): Promise<ChildProfileProjection> {
    const now = this.clock.now();
    return this.repository.updateChildProfile({
      actor,
      familyId,
      childProfileId,
      ...(body.nickname === undefined ? {} : { nickname: body.nickname }),
      ageBand: body.age_band,
      languageMode: body.language_mode,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ familyId, childProfileId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_CHILD_UPDATE",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    });
  }

  public archiveChildProfile(
    actor: AuthenticatedAdult,
    familyId: string,
    childProfileId: string,
    body: { readonly expected_version: number },
    command: CommandMetadata
  ): Promise<ChildProfileProjection> {
    const now = this.clock.now();
    return this.repository.archiveChildProfile({
      actor,
      familyId,
      childProfileId,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ familyId, childProfileId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_CHILD_ARCHIVE",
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

  public getSharedDeviceMode(
    actor: AuthenticatedAdult,
    familyId: string,
    deviceId: string,
    correlationId: string
  ): Promise<SharedDeviceModeProjection> {
    const now = this.clock.now();
    return this.repository.getSharedDeviceMode({
      actor,
      familyId,
      deviceId,
      correlationId,
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_SHARED_DEVICE_READ",
          { actorType: "HOUSEHOLD_MEMBER", membershipActive: true, role },
          now
        )
    });
  }

  public enableSharedDeviceMode(
    actor: AuthenticatedAdult,
    familyId: string,
    deviceId: string,
    command: CommandMetadata
  ): Promise<SharedDeviceModeProjection> {
    const now = this.clock.now();
    return this.repository.enableSharedDeviceMode({
      actor,
      familyId,
      deviceId,
      command,
      fingerprint: this.digester.fingerprint({ familyId, deviceId }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          "IH_SHARED_DEVICE_ENABLE",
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

  private sharedDeviceTransition(
    commandId:
      "IH_SHARED_DEVICE_ENTER_PARENT" | "IH_SHARED_DEVICE_EXIT_PARENT" | "IH_SHARED_DEVICE_DISABLE",
    actor: AuthenticatedAdult,
    familyId: string,
    body: {
      readonly device_id: string;
      readonly expected_version: number;
      readonly step_up_intent_id?: string;
    },
    command: CommandMetadata
  ): Promise<SharedDeviceModeProjection> {
    const now = this.clock.now();
    const input = {
      actor,
      familyId,
      deviceId: body.device_id,
      expectedVersion: body.expected_version,
      command,
      fingerprint: this.digester.fingerprint({ familyId, ...body }),
      now,
      authorize: (role: HouseholdRole) =>
        evaluateHouseholdCommand(
          commandId,
          {
            actorType: "HOUSEHOLD_MEMBER" as const,
            membershipActive: true,
            role,
            authenticatedAt: actor.authenticatedAt
          },
          now
        )
    };
    if (commandId === "IH_SHARED_DEVICE_ENTER_PARENT") {
      return this.repository.enterSharedDeviceParentMode(input);
    }
    if (commandId === "IH_SHARED_DEVICE_EXIT_PARENT") {
      return this.repository.exitSharedDeviceParentMode(input);
    }
    if (body.step_up_intent_id === undefined) {
      throw identityError("AUTH_RECENT_LOGIN_REQUIRED");
    }
    return this.repository.disableSharedDeviceMode({
      ...input,
      stepUpIntentId: body.step_up_intent_id,
      actionDigest: this.digester.digest("step-up:SHARED_DEVICE_DISABLE")
    });
  }

  public enterSharedDeviceParentMode(
    actor: AuthenticatedAdult,
    familyId: string,
    body: { readonly device_id: string; readonly expected_version: number },
    command: CommandMetadata
  ): Promise<SharedDeviceModeProjection> {
    return this.sharedDeviceTransition(
      "IH_SHARED_DEVICE_ENTER_PARENT",
      actor,
      familyId,
      body,
      command
    );
  }

  public exitSharedDeviceParentMode(
    actor: AuthenticatedAdult,
    familyId: string,
    body: { readonly device_id: string; readonly expected_version: number },
    command: CommandMetadata
  ): Promise<SharedDeviceModeProjection> {
    return this.sharedDeviceTransition(
      "IH_SHARED_DEVICE_EXIT_PARENT",
      actor,
      familyId,
      body,
      command
    );
  }

  public disableSharedDeviceMode(
    actor: AuthenticatedAdult,
    familyId: string,
    body: {
      readonly device_id: string;
      readonly expected_version: number;
      readonly step_up_intent_id: string;
    },
    command: CommandMetadata
  ): Promise<SharedDeviceModeProjection> {
    return this.sharedDeviceTransition("IH_SHARED_DEVICE_DISABLE", actor, familyId, body, command);
  }
}

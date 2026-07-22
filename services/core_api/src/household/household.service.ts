import { evaluateHouseholdCommand } from "@active-playbook/authz";
import type {
  AuthenticatedAdult,
  CreateFamilyResult,
  FamilyProjection,
  HouseholdRole
} from "@active-playbook/domain";
import { Inject, Injectable } from "@nestjs/common";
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
}

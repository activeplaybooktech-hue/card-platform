import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  Param,
  Patch,
  Post,
  Req,
  UseInterceptors
} from "@nestjs/common";
import { z } from "zod";
import { identityError } from "../identity/identity.errors.js";
import type { CommandMetadata } from "../identity/identity.ports.js";
import { IdentityService } from "../identity/identity.service.js";
import { HouseholdService } from "./household.service.js";
import { HouseholdTelemetryInterceptor } from "./household.telemetry.interceptor.js";

interface HouseholdRequest {
  readonly correlationId?: string;
  readonly headers: Readonly<Record<string, string | string[] | undefined>>;
}

const uuid = z.uuid();
const displayName = z.string().trim().min(1).max(120);
const createFamilySchema = z.strictObject({ display_name: displayName.optional() });
const updateFamilySchema = z.strictObject({
  display_name: displayName.nullable().optional(),
  expected_version: z.number().int().min(1)
});
const childProfileIds = z
  .array(uuid)
  .refine((values) => new Set(values).size === values.length, "Duplicate child profile");
const createFamilyInviteSchema = z.strictObject({
  recipient: z.string().min(3).max(320),
  requested_role: z.enum(["FAMILY_ADMIN", "CAREGIVER"]),
  child_profile_ids: childProfileIds,
  expires_in_hours: z.number().int().min(1).max(168),
  step_up_intent_id: uuid.optional()
});
const updateFamilyMemberSchema = z.strictObject({
  expected_version: z.number().int().min(1),
  role: z.enum(["FAMILY_ADMIN", "CAREGIVER"]),
  child_profile_ids: childProfileIds,
  step_up_intent_id: uuid.optional()
});
const revokeFamilyMemberSchema = z.strictObject({
  expected_authorization_version: z.number().int().min(1),
  reason_code: z.string().min(1).max(80),
  step_up_intent_id: uuid.optional()
});
const inviteProof = z.string().min(32).max(512);

const commandMetadata = (request: HouseholdRequest): CommandMetadata => {
  const idempotencyKey = request.headers["idempotency-key"];
  const correlationId = request.headers["x-correlation-id"];
  if (
    typeof idempotencyKey !== "string" ||
    idempotencyKey.length < 16 ||
    idempotencyKey.length > 128 ||
    typeof correlationId !== "string" ||
    !uuid.safeParse(correlationId).success
  ) {
    throw identityError("TRACE_CONTEXT_MISSING");
  }
  return { idempotencyKey, correlationId };
};

const requestCorrelationId = (request: HouseholdRequest): string => {
  if (request.correlationId === undefined || !uuid.safeParse(request.correlationId).success) {
    throw identityError("TRACE_CONTEXT_MISSING");
  }
  return request.correlationId;
};

@Controller("v1/families")
@UseInterceptors(HouseholdTelemetryInterceptor)
export class HouseholdController {
  public constructor(
    private readonly identity: IdentityService,
    private readonly household: HouseholdService
  ) {}

  @Post()
  public async createFamily(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = createFamilySchema.parse(body);
    return this.household.createFamily(
      actor,
      parsed.display_name === undefined ? {} : { display_name: parsed.display_name },
      commandMetadata(request)
    );
  }

  @Get(":familyId")
  public async getFamily(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.getFamily(actor, uuid.parse(familyId), requestCorrelationId(request));
  }

  @Patch(":familyId")
  public async updateFamily(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Body() body: unknown,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = updateFamilySchema.parse(body);
    return this.household.updateFamily(
      actor,
      uuid.parse(familyId),
      {
        expected_version: parsed.expected_version,
        ...(parsed.display_name === undefined ? {} : { display_name: parsed.display_name })
      },
      commandMetadata(request)
    );
  }

  @Post(":familyId/invites")
  public async createFamilyInvite(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Body() body: unknown,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.createFamilyInvite(
      actor,
      uuid.parse(familyId),
      createFamilyInviteSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Get(":familyId/members")
  public async listFamilyMembers(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.listFamilyMembers(
      actor,
      uuid.parse(familyId),
      requestCorrelationId(request)
    );
  }

  @Patch(":familyId/members/:memberId")
  public async updateFamilyMember(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Param("memberId") memberId: string,
    @Body() body: unknown,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.updateFamilyMember(
      actor,
      uuid.parse(familyId),
      uuid.parse(memberId),
      updateFamilyMemberSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post(":familyId/members/:memberId/revoke")
  @HttpCode(200)
  public async revokeFamilyMember(
    @Headers("authorization") authorization: string | undefined,
    @Param("familyId") familyId: string,
    @Param("memberId") memberId: string,
    @Body() body: unknown,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.revokeFamilyMember(
      actor,
      uuid.parse(familyId),
      uuid.parse(memberId),
      revokeFamilyMemberSchema.parse(body),
      commandMetadata(request)
    );
  }
}

@Controller("v1/family-invites")
@UseInterceptors(HouseholdTelemetryInterceptor)
export class FamilyInviteController {
  public constructor(
    private readonly identity: IdentityService,
    private readonly household: HouseholdService
  ) {}

  @Get(":inviteId")
  public async getFamilyInvite(
    @Headers("authorization") authorization: string | undefined,
    @Headers("x-invite-proof") proof: string | undefined,
    @Param("inviteId") inviteId: string,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.getFamilyInvite(
      actor,
      uuid.parse(inviteId),
      inviteProof.parse(proof),
      requestCorrelationId(request)
    );
  }

  @Post(":inviteId/accept")
  @HttpCode(200)
  public async acceptFamilyInvite(
    @Headers("authorization") authorization: string | undefined,
    @Headers("x-invite-proof") proof: string | undefined,
    @Param("inviteId") inviteId: string,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.acceptFamilyInvite(
      actor,
      uuid.parse(inviteId),
      inviteProof.parse(proof),
      commandMetadata(request)
    );
  }

  @Post(":inviteId/decline")
  @HttpCode(200)
  public async declineFamilyInvite(
    @Headers("authorization") authorization: string | undefined,
    @Headers("x-invite-proof") proof: string | undefined,
    @Param("inviteId") inviteId: string,
    @Req() request: HouseholdRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.household.declineFamilyInvite(
      actor,
      uuid.parse(inviteId),
      inviteProof.parse(proof),
      commandMetadata(request)
    );
  }
}

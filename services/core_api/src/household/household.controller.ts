import {
  Body,
  Controller,
  Get,
  Headers,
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
}

import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  Inject,
  Param,
  Post,
  Req,
  UseInterceptors
} from "@nestjs/common";
import { z } from "zod";
import { identityError } from "./identity.errors.js";
import type { CommandMetadata } from "./identity.ports.js";
import { IdentityService } from "./identity.service.js";
import { IdentityTelemetryInterceptor } from "./identity.telemetry.interceptor.js";

interface IdentityRequest {
  readonly correlationId?: string;
  readonly headers: Readonly<Record<string, string | string[] | undefined>>;
}

const uuid = z.uuid();
const challengeRequestSchema = z.strictObject({
  purpose: z.enum(["REGISTER", "LOGIN", "RECOVERY", "STEP_UP"]),
  method: z.enum(["PASSKEY", "EMAIL_OTP"]),
  subject: z.string().min(3).max(320)
});
const challengeVerificationSchema = z.strictObject({
  proof: z.string().min(1).max(4096),
  subject: z.string().min(3).max(320).optional()
});
const stepUpIntentSchema = z.strictObject({
  purpose: z.enum([
    "RECOVERY",
    "FACTOR_CHANGE",
    "OWNER_TRANSFER",
    "REVOKE_ALL",
    "MEMBER_CHANGE",
    "CHILD_ARCHIVE",
    "DEVICE_REVOKE",
    "SESSION_REVOKE",
    "SHARED_DEVICE_DISABLE"
  ]),
  return_intent: z.string().min(1).max(500)
});
const factorSchema = z.strictObject({
  factor_type: z.enum(["PASSKEY", "EMAIL_OTP"]),
  step_up_intent_id: uuid,
  expected_version: z.number().int().min(1)
});
const recoverySchema = z.strictObject({
  verification_reference: uuid,
  expected_version: z.number().int().min(1)
});
const revokeSchema = z.strictObject({
  expected_authorization_version: z.number().int().min(1),
  reason_code: z.string().min(1).max(80),
  step_up_intent_id: uuid.optional()
});
const registerDeviceSchema = z.strictObject({
  installation_reference: z.string().min(16).max(256),
  platform: z.enum(["IOS", "ANDROID", "WEB"]),
  app_version: z.string().min(1).max(40),
  display_name: z.string().max(80).nullable().optional(),
  integrity_result_reference: uuid.nullable().optional()
});
const acknowledgeSecurityAlertSchema = z.strictObject({
  expected_version: z.number().int().min(1)
});
const saveAccountPreferencesSchema = z.strictObject({
  text_size: z.enum(["STANDARD", "LARGE"]),
  reduce_motion: z.boolean(),
  captions: z.boolean(),
  language: z.enum(["VI", "EN"]),
  data_saver: z.boolean(),
  expected_version: z.number().int().min(1)
});

const commandMetadata = (request: IdentityRequest): CommandMetadata => {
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

const correlationId = (request: IdentityRequest): string => {
  const value = request.correlationId;
  if (value === undefined || !uuid.safeParse(value).success) {
    throw identityError("TRACE_CONTEXT_MISSING");
  }
  return value;
};

@Controller("v1")
@UseInterceptors(IdentityTelemetryInterceptor)
export class IdentityController {
  public constructor(@Inject(IdentityService) private readonly identity: IdentityService) {}

  @Get("me")
  public async getCurrentAdult(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.getCurrentAdult(actor, correlationId(request));
  }

  @Get("me/permissions")
  public async getCurrentPermissions(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.getCurrentPermissions(actor, correlationId(request));
  }

  @Get("me/families")
  public async listCurrentAdultFamilies(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.listCurrentAdultFamilies(actor, correlationId(request));
  }

  @Post("auth/challenges")
  @HttpCode(202)
  public requestChallenge(@Body() body: unknown, @Req() request: IdentityRequest) {
    return this.identity.requestChallenge(
      challengeRequestSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post("auth/challenges/:challengeId/verify")
  @HttpCode(200)
  public verifyChallenge(
    @Param("challengeId") challengeId: string,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const parsed = challengeVerificationSchema.parse(body);
    return this.identity.verifyChallenge(
      uuid.parse(challengeId),
      {
        proof: parsed.proof,
        ...(parsed.subject === undefined ? {} : { subject: parsed.subject })
      },
      commandMetadata(request)
    );
  }

  @Post("auth/step-up-intents")
  @HttpCode(201)
  public async createStepUpIntent(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.createStepUpIntent(
      actor,
      stepUpIntentSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post("me/authentication-factors")
  @HttpCode(201)
  public async addAuthenticationFactor(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.addAuthenticationFactor(
      actor,
      factorSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post("account-recovery/:recoveryId/complete")
  @HttpCode(200)
  public completeRecovery(
    @Param("recoveryId") recoveryId: string,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    return this.identity.completeRecovery(
      uuid.parse(recoveryId),
      recoverySchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post("me/sessions/current/revoke")
  @HttpCode(200)
  public async revokeCurrentSession(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.revokeCurrentSession(actor, commandMetadata(request));
  }

  @Get("me/devices")
  public async listCurrentAdultDevices(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.listCurrentAdultDevices(actor, correlationId(request));
  }

  @Post("me/devices")
  @HttpCode(201)
  public async registerCurrentAdultDevice(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = registerDeviceSchema.parse(body);
    return this.identity.registerCurrentAdultDevice(
      actor,
      {
        installation_reference: parsed.installation_reference,
        platform: parsed.platform,
        app_version: parsed.app_version,
        ...(parsed.display_name === undefined ? {} : { display_name: parsed.display_name }),
        ...(parsed.integrity_result_reference === undefined
          ? {}
          : { integrity_result_reference: parsed.integrity_result_reference })
      },
      commandMetadata(request)
    );
  }

  @Post("me/devices/:deviceId/revoke")
  @HttpCode(200)
  public async revokeCurrentAdultDevice(
    @Headers("authorization") authorization: string | undefined,
    @Param("deviceId") deviceId: string,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = revokeSchema.parse(body);
    return this.identity.revokeCurrentAdultDevice(
      actor,
      uuid.parse(deviceId),
      {
        expected_authorization_version: parsed.expected_authorization_version,
        reason_code: parsed.reason_code,
        ...(parsed.step_up_intent_id === undefined
          ? {}
          : { step_up_intent_id: parsed.step_up_intent_id })
      },
      commandMetadata(request)
    );
  }

  @Get("me/sessions")
  public async listCurrentAdultSessions(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.listCurrentAdultSessions(actor, correlationId(request));
  }

  @Get("me/security-alerts/:alertId")
  public async getSecurityAlert(
    @Headers("authorization") authorization: string | undefined,
    @Param("alertId") alertId: string,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.getSecurityAlert(actor, uuid.parse(alertId), correlationId(request));
  }

  @Post("me/security-alerts/:alertId/acknowledge")
  @HttpCode(200)
  public async acknowledgeSecurityAlert(
    @Headers("authorization") authorization: string | undefined,
    @Param("alertId") alertId: string,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.acknowledgeSecurityAlert(
      actor,
      uuid.parse(alertId),
      acknowledgeSecurityAlertSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Get("me/preferences")
  public async getAccountPreferences(
    @Headers("authorization") authorization: string | undefined,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.getAccountPreferences(actor, correlationId(request));
  }

  @Post("me/preferences")
  @HttpCode(200)
  public async saveAccountPreferences(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    return this.identity.saveAccountPreferences(
      actor,
      saveAccountPreferencesSchema.parse(body),
      commandMetadata(request)
    );
  }

  @Post("me/sessions/:sessionId/revoke")
  @HttpCode(200)
  public async revokeCurrentAdultSession(
    @Headers("authorization") authorization: string | undefined,
    @Param("sessionId") sessionId: string,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = revokeSchema.parse(body);
    return this.identity.revokeCurrentAdultSession(
      actor,
      uuid.parse(sessionId),
      {
        expected_authorization_version: parsed.expected_authorization_version,
        reason_code: parsed.reason_code,
        ...(parsed.step_up_intent_id === undefined
          ? {}
          : { step_up_intent_id: parsed.step_up_intent_id })
      },
      commandMetadata(request)
    );
  }

  @Post("me/sessions/revoke-all")
  @HttpCode(200)
  public async revokeAllSessions(
    @Headers("authorization") authorization: string | undefined,
    @Body() body: unknown,
    @Req() request: IdentityRequest
  ) {
    const actor = await this.identity.authenticate(authorization);
    const parsed = revokeSchema.parse(body);
    return this.identity.revokeAllSessions(
      actor,
      {
        expected_authorization_version: parsed.expected_authorization_version,
        reason_code: parsed.reason_code,
        ...(parsed.step_up_intent_id === undefined
          ? {}
          : { step_up_intent_id: parsed.step_up_intent_id })
      },
      commandMetadata(request)
    );
  }
}

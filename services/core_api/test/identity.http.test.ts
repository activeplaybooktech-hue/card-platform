import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { Test } from "@nestjs/testing";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AppModule } from "../src/app.module.js";
import { IdentityService } from "../src/identity/identity.service.js";

const correlationId = "60000000-0000-4000-8000-000000000010";
const accountId = "20000000-0000-4000-8000-000000000010";
const sessionId = "30000000-0000-4000-8000-000000000010";
const challengeId = "10000000-0000-4000-8000-000000000010";
const actor = {
  accountId,
  sessionId,
  authenticatedAt: new Date("2026-07-22T10:00:00.000Z"),
  authorizationVersion: 1
};

describe("Identity HTTP contract seam", () => {
  let application: NestFastifyApplication;
  const identity = {
    authenticate: vi.fn(() => Promise.resolve(actor)),
    getCurrentAdult: vi.fn(() =>
      Promise.resolve({
        account_id: accountId,
        display_name: null,
        locale: "vi-VN",
        status: "ACTIVE",
        authorization_version: 1,
        version: 1
      })
    ),
    getCurrentPermissions: vi.fn(() =>
      Promise.resolve({
        policy_version: "IH-SEC-1.0.0",
        permissions: []
      })
    ),
    listCurrentAdultFamilies: vi.fn(() => Promise.resolve([])),
    requestChallenge: vi.fn(() =>
      Promise.resolve({
        challenge_id: challengeId,
        expires_at: "2026-07-22T10:10:00.000Z",
        accepted: true
      })
    )
  };

  beforeEach(async () => {
    vi.clearAllMocks();
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(IdentityService)
      .useValue(identity)
      .compile();
    application = module.createNestApplication<NestFastifyApplication>(new FastifyAdapter());
    await application.init();
    await application.getHttpAdapter().getInstance().ready();
  });

  afterEach(async () => {
    await application.close();
  });

  it("requires caller-supplied idempotency and correlation headers for POST commands", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/auth/challenges",
      payload: { purpose: "LOGIN", method: "EMAIL_OTP", subject: "adult@example.test" }
    });

    expect(response.statusCode).toBe(400);
    expect(response.headers["x-correlation-id"]).toBeTypeOf("string");
    expect(response.json()).toMatchObject({
      code: "TRACE_CONTEXT_MISSING",
      correlation_id: response.headers["x-correlation-id"]
    });
    expect(identity.requestChallenge).not.toHaveBeenCalled();
  });

  it("rejects an invalid caller correlation while returning a valid server trace", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/auth/challenges",
      headers: {
        "idempotency-key": "http-test-key-0000000002",
        "x-correlation-id": "not-a-uuid"
      },
      payload: { purpose: "LOGIN", method: "EMAIL_OTP", subject: "adult@example.test" }
    });

    expect(response.statusCode).toBe(400);
    expect(response.headers["x-correlation-id"]).toMatch(
      /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/u
    );
    expect(response.json()).toMatchObject({
      code: "TRACE_CONTEXT_MISSING",
      correlation_id: response.headers["x-correlation-id"]
    });
    expect(identity.requestChallenge).not.toHaveBeenCalled();
  });

  it("returns the uniform non-enumerating challenge acknowledgement", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/auth/challenges",
      headers: {
        "idempotency-key": "http-test-key-0000000001",
        "x-correlation-id": correlationId
      },
      payload: { purpose: "LOGIN", method: "EMAIL_OTP", subject: "adult@example.test" }
    });

    expect(response.statusCode).toBe(202);
    expect(response.headers["x-correlation-id"]).toBe(correlationId);
    expect(response.json()).toEqual({
      challenge_id: challengeId,
      expires_at: "2026-07-22T10:10:00.000Z",
      accepted: true
    });
    expect(identity.requestChallenge).toHaveBeenCalledWith(
      { purpose: "LOGIN", method: "EMAIL_OTP", subject: "adult@example.test" },
      { idempotencyKey: "http-test-key-0000000001", correlationId }
    );
  });

  it.each([
    ["/v1/me", "getCurrentAdult"],
    ["/v1/me/permissions", "getCurrentPermissions"],
    ["/v1/me/families", "listCurrentAdultFamilies"]
  ] as const)("exposes the approved authenticated GET projection at %s", async (url, method) => {
    const response = await application.inject({
      method: "GET",
      url,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });

    expect(response.statusCode).toBe(200);
    expect(response.headers["x-correlation-id"]).toBe(correlationId);
    expect(identity.authenticate).toHaveBeenCalledWith("Bearer synthetic-token");
    if (method === "getCurrentAdult") {
      expect(identity.getCurrentAdult).toHaveBeenCalledWith(actor, correlationId);
    } else if (method === "getCurrentPermissions") {
      expect(identity.getCurrentPermissions).toHaveBeenCalledWith(actor, correlationId);
    } else {
      expect(identity.listCurrentAdultFamilies).toHaveBeenCalledWith(actor, correlationId);
    }
  });
});

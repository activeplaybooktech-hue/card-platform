import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { Test } from "@nestjs/testing";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AppModule } from "../src/app.module.js";
import { IdentityService } from "../src/identity/identity.service.js";

const correlationId = "60000000-0000-4000-8000-000000000010";
const accountId = "20000000-0000-4000-8000-000000000010";
const sessionId = "30000000-0000-4000-8000-000000000010";
const challengeId = "10000000-0000-4000-8000-000000000010";
const deviceId = "70000000-0000-4000-8000-000000000010";
const alertId = "71000000-0000-4000-8000-000000000010";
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
    listCurrentAdultDevices: vi.fn(() =>
      Promise.resolve([
        {
          device_id: deviceId,
          display_name: null,
          platform: "ANDROID",
          app_version: "1.0.0",
          trust_state: "UNTRUSTED",
          last_seen_at: "2026-07-22T10:00:00.000Z",
          version: 1,
          authorization_version: 1
        }
      ])
    ),
    registerCurrentAdultDevice: vi.fn(() =>
      Promise.resolve({
        device_id: deviceId,
        display_name: null,
        platform: "ANDROID",
        app_version: "1.0.0",
        trust_state: "UNTRUSTED",
        last_seen_at: "2026-07-22T10:00:00.000Z",
        version: 1,
        authorization_version: 1
      })
    ),
    revokeCurrentAdultDevice: vi.fn(() =>
      Promise.resolve({ resource_id: deviceId, version: 2, authorization_version: 2 })
    ),
    listCurrentAdultSessions: vi.fn(() =>
      Promise.resolve([
        {
          session_id: sessionId,
          device_id: deviceId,
          state: "ACTIVE",
          issued_at: "2026-07-22T09:00:00.000Z",
          last_seen_at: "2026-07-22T10:00:00.000Z",
          expires_at: "2026-07-22T11:00:00.000Z",
          version: 1,
          authorization_version: 1
        }
      ])
    ),
    revokeCurrentAdultSession: vi.fn(() =>
      Promise.resolve({ resource_id: sessionId, version: 2, authorization_version: 2 })
    ),
    getSecurityAlert: vi.fn(() =>
      Promise.resolve({
        alert_id: alertId,
        alert_type: "NEW_DEVICE",
        channel: "IN_APP",
        device_id: deviceId,
        device_platform: "ANDROID",
        occurred_at: "2026-07-22T09:59:00.000Z",
        observed_at: "2026-07-22T10:00:00.000Z",
        seen_at: null,
        status: "UNREAD",
        access: "MANAGE",
        version: 1
      })
    ),
    acknowledgeSecurityAlert: vi.fn(() =>
      Promise.resolve({
        alert_id: alertId,
        alert_type: "NEW_DEVICE",
        channel: "IN_APP",
        device_id: deviceId,
        device_platform: "ANDROID",
        occurred_at: "2026-07-22T09:59:00.000Z",
        observed_at: "2026-07-22T10:00:00.000Z",
        seen_at: "2026-07-22T10:01:00.000Z",
        status: "ACKNOWLEDGED",
        access: "MANAGE",
        version: 2
      })
    ),
    getAccountPreferences: vi.fn(() =>
      Promise.resolve({
        text_size: "STANDARD",
        reduce_motion: false,
        captions: true,
        language: "VI",
        data_saver: true,
        access: "MANAGE",
        version: 1
      })
    ),
    saveAccountPreferences: vi.fn(() =>
      Promise.resolve({
        text_size: "LARGE",
        reduce_motion: true,
        captions: true,
        language: "EN",
        data_saver: true,
        access: "MANAGE",
        version: 2
      })
    ),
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

  it("routes the in-app NEW_DEVICE alert read and acknowledge contract", async () => {
    const read = await application.inject({
      method: "GET",
      url: `/v1/me/security-alerts/${alertId}`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });
    const acknowledged = await application.inject({
      method: "POST",
      url: `/v1/me/security-alerts/${alertId}/acknowledge`,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "security-alert-http-key-0001",
        "x-correlation-id": correlationId
      },
      payload: { expected_version: 1 }
    });

    expect(read.statusCode).toBe(200);
    expect(read.json()).toMatchObject({ alert_type: "NEW_DEVICE", channel: "IN_APP" });
    expect(acknowledged.statusCode).toBe(200);
    expect(acknowledged.json()).toMatchObject({ status: "ACKNOWLEDGED", version: 2 });
    expect(identity.getSecurityAlert).toHaveBeenCalledWith(actor, alertId, correlationId);
    expect(identity.acknowledgeSecurityAlert).toHaveBeenCalledWith(
      actor,
      alertId,
      { expected_version: 1 },
      { idempotencyKey: "security-alert-http-key-0001", correlationId }
    );
  });

  it("routes account-synced accessibility and data-saver preferences", async () => {
    const read = await application.inject({
      method: "GET",
      url: "/v1/me/preferences",
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });
    const payload = {
      text_size: "LARGE",
      reduce_motion: true,
      captions: true,
      language: "EN",
      data_saver: true,
      expected_version: 1
    };
    const saved = await application.inject({
      method: "POST",
      url: "/v1/me/preferences",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "preferences-http-key-0001",
        "x-correlation-id": correlationId
      },
      payload
    });

    expect(read.statusCode).toBe(200);
    expect(read.json()).toMatchObject({ text_size: "STANDARD", version: 1 });
    expect(saved.statusCode).toBe(200);
    expect(saved.json()).toMatchObject({ text_size: "LARGE", version: 2 });
    expect(identity.getAccountPreferences).toHaveBeenCalledWith(actor, correlationId);
    expect(identity.saveAccountPreferences).toHaveBeenCalledWith(actor, payload, {
      idempotencyKey: "preferences-http-key-0001",
      correlationId
    });
  });

  it.each([
    ["/v1/me/devices", "listCurrentAdultDevices"],
    ["/v1/me/sessions", "listCurrentAdultSessions"]
  ] as const)("exposes the minimal security projection at %s", async (url, method) => {
    const response = await application.inject({
      method: "GET",
      url,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });

    expect(response.statusCode).toBe(200);
    expect(response.headers["x-correlation-id"]).toBe(correlationId);
    if (method === "listCurrentAdultDevices") {
      expect(identity.listCurrentAdultDevices).toHaveBeenCalledWith(actor, correlationId);
    } else {
      expect(identity.listCurrentAdultSessions).toHaveBeenCalledWith(actor, correlationId);
    }
  });

  it("registers a provider-neutral device with the required command headers", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/me/devices",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "http-device-register-000001",
        "x-correlation-id": correlationId
      },
      payload: {
        installation_reference: "synthetic-installation-reference-0001",
        platform: "ANDROID",
        app_version: "1.0.0",
        integrity_result_reference: "80000000-0000-4000-8000-000000000010"
      }
    });

    expect(response.statusCode).toBe(201);
    expect(response.json()).toMatchObject({
      device_id: deviceId,
      trust_state: "UNTRUSTED",
      authorization_version: 1
    });
    expect(identity.registerCurrentAdultDevice).toHaveBeenCalledWith(
      actor,
      {
        installation_reference: "synthetic-installation-reference-0001",
        platform: "ANDROID",
        app_version: "1.0.0",
        integrity_result_reference: "80000000-0000-4000-8000-000000000010"
      },
      { idempotencyKey: "http-device-register-000001", correlationId }
    );
  });

  it("rejects forbidden device metadata before the service boundary", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/me/devices",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "http-device-register-000002",
        "x-correlation-id": correlationId
      },
      payload: {
        installation_reference: "synthetic-installation-reference-0002",
        platform: "ANDROID",
        app_version: "1.0.0",
        ip_address: "192.0.2.10",
        precise_location: { latitude: 0, longitude: 0 },
        camera_frame: "not-allowed",
        raw_integrity_token: "not-allowed"
      }
    });

    expect(response.statusCode).toBe(400);
    expect(identity.registerCurrentAdultDevice).not.toHaveBeenCalled();
  });

  it.each([
    ["/v1/me/devices/70000000-0000-4000-8000-000000000010/revoke", "revokeCurrentAdultDevice"],
    ["/v1/me/sessions/30000000-0000-4000-8000-000000000010/revoke", "revokeCurrentAdultSession"]
  ] as const)("validates and dispatches the revoke command at %s", async (url, method) => {
    const response = await application.inject({
      method: "POST",
      url,
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": `http-${method}-000001`,
        "x-correlation-id": correlationId
      },
      payload: { expected_authorization_version: 1, reason_code: "USER_REQUEST" }
    });

    expect(response.statusCode).toBe(200);
    const expectedBody = {
      expected_authorization_version: 1,
      reason_code: "USER_REQUEST"
    };
    const expectedMetadata = {
      idempotencyKey: `http-${method}-000001`,
      correlationId
    };
    if (method === "revokeCurrentAdultDevice") {
      expect(identity.revokeCurrentAdultDevice).toHaveBeenCalledWith(
        actor,
        deviceId,
        expectedBody,
        expectedMetadata
      );
    } else {
      expect(identity.revokeCurrentAdultSession).toHaveBeenCalledWith(
        actor,
        sessionId,
        expectedBody,
        expectedMetadata
      );
    }
  });
});

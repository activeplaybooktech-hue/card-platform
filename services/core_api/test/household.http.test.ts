import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { Test } from "@nestjs/testing";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AppModule } from "../src/app.module.js";
import { HouseholdService } from "../src/household/household.service.js";
import { IdentityService } from "../src/identity/identity.service.js";

const correlationId = "60000000-0000-4000-8000-000000000022";
const familyId = "70000000-0000-4000-8000-000000000022";
const actor = {
  accountId: "20000000-0000-4000-8000-000000000022",
  sessionId: "30000000-0000-4000-8000-000000000022",
  authenticatedAt: new Date("2026-07-22T10:00:00.000Z"),
  authorizationVersion: 1
};
const family = {
  family_id: familyId,
  display_name: "Gia đình thử nghiệm",
  role: "ACCOUNT_OWNER" as const,
  owner_account_id: actor.accountId,
  version: 1,
  authorization_version: 1
};

describe("Household HTTP contract seam", () => {
  let application: NestFastifyApplication;
  const identity = { authenticate: vi.fn(() => Promise.resolve(actor)) };
  const household = {
    createFamily: vi.fn(() => Promise.resolve({ family_id: familyId })),
    getFamily: vi.fn(() => Promise.resolve(family)),
    updateFamily: vi.fn(() => Promise.resolve({ ...family, version: 2 }))
  };

  beforeEach(async () => {
    vi.clearAllMocks();
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(IdentityService)
      .useValue(identity)
      .overrideProvider(HouseholdService)
      .useValue(household)
      .compile();
    application = module.createNestApplication<NestFastifyApplication>(new FastifyAdapter());
    await application.init();
    await application.getHttpAdapter().getInstance().ready();
  });

  afterEach(async () => {
    await application.close();
  });

  it("creates a Household through the released POST contract", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/families",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "household-http-key-0001",
        "x-correlation-id": correlationId
      },
      payload: { display_name: family.display_name }
    });

    expect(response.statusCode).toBe(201);
    expect(response.headers["x-correlation-id"]).toBe(correlationId);
    expect(response.json()).toEqual({ family_id: familyId });
    expect(household.createFamily).toHaveBeenCalledWith(
      actor,
      { display_name: family.display_name },
      { idempotencyKey: "household-http-key-0001", correlationId }
    );
  });

  it("returns the authorized Household projection", async () => {
    const response = await application.inject({
      method: "GET",
      url: `/v1/families/${familyId}`,
      headers: { authorization: "Bearer synthetic-token", "x-correlation-id": correlationId }
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual(family);
    expect(household.getFamily).toHaveBeenCalledWith(actor, familyId, correlationId);
  });

  it("requires idempotency and caller correlation headers for PATCH", async () => {
    const response = await application.inject({
      method: "PATCH",
      url: `/v1/families/${familyId}`,
      headers: { authorization: "Bearer synthetic-token" },
      payload: { display_name: "Tên mới", expected_version: 1 }
    });

    expect(response.statusCode).toBe(400);
    expect(response.json()).toMatchObject({ code: "TRACE_CONTEXT_MISSING" });
    expect(household.updateFamily).not.toHaveBeenCalled();
  });

  it("rejects undeclared Household fields before the service boundary", async () => {
    const response = await application.inject({
      method: "POST",
      url: "/v1/families",
      headers: {
        authorization: "Bearer synthetic-token",
        "idempotency-key": "household-http-key-0002",
        "x-correlation-id": correlationId
      },
      payload: { display_name: family.display_name, owner_account_id: actor.accountId }
    });

    expect(response.statusCode).toBe(400);
    expect(household.createFamily).not.toHaveBeenCalled();
  });
});

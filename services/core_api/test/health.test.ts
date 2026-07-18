import { Test } from "@nestjs/testing";
import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { AppModule } from "../src/app.module.js";

describe("Core API technical probes", () => {
  let application: NestFastifyApplication;

  beforeEach(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] }).compile();
    application = module.createNestApplication<NestFastifyApplication>(new FastifyAdapter());
    await application.init();
    await application.getHttpAdapter().getInstance().ready();
  });

  afterEach(async () => {
    await application.close();
  });

  it.each([
    ["/health", "ok"],
    ["/ready", "ready"]
  ])("returns a local %s response with correlation", async (path, status) => {
    const response = await application.inject({ method: "GET", url: path });

    expect(response.statusCode).toBe(200);
    expect(response.headers["x-correlation-id"]).toBeTypeOf("string");
    expect(response.json()).toEqual({ status, service: "core-api" });
  });

  it("does not expose a business route", async () => {
    const response = await application.inject({ method: "POST", url: "/households" });
    expect(response.statusCode).toBe(404);
  });
});

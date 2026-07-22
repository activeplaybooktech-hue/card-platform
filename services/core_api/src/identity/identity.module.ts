import { Module } from "@nestjs/common";
import { APP_FILTER } from "@nestjs/core";
import { randomBytes } from "node:crypto";
import { readLocalEnvironment } from "../config.js";
import { HmacIdentityDigester } from "./identity.crypto.js";
import { IdentityController } from "./identity.controller.js";
import { IdentityExceptionFilter } from "./identity.filter.js";
import {
  IDENTITY_CLOCK,
  IDENTITY_DIGESTER,
  IDENTITY_PROVIDER_REGISTRY,
  IDENTITY_REPOSITORY,
  type IdentityClock,
  type IdentityDigester
} from "./identity.ports.js";
import { createIdentityProviderRegistry } from "./identity.provider-registry.js";
import {
  PostgresIdentityRepository,
  UnavailableIdentityRepository
} from "./identity.repository.js";
import { IdentityService } from "./identity.service.js";
import { IdentityTelemetryInterceptor } from "./identity.telemetry.interceptor.js";

const environment = readLocalEnvironment();

@Module({
  controllers: [IdentityController],
  providers: [
    IdentityService,
    IdentityTelemetryInterceptor,
    {
      provide: IDENTITY_CLOCK,
      useValue: { now: () => new Date() } satisfies IdentityClock
    },
    {
      provide: IDENTITY_DIGESTER,
      useFactory: (): IdentityDigester => {
        if (
          environment.AP_DATABASE_URL !== undefined &&
          environment.AP_IDENTITY_DIGEST_SECRET === undefined
        ) {
          throw new Error(
            "AP_IDENTITY_DIGEST_SECRET is required when AP_DATABASE_URL is configured"
          );
        }
        return new HmacIdentityDigester(
          environment.AP_IDENTITY_DIGEST_SECRET ?? randomBytes(32).toString("hex")
        );
      }
    },
    {
      provide: IDENTITY_REPOSITORY,
      inject: [IDENTITY_DIGESTER],
      useFactory: (digester: IdentityDigester) =>
        environment.AP_DATABASE_URL === undefined
          ? new UnavailableIdentityRepository()
          : new PostgresIdentityRepository(environment.AP_DATABASE_URL, digester)
    },
    {
      provide: IDENTITY_PROVIDER_REGISTRY,
      inject: [IDENTITY_DIGESTER, IDENTITY_CLOCK],
      useFactory: (digester: IdentityDigester, clock: IdentityClock) =>
        createIdentityProviderRegistry(environment, digester, clock)
    },
    { provide: APP_FILTER, useClass: IdentityExceptionFilter }
  ],
  exports: [
    IdentityService,
    IDENTITY_REPOSITORY,
    IDENTITY_PROVIDER_REGISTRY,
    IDENTITY_CLOCK,
    IDENTITY_DIGESTER
  ]
})
// NestJS uses the decorated class itself as the module registration token.
// eslint-disable-next-line @typescript-eslint/no-extraneous-class
export class IdentityModule {}

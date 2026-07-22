import { Module } from "@nestjs/common";
import { readLocalEnvironment } from "../config.js";
import { IdentityModule } from "../identity/identity.module.js";
import { IDENTITY_DIGESTER, type IdentityDigester } from "../identity/identity.ports.js";
import {
  FamilyInviteController,
  HouseholdController,
  LegacyChildProfileController
} from "./household.controller.js";
import { HOUSEHOLD_REPOSITORY } from "./household.ports.js";
import {
  PostgresHouseholdRepository,
  UnavailableHouseholdRepository
} from "./household.repository.js";
import { HouseholdService } from "./household.service.js";
import { HouseholdTelemetryInterceptor } from "./household.telemetry.interceptor.js";

const environment = readLocalEnvironment();

@Module({
  imports: [IdentityModule],
  controllers: [HouseholdController, FamilyInviteController, LegacyChildProfileController],
  providers: [
    HouseholdService,
    HouseholdTelemetryInterceptor,
    {
      provide: HOUSEHOLD_REPOSITORY,
      inject: [IDENTITY_DIGESTER],
      useFactory: (digester: IdentityDigester) =>
        environment.AP_DATABASE_URL === undefined
          ? new UnavailableHouseholdRepository()
          : new PostgresHouseholdRepository(environment.AP_DATABASE_URL, digester)
    }
  ],
  exports: [HouseholdService, HOUSEHOLD_REPOSITORY]
})
// NestJS uses the decorated class itself as the module registration token.
// eslint-disable-next-line @typescript-eslint/no-extraneous-class
export class HouseholdModule {}

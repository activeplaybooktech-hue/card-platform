import { Module } from "@nestjs/common";
import { APP_INTERCEPTOR } from "@nestjs/core";
import { CorrelationInterceptor } from "./correlation.interceptor.js";
import { HealthController } from "./health.controller.js";
import { HouseholdModule } from "./household/household.module.js";
import { IdentityModule } from "./identity/identity.module.js";

@Module({
  imports: [IdentityModule, HouseholdModule],
  controllers: [HealthController],
  providers: [{ provide: APP_INTERCEPTOR, useClass: CorrelationInterceptor }]
})
// NestJS uses the decorated class itself as the module registration token.
// eslint-disable-next-line @typescript-eslint/no-extraneous-class
export class AppModule {}

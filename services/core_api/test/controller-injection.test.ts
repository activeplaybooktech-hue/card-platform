import "reflect-metadata";
import { Test } from "@nestjs/testing";
import { afterEach, describe, expect, it } from "vitest";
import {
  FamilyInviteController,
  HouseholdController,
  LegacyChildProfileController
} from "../src/household/household.controller.js";
import { HouseholdService } from "../src/household/household.service.js";
import { IdentityController } from "../src/identity/identity.controller.js";
import { IdentityService } from "../src/identity/identity.service.js";

const controllers = [
  IdentityController,
  HouseholdController,
  FamilyInviteController,
  LegacyChildProfileController
] as const;

const designParameterTypesMetadata = "design:paramtypes";
const reflectedParameterTypes = new Map<object, unknown>();

afterEach(() => {
  for (const controller of controllers) {
    const previous = reflectedParameterTypes.get(controller);
    if (previous === undefined) {
      Reflect.deleteMetadata(designParameterTypesMetadata, controller);
    } else {
      Reflect.defineMetadata(designParameterTypesMetadata, previous, controller);
    }
  }
  reflectedParameterTypes.clear();
});

describe("Core API controller injection in the tsx development runtime", () => {
  it("uses explicit tokens when TypeScript design metadata is unavailable", async () => {
    for (const controller of controllers) {
      reflectedParameterTypes.set(
        controller,
        Reflect.getMetadata(designParameterTypesMetadata, controller)
      );
      Reflect.deleteMetadata(designParameterTypesMetadata, controller);
    }

    const identity = {};
    const household = {};
    const module = await Test.createTestingModule({
      controllers: [...controllers],
      providers: [
        { provide: IdentityService, useValue: identity },
        { provide: HouseholdService, useValue: household }
      ]
    }).compile();

    expect(Reflect.get(module.get(IdentityController), "identity")).toBe(identity);

    for (const controller of [
      HouseholdController,
      FamilyInviteController,
      LegacyChildProfileController
    ]) {
      const instance = module.get(controller);
      expect(Reflect.get(instance, "identity")).toBe(identity);
      expect(Reflect.get(instance, "household")).toBe(household);
    }

    await module.close();
  });
});

import { describe, expect, it } from "vitest";
import { fakeSmokeActivity } from "../src/activities.js";

describe("fake smoke activity", () => {
  it("uses only an explicitly synthetic fixture", async () => {
    await expect(
      fakeSmokeActivity({
        fixtureMarker: "SYNTHETIC_NON_PRODUCTION",
        message: "hello"
      })
    ).resolves.toBe("smoke:hello");
  });
});

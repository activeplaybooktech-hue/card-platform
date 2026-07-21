import { describe, expect, it } from "vitest";
import { FixedClock, SYNTHETIC_FIXTURE_MARKER } from "../src/index.js";

describe("test foundation", () => {
  it("returns a defensive copy from the fixed clock", () => {
    const clock = new FixedClock(new Date("2026-07-17T00:00:00.000Z"));
    const first = clock.now();
    first.setUTCFullYear(2030);
    expect(clock.now().toISOString()).toBe("2026-07-17T00:00:00.000Z");
  });

  it("exposes the mandatory synthetic marker", () => {
    expect(SYNTHETIC_FIXTURE_MARKER).toBe("SYNTHETIC_NON_PRODUCTION");
  });
});

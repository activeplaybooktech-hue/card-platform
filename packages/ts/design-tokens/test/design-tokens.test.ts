import { describe, expect, it } from "vitest";
import { activePlaybookTokens, tokenEntries } from "../src/index.js";

describe("generated design tokens", () => {
  it("retains the canonical version and unique sorted paths", () => {
    const paths = tokenEntries.map(({ path }) => path);
    expect(activePlaybookTokens.version).toBe("1.1.0");
    expect(paths).toEqual([...new Set(paths)].sort((left, right) => left.localeCompare(right)));
  });
});

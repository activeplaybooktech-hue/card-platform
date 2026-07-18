import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

describe("local environment boundary", () => {
  it("contains no production URL or credential value", async () => {
    const example = await readFile(resolve(process.cwd(), ".env.example"), "utf8");

    expect(example).not.toMatch(/https:\/\/(?!127\.0\.0\.1|localhost)/u);
    expect(example).not.toMatch(/service[_-]?role|api[_-]?key|password\s*=/iu);
    expect(example).toContain("APP_ENV=local");
  });
});

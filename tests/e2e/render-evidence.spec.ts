import { expect, test } from "@playwright/test";
import { mkdir } from "node:fs/promises";
import { resolve } from "node:path";

const viewports = [
  { label: "390x844", width: 390, height: 844 },
  { label: "1280x800", width: 1280, height: 800 },
  { label: "1440x1024", width: 1440, height: 1024 }
] as const;

const screens = [
  { id: "O-001", url: "http://127.0.0.1:3002/mock-login" },
  { id: "O-002", url: "http://127.0.0.1:3002" },
  { id: "SCREEN-PUBLIC-WEB-SHELL", url: "http://127.0.0.1:3003" }
] as const;

const states = ["DEFAULT", "READ_ONLY", "REDUCED_MOTION", "LARGE_TEXT"] as const;

test("render deterministic technical evidence from runnable web source", async ({ page }) => {
  test.setTimeout(180_000);

  for (const screen of screens) {
    const outputDirectory = resolve(process.cwd(), "design/screens/bootstrap", screen.id);
    await mkdir(outputDirectory, { recursive: true });

    for (const viewport of viewports) {
      await page.setViewportSize(viewport);

      for (const state of states) {
        await page.emulateMedia({
          reducedMotion: state === "REDUCED_MOTION" ? "reduce" : "no-preference"
        });
        await page.goto(screen.url, { waitUntil: "networkidle" });
        await page.evaluate(async (largeText) => {
          if (largeText) {
            document.documentElement.style.fontSize = "125%";
          }
          await document.fonts.ready;
        }, state === "LARGE_TEXT");
        const layout = await page.evaluate(() => ({
          clientWidth: document.documentElement.clientWidth,
          scrollWidth: document.documentElement.scrollWidth
        }));
        expect(
          layout.scrollWidth,
          `${screen.id} ${state} at ${viewport.label} must not overflow horizontally`
        ).toBeLessThanOrEqual(layout.clientWidth);
        await page.screenshot({
          path: resolve(outputDirectory, `${screen.id}__${state}__${viewport.label}__v1.png`),
          animations: "disabled",
          caret: "hide",
          fullPage: false
        });
      }
    }
  }
});

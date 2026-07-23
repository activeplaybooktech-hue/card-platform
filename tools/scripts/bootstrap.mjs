import { existsSync } from "node:fs";
import { run } from "./process.mjs";

const packageManager = process.platform === "win32" ? "pnpm.cmd" : "pnpm";
const flutter = process.platform === "win32" ? "flutter.bat" : "flutter";

await run("node", ["tools/scripts/doctor.mjs"]);
if (existsSync("pnpm-lock.yaml")) {
  await run(packageManager, ["install", "--frozen-lockfile"]);
} else {
  await run(packageManager, ["install", "--lockfile-only"]);
  if (!existsSync("pnpm-lock.yaml")) {
    throw new Error("pnpm did not create pnpm-lock.yaml");
  }
  await run(packageManager, ["install", "--frozen-lockfile"]);
}
await run(flutter, ["pub", "get"]);
await run(flutter, ["pub", "get"], { cwd: "prototypes/ownership-entitlement" });
await run(packageManager, ["generate:check"]);

console.log("Bootstrap complete. Playwright browsers are installed separately with:");
console.log("  pnpm exec playwright install chromium");

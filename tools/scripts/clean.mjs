import { existsSync, rmSync } from "node:fs";
import { isAbsolute, relative, resolve, sep } from "node:path";

const root = resolve(process.cwd());
const dryRun = process.argv.includes("--dry-run");
const targets = [
  ".turbo",
  "coverage",
  "playwright-report",
  "test-results",
  "apps/family_mobile/build",
  "apps/operator_web/.next",
  "apps/operator_web/storybook-static",
  "apps/public_web/.next",
  "services/core_api/dist",
  "temporal/dist"
];

function assertContained(target) {
  const absolute = resolve(root, target);
  const rel = relative(root, absolute);
  if (isAbsolute(rel) || rel === "" || rel.startsWith(`..${sep}`) || rel === "..") {
    throw new Error(`Refusing unsafe clean target: ${target}`);
  }
  return absolute;
}

for (const target of targets) {
  const absolute = assertContained(target);
  if (!existsSync(absolute)) continue;
  console.log(`${dryRun ? "WOULD_REMOVE" : "REMOVE"} ${target}`);
  if (!dryRun) rmSync(absolute, { recursive: true, force: true });
}

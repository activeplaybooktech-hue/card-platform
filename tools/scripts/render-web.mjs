import { run } from "./process.mjs";

await run("pnpm", ["--filter", "@active-playbook/operator-web", "build"]);
await run("pnpm", ["--filter", "@active-playbook/public-web", "build"]);
await run("pnpm", [
  "exec",
  "playwright",
  "test",
  "--config",
  "tests/e2e/render.playwright.config.ts"
]);

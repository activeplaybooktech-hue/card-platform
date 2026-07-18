import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
  testDir: ".",
  testMatch: "**/*.spec.ts",
  testIgnore: "**/render-evidence.spec.ts",
  fullyParallel: false,
  forbidOnly: true,
  retries: process.env.CI === undefined ? 0 : 1,
  reporter: process.env.CI === undefined ? "list" : [["list"], ["github"]],
  use: {
    ...devices["Desktop Chrome"],
    trace: "retain-on-failure"
  },
  webServer: [
    {
      command:
        process.env.CI === undefined
          ? "pnpm dev:operator"
          : "pnpm --filter @active-playbook/operator-web start",
      url: "http://127.0.0.1:3002",
      reuseExistingServer: false,
      timeout: 120_000
    },
    {
      command:
        process.env.CI === undefined
          ? "pnpm dev:public"
          : "pnpm --filter @active-playbook/public-web start",
      url: "http://127.0.0.1:3003",
      reuseExistingServer: false,
      timeout: 120_000
    }
  ]
});

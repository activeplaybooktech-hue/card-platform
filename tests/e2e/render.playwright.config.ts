import { defineConfig } from "@playwright/test";

export default defineConfig({
  testDir: ".",
  testMatch: "**/render-evidence.spec.ts",
  fullyParallel: false,
  workers: 1,
  reporter: "list",
  use: { browserName: "chromium", trace: "retain-on-failure" },
  webServer: [
    {
      command: "pnpm --filter @active-playbook/operator-web start",
      url: "http://127.0.0.1:3002",
      reuseExistingServer: false,
      timeout: 120_000
    },
    {
      command: "pnpm --filter @active-playbook/public-web start",
      url: "http://127.0.0.1:3003",
      reuseExistingServer: false,
      timeout: 120_000
    }
  ]
});

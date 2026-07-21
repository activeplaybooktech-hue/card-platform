import { proxyActivities } from "@temporalio/workflow";
import type * as activities from "./activities.js";

const { fakeSmokeActivity } = proxyActivities<typeof activities>({
  startToCloseTimeout: "10 seconds",
  retry: { maximumAttempts: 2 }
});

export const helloSmokeWorkflow = async (): Promise<string> =>
  fakeSmokeActivity({
    fixtureMarker: "SYNTHETIC_NON_PRODUCTION",
    message: "active-playbook-local"
  });

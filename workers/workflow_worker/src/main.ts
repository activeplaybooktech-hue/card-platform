import { createRequire } from "node:module";
import { Worker } from "@temporalio/worker";
import * as activities from "@active-playbook/temporal-workflows/activities";

const require = createRequire(import.meta.url);
const worker = await Worker.create({
  activities,
  namespace: "default",
  taskQueue: "active-playbook-smoke-local",
  workflowsPath: require.resolve("@active-playbook/temporal-workflows/workflows")
});

await worker.run();

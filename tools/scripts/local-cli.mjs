import { mkdirSync } from "node:fs";

import { run } from "./process.mjs";

const [tool, action, scope] = process.argv.slice(2);

if (tool === "supabase") {
  if (action === "start") await run("supabase", ["start"]);
  else if (action === "reset") await run("supabase", ["db", "reset", "--local"]);
  else if (action === "test" && scope === "db") await run("supabase", ["test", "db"]);
  else if (action === "test" && scope === "rls")
    await run("supabase", ["test", "db", "supabase/tests/0001_bootstrap_rls.test.sql"]);
  else throw new Error("Unsupported Supabase command");
} else if (tool === "temporal" && action === "start") {
  mkdirSync("temporal-data", { recursive: true });
  await run("temporal", ["server", "start-dev", "--db-filename", "temporal-data/dev.db"]);
} else {
  throw new Error("Unsupported local CLI command");
}

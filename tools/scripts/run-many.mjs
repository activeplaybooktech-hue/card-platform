import { spawn } from "node:child_process";

const commandMap = {
  api: ["pnpm", ["dev:api"]],
  operator: ["pnpm", ["dev:operator"]],
  public: ["pnpm", ["dev:public"]],
  "api-local-real": ["pnpm", ["dev:api"]],
  "mobile-web-local-real": ["pnpm", ["mobile:run:web:local-real"]]
};

const names = process.argv.slice(2);
if (names.length === 0 || names.some((name) => !(name in commandMap))) {
  throw new Error(
    "Usage: node tools/scripts/run-many.mjs api operator public api-local-real mobile-web-local-real"
  );
}

const children = names.map((name) => {
  const [command, args] = commandMap[name];
  return spawn(command, args, {
    shell: process.platform === "win32",
    stdio: "inherit",
    env: process.env
  });
});

function stopChildren(signal) {
  for (const child of children) child.kill(signal);
}

process.on("SIGINT", () => stopChildren("SIGINT"));
process.on("SIGTERM", () => stopChildren("SIGTERM"));

const exits = await Promise.all(
  children.map(
    (child) =>
      new Promise((resolve) => {
        child.once("exit", (code) => resolve(code ?? 1));
      })
  )
);

process.exitCode = exits.every((code) => code === 0) ? 0 : 1;

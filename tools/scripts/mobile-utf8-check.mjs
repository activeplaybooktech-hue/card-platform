import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, statSync } from "node:fs";

const modified = execFileSync(
  "git",
  [
    "-c",
    "safe.directory=C:/Users/Admin/.codex/worktrees/0af0/dynamic-phygital-card-platform",
    "diff",
    "--name-only"
  ],
  { encoding: "utf8" }
);
const untracked = execFileSync(
  "git",
  [
    "-c",
    "safe.directory=C:/Users/Admin/.codex/worktrees/0af0/dynamic-phygital-card-platform",
    "ls-files",
    "--others",
    "--exclude-standard"
  ],
  { encoding: "utf8" }
);
const files = `${modified}\n${untracked}`
  .split(/\r?\n/u)
  .filter(Boolean)
  .filter((path) => existsSync(path) && statSync(path).isFile());
const decoder = new TextDecoder("utf-8", { fatal: true });
const mojibake = /áº|á»|vĂ|Ä‘|Æ°|â€“|â†’|�/u;

for (const path of files) {
  const content = decoder.decode(readFileSync(path));
  if (path !== "tools/scripts/mobile-utf8-check.mjs" && mojibake.test(content)) {
    throw new Error(`Possible mojibake in ${path}`);
  }
}

console.log(`UTF-8 strict/mojibake scan passed for ${files.length} changed files.`);

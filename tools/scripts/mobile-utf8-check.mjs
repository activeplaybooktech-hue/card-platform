import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, statSync } from "node:fs";
import { extname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const repositoryRoot = resolve(fileURLToPath(new URL("../..", import.meta.url)));
const safeDirectory = repositoryRoot.replaceAll("\\", "/");
const binaryExtensions = new Set([
  ".gif",
  ".gz",
  ".ico",
  ".jpeg",
  ".jpg",
  ".otf",
  ".pdf",
  ".png",
  ".ttf",
  ".wasm",
  ".webp",
  ".woff",
  ".woff2",
  ".zip"
]);

const modified = execFileSync(
  "git",
  ["-c", `safe.directory=${safeDirectory}`, "diff", "--name-only"],
  { cwd: repositoryRoot, encoding: "utf8" }
);
const untracked = execFileSync(
  "git",
  ["-c", `safe.directory=${safeDirectory}`, "ls-files", "--others", "--exclude-standard"],
  { cwd: repositoryRoot, encoding: "utf8" }
);
const files = `${modified}\n${untracked}`
  .split(/\r?\n/u)
  .filter(Boolean)
  .filter((path) => !path.startsWith("tmp-ui-audit/"))
  .filter((path) => {
    const filePath = resolve(repositoryRoot, path);
    return (
      !binaryExtensions.has(extname(path).toLowerCase()) &&
      existsSync(filePath) &&
      statSync(filePath).isFile()
    );
  });
const decoder = new TextDecoder("utf-8", { fatal: true });
const mojibake = /áº|á»|vĂ|Ä‘|Æ°|â€“|â†’|�/u;

for (const path of files) {
  let content;
  try {
    content = decoder.decode(readFileSync(resolve(repositoryRoot, path)));
  } catch (error) {
    throw new Error(`Invalid UTF-8 in ${path}`, { cause: error });
  }
  if (path !== "tools/scripts/mobile-utf8-check.mjs" && mojibake.test(content)) {
    throw new Error(`Possible mojibake in ${path}`);
  }
}

console.log(`UTF-8 strict/mojibake scan passed for ${files.length} changed files.`);

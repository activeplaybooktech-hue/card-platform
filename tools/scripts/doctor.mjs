import { execFileSync } from "node:child_process";

const required = [
  ["git", ["--version"]],
  ["node", ["--version"]],
  ["corepack", ["--version"]],
  ["pnpm", ["--version"]],
  ["flutter", ["--version"]],
  ["dart", ["--version"]],
  ["docker", ["--version"]],
  ["supabase", ["--version"]],
  ["temporal", ["--version"]],
  ["terraform", ["version"]],
  ["java", ["-version"]],
  ["adb", ["version"]]
];

const optional = [["gitleaks", ["version"]]];

function probe(name, args, label = name) {
  try {
    const output = execFileSync(name, args, {
      encoding: "utf8",
      shell: process.platform === "win32",
      stdio: ["ignore", "pipe", "pipe"]
    });
    return { name: label, ok: true, detail: output.trim().split(/\r?\n/u)[0] ?? "available" };
  } catch (error) {
    const detail = error instanceof Error ? error.message.split(/\r?\n/u)[0] : "not available";
    return { name: label, ok: false, detail };
  }
}

const requiredResults = required.map(([name, args]) => probe(name, args));
const optionalResults = optional.map(([name, args]) => probe(name, args));
const platformResults = [];

if (requiredResults.find(({ name }) => name === "docker")?.ok === true) {
  platformResults.push(
    probe("docker", ["info", "--format", "{{.ServerVersion}}"], "docker-daemon")
  );
}

if (requiredResults.find(({ name }) => name === "flutter")?.ok === true) {
  platformResults.push(probe("flutter", ["doctor", "-v"], "flutter-doctor"));
}

if (process.platform === "win32") {
  const gitLongPaths = probe("git", ["config", "--get", "core.longpaths"], "git-longpaths");
  gitLongPaths.ok = gitLongPaths.ok && gitLongPaths.detail.toLowerCase() === "true";
  if (!gitLongPaths.ok) gitLongPaths.detail = "git core.longpaths must be true";
  platformResults.push(gitLongPaths);

  const windowsLongPaths = probe(
    "powershell",
    [
      "-NoProfile",
      "-Command",
      "(Get-ItemProperty -LiteralPath 'HKLM:\\SYSTEM\\CurrentControlSet\\Control\\FileSystem').LongPathsEnabled"
    ],
    "win-longpaths"
  );
  windowsLongPaths.ok = windowsLongPaths.ok && windowsLongPaths.detail.trim() === "1";
  if (!windowsLongPaths.ok) windowsLongPaths.detail = "Windows LongPathsEnabled must be 1";
  platformResults.push(windowsLongPaths);
}

console.log("Active Playbook repository doctor");
for (const result of [...requiredResults, ...platformResults, ...optionalResults]) {
  console.log(`${result.ok ? "PASS" : "MISS"}  ${result.name.padEnd(12)} ${result.detail}`);
}

if (process.platform === "win32") {
  console.log("INFO  windows      Enable long paths and Git core.longpaths before bootstrap.");
  console.log(
    "INFO  android     flutter doctor must pass Android checks before mobile build smoke."
  );
}

const missing = [...requiredResults, ...platformResults].filter((result) => !result.ok);
if (missing.length > 0) {
  console.error(
    `Doctor failed: missing required tools: ${missing.map(({ name }) => name).join(", ")}`
  );
  process.exitCode = 1;
}

import { readFileSync, readdirSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname, relative, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const repositoryRoot = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const checkOnly = process.argv.includes("--check");
const tokensOnly = process.argv.includes("--tokens-only");
const changedTargets = [];

const normalize = (value) => `${value.trimEnd()}\n`.replaceAll("\r\n", "\n");

const emit = (target, content) => {
  const absoluteTarget = resolve(repositoryRoot, target);
  const normalizedContent = normalize(content);
  let existing = "";

  try {
    existing = normalize(readFileSync(absoluteTarget, "utf8"));
  } catch (error) {
    if (error.code !== "ENOENT") {
      throw error;
    }
  }

  if (existing === normalizedContent) {
    return;
  }

  changedTargets.push(target);
  if (!checkOnly) {
    mkdirSync(dirname(absoluteTarget), { recursive: true });
    writeFileSync(absoluteTarget, normalizedContent, "utf8");
  }
};

const generatedHeader = (source) =>
  `// DO NOT EDIT MANUALLY. Generated from ${source} by tools/scripts/generate.mjs.\n`;

const generateOpenApi = async (version) => {
  const { default: openapiTS, astToString } = await import("openapi-typescript");
  const source = `contracts/openapi/platform-api-${version}.yaml`;
  const document = await openapiTS(pathToFileURL(resolve(repositoryRoot, source)), {
    alphabetize: true,
    rootTypes: false
  });
  emit(
    `packages/ts/contracts/src/generated/platform-api-${version}.ts`,
    `${generatedHeader(source)}${astToString(document)}`
  );
};

const schemaFiles = (directory) =>
  readdirSync(resolve(repositoryRoot, directory), { withFileTypes: true })
    .flatMap((entry) => {
      const path = `${directory}/${entry.name}`;
      return entry.isDirectory()
        ? schemaFiles(path)
        : entry.name.endsWith(".schema.json")
          ? [path]
          : [];
    })
    .sort((left, right) => left.localeCompare(right));

const generateSchemas = async () => {
  const { compile } = await import("json-schema-to-typescript");
  const sources = schemaFiles("contracts/schemas");
  const sections = [];

  for (const source of sources) {
    const schema = JSON.parse(readFileSync(resolve(repositoryRoot, source), "utf8"));
    const typeName = schema.title;
    if (typeof typeName !== "string" || typeName.length === 0) {
      throw new TypeError(`${source} must declare a non-empty title`);
    }
    const compiled = await compile(schema, typeName, {
      bannerComment: "",
      cwd: repositoryRoot,
      enableConstEnums: false,
      format: false,
      style: { singleQuote: false },
      unreachableDefinitions: true
    });
    sections.push(`// Source: ${source}\n${compiled.trim()}`);
  }

  emit(
    "packages/ts/contracts/src/generated/schema-types.ts",
    `${generatedHeader("contracts/schemas/**/*.json")}\n${sections.join("\n\n")}`
  );
};

const tokenSource = "design/tokens/active-playbook.tokens.json";

const flattenTokens = (value, parts = []) =>
  Object.entries(value).flatMap(([key, child]) => {
    const nextParts = [...parts, key];
    if (child !== null && typeof child === "object" && Object.hasOwn(child, "value")) {
      return [{ path: nextParts.join("."), value: child.value }];
    }
    return child !== null && typeof child === "object" ? flattenTokens(child, nextParts) : [];
  });

const cssValue = ({ path, value }) => {
  if (typeof value !== "number") {
    return String(value);
  }
  if (path.startsWith("motion.")) {
    return `${value}ms`;
  }
  if (
    path.startsWith("radius.") ||
    path.startsWith("space.") ||
    path.startsWith("typography.") ||
    path.startsWith("accessibility.touchTarget")
  ) {
    return `${value}px`;
  }
  return String(value);
};

const dartIdentifier = (path) =>
  path
    .split(".")
    .flatMap((part, index) =>
      index === 0 ? [part] : [part.charAt(0).toUpperCase() + part.slice(1)]
    )
    .join("");

const generateTokens = () => {
  const sourceDocument = JSON.parse(readFileSync(resolve(repositoryRoot, tokenSource), "utf8"));
  const entries = flattenTokens(sourceDocument).sort((left, right) =>
    left.path.localeCompare(right.path)
  );
  const tsDocument = JSON.stringify(sourceDocument, null, 2);
  const tsEntries = JSON.stringify(entries, null, 2);

  emit(
    "packages/ts/design-tokens/src/generated/tokens.ts",
    `${generatedHeader(tokenSource)}export const activePlaybookTokens = ${tsDocument} as const;\n\nexport const tokenEntries = ${tsEntries} as const;`
  );

  const cssLines = entries.map(
    (entry) => `  --ap-${entry.path.replaceAll(".", "-")}: ${cssValue(entry)};`
  );
  emit(
    "packages/ts/design-tokens/src/generated/tokens.css",
    `/* DO NOT EDIT MANUALLY. Generated from ${tokenSource}. */\n:root {\n${cssLines.join("\n")}\n}`
  );

  const dartLines = entries.map((entry) => {
    const value = typeof entry.value === "string" ? JSON.stringify(entry.value) : entry.value;
    const type = typeof entry.value === "string" ? "String" : "double";
    const dartValue = type === "double" ? Number(value).toFixed(1) : value;
    return `  static const ${type} ${dartIdentifier(entry.path)} = ${dartValue};`;
  });
  emit(
    "packages/dart/ap_design_system/lib/src/generated/ap_tokens.g.dart",
    `${generatedHeader(tokenSource)}abstract final class ApTokens {\n${dartLines.join("\n")}\n}`
  );
};

if (!tokensOnly) {
  await Promise.all([
    generateOpenApi("1.0"),
    generateOpenApi("1.1"),
    generateOpenApi("1.2"),
    generateSchemas()
  ]);
}
generateTokens();

if (changedTargets.length > 0) {
  const verb = checkOnly ? "Generated files are stale" : "Generated files updated";
  console.error(
    `${verb}:\n${changedTargets.map((target) => `- ${relative(repositoryRoot, resolve(repositoryRoot, target))}`).join("\n")}`
  );
  process.exitCode = checkOnly ? 1 : 0;
} else {
  console.log("Generated files are current.");
}

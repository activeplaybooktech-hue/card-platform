import SwaggerParser from "@apidevtools/swagger-parser";
import Ajv2020 from "ajv/dist/2020.js";
import addFormats from "ajv-formats";
import { readFile, readdir } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";

const repositoryRoot = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const schemaAnnotationKeywords = [
  "x-event-id",
  "x-idempotency-key",
  "x-ordering-version",
  "x-partition-key",
  "x-privacy-classification",
  "x-producer",
  "x-subflow"
] as const;

const recursivelyFindJson = async (directory: string): Promise<string[]> => {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = await Promise.all(
    entries.map(async (entry) => {
      const path = resolve(directory, entry.name);
      return entry.isDirectory()
        ? recursivelyFindJson(path)
        : entry.name.endsWith(".json")
          ? [path]
          : [];
    })
  );
  return files.flat().sort();
};

describe("canonical contracts", () => {
  it.each(["1.0", "1.1", "1.2"])("validates OpenAPI %s", async (version) => {
    const source = resolve(repositoryRoot, `contracts/openapi/platform-api-${version}.yaml`);
    const document = (await SwaggerParser.validate(source)) as unknown as {
      readonly openapi: string;
      readonly paths?: Readonly<Record<string, unknown>>;
    };

    expect(document.openapi).toMatch(/^3\.1\.[01]$/u);
    expect(Object.keys(document.paths ?? {}).length).toBeGreaterThan(0);
  });

  it("validates every JSON Schema with the 2020-12 dialect", async () => {
    const paths = (await recursivelyFindJson(resolve(repositoryRoot, "contracts/schemas"))).filter(
      (path) => path.endsWith(".schema.json")
    );
    expect(paths).toHaveLength(67);

    for (const path of paths) {
      const schema = JSON.parse(await readFile(path, "utf8")) as Record<string, unknown>;
      const ajv = new Ajv2020({ allErrors: true, allowUnionTypes: true, strict: true });
      addFormats(ajv);
      for (const keyword of schemaAnnotationKeywords) {
        ajv.addKeyword({ keyword, schemaType: "string" });
      }
      expect(() => ajv.compile(schema), path).not.toThrow();
    }
  }, 30_000);

  it("maps every catalogued event to an immutable payload schema", async () => {
    const csv = await readFile(resolve(repositoryRoot, "contracts/Event_Catalogue.csv"), "utf8");
    const rows = csv.trim().split(/\r?\n/u);
    const header = rows[0]?.split(",") ?? [];
    const eventNameIndex = header.indexOf("event_type");
    expect(eventNameIndex).toBeGreaterThanOrEqual(0);

    const schemaNames = new Set(
      (await readdir(resolve(repositoryRoot, "contracts/schemas/events")))
        .filter((name) => name.endsWith(".payload.schema.json"))
        .map((name) => name.replace(".payload.schema.json", ""))
    );
    const eventNames = rows.slice(1).map((row) => row.split(",")[eventNameIndex]);

    expect(eventNames).toHaveLength(22);
    expect(eventNames.every((name) => name !== undefined && schemaNames.has(name))).toBe(true);
  });

  it("validates every CODEX-000 screen evidence manifest", async () => {
    const manifestSchema = JSON.parse(
      await readFile(
        resolve(
          repositoryRoot,
          ".agents/skills/active-playbook-screen-design/screen-manifest.schema.json"
        ),
        "utf8"
      )
    ) as Record<string, unknown>;
    const manifestPaths = (
      await recursivelyFindJson(resolve(repositoryRoot, "design/screens/bootstrap"))
    ).filter((path) => path.endsWith("screen-manifest.json"));
    const ajv = new Ajv2020({ allErrors: true, strict: false });
    addFormats(ajv);
    const validate = ajv.compile(manifestSchema);

    expect(manifestPaths).toHaveLength(3);
    for (const path of manifestPaths) {
      const manifest = JSON.parse(await readFile(path, "utf8")) as Record<string, unknown>;
      const valid = validate(manifest);
      expect(valid, `${path}: ${JSON.stringify(validate.errors)}`).toBe(true);
    }
  });
});

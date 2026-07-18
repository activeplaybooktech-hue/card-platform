import { z } from "zod";

const localEnvironmentSchema = z.object({
  APP_ENV: z.enum(["local", "test"]).default("local"),
  HOST: z.string().default("127.0.0.1"),
  PORT: z.coerce.number().int().min(1).max(65_535).default(3001),
  OTEL_CONSOLE_EXPORTER: z.enum(["true", "false"]).default("false")
});

export type LocalEnvironment = z.infer<typeof localEnvironmentSchema>;

export const readLocalEnvironment = (
  source: Readonly<Record<string, string | undefined>> = process.env
): LocalEnvironment => localEnvironmentSchema.parse(source);

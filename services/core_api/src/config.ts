import { z } from "zod";

const localEnvironmentSchema = z.object({
  APP_ENV: z.enum(["local", "test"]).default("local"),
  HOST: z.string().default("127.0.0.1"),
  PORT: z.coerce.number().int().min(1).max(65_535).default(3001),
  OTEL_CONSOLE_EXPORTER: z.enum(["true", "false"]).default("false"),
  AP_DATABASE_URL: z.url().optional(),
  AP_IDENTITY_DIGEST_SECRET: z.string().min(32).optional(),
  AP_IDENTITY_PROVIDER_MODE: z.enum(["DISABLED", "LOCAL_SYNTHETIC"]).default("DISABLED"),
  AP_LOCAL_IDENTITY_SUBJECT: z.string().min(3).max(320).optional(),
  AP_LOCAL_IDENTITY_ACCOUNT_ID: z.uuid().optional(),
  AP_LOCAL_IDENTITY_SESSION_ID: z.uuid().optional(),
  AP_LOCAL_IDENTITY_PROOF: z.string().min(16).optional(),
  AP_LOCAL_IDENTITY_BEARER_TOKEN: z.string().min(16).optional()
});

export type LocalEnvironment = z.infer<typeof localEnvironmentSchema>;

export const readLocalEnvironment = (
  source: Readonly<Record<string, string | undefined>> = process.env
): LocalEnvironment => localEnvironmentSchema.parse(source);

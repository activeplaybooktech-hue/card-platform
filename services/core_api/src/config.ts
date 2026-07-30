import { z } from "zod";

const webAllowedOriginsSchema = z
  .string()
  .optional()
  .transform((source, context): string[] => {
    if (!source) return [];
    const origins = source
      .split(",")
      .map((origin) => origin.trim())
      .filter((origin) => origin.length > 0);
    for (const origin of origins) {
      let parsed: URL;
      try {
        parsed = new URL(origin);
      } catch {
        context.addIssue({
          code: "custom",
          message: "AP_WEB_ALLOWED_ORIGINS contains an invalid URL origin"
        });
        return z.NEVER;
      }
      if (
        !["http:", "https:"].includes(parsed.protocol) ||
        parsed.origin !== origin ||
        parsed.username ||
        parsed.password ||
        origin.includes("*")
      ) {
        context.addIssue({
          code: "custom",
          message: "AP_WEB_ALLOWED_ORIGINS requires explicit HTTP(S) origins"
        });
        return z.NEVER;
      }
    }
    return [...new Set(origins)];
  });

const localEnvironmentSchema = z.object({
  APP_ENV: z.enum(["local", "test", "staging", "production"]).default("local"),
  HOST: z.string().default("127.0.0.1"),
  PORT: z.coerce.number().int().min(1).max(65_535).default(3001),
  OTEL_CONSOLE_EXPORTER: z.enum(["true", "false"]).default("false"),
  AP_WEB_ALLOWED_ORIGINS: webAllowedOriginsSchema,
  AP_DATABASE_URL: z.url().optional(),
  AP_IDENTITY_DIGEST_SECRET: z.string().min(32).optional(),
  AP_IDENTITY_PROVIDER_MODE: z
    .enum(["DISABLED", "LOCAL_SYNTHETIC", "SUPABASE"])
    .default("DISABLED"),
  AP_SUPABASE_URL: z.url().optional(),
  AP_SUPABASE_PUBLISHABLE_KEY: z.string().min(16).optional(),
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

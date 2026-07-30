import type { AuthenticatedAdult, AuthenticationMethod } from "@active-playbook/domain";
import { randomUUID, timingSafeEqual } from "node:crypto";
import type { LocalEnvironment } from "../config.js";
import { identityError } from "./identity.errors.js";
import type {
  IdentityClock,
  IdentityDigester,
  IdentityProviderRegistry,
  ProviderChallengeReceipt,
  ProviderChallengeVerification,
  ProviderVerificationResult
} from "./identity.ports.js";

const secureEqual = (left: string, right: string): boolean => {
  const leftBytes = Buffer.from(left, "utf8");
  const rightBytes = Buffer.from(right, "utf8");
  return leftBytes.length === rightBytes.length && timingSafeEqual(leftBytes, rightBytes);
};

export class DisabledIdentityProviderRegistry implements IdentityProviderRegistry {
  public enabledMethods(): readonly AuthenticationMethod[] {
    return [];
  }

  public requestChallenge(): Promise<ProviderChallengeReceipt> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public verifyChallenge(): Promise<ProviderVerificationResult> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public verifyBearerToken(): Promise<AuthenticatedAdult> {
    return Promise.reject(identityError("AUTH_INVALID_CREDENTIALS"));
  }

  public enrollFactor(): Promise<{ readonly factorReference: string }> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }

  public completeRecovery(): Promise<{
    readonly factorReference: string;
    readonly sessionExpiresAt: Date;
  }> {
    return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
  }
}

interface LocalSyntheticIdentityConfig {
  readonly subjectDigest: string;
  readonly accountId: string;
  readonly sessionId: string;
  readonly proof: string;
  readonly bearerToken: string;
}

interface SupabaseIdentityConfig {
  readonly url: string;
  readonly publishableKey: string;
}

interface SupabaseJwtClaims {
  readonly sub?: unknown;
  readonly session_id?: unknown;
  readonly iat?: unknown;
  readonly exp?: unknown;
  readonly authorization_version?: unknown;
}

const decodeJwtClaims = (token: string): SupabaseJwtClaims | undefined => {
  const payload = token.split(".")[1];
  if (payload === undefined) {
    return undefined;
  }
  try {
    return JSON.parse(Buffer.from(payload, "base64url").toString("utf8")) as SupabaseJwtClaims;
  } catch {
    return undefined;
  }
};

export class SupabaseIdentityProviderRegistry implements IdentityProviderRegistry {
  public constructor(
    private readonly config: SupabaseIdentityConfig,
    private readonly digester: IdentityDigester,
    private readonly clock: IdentityClock
  ) {}

  public enabledMethods(): readonly AuthenticationMethod[] {
    // Supabase Passkeys are still experimental. Production stays fail-closed until
    // the provider contract and browser/native ceremony have an approved risk gate.
    return ["EMAIL_OTP"];
  }

  private async request(
    path: string,
    init: Readonly<{ method: "GET" | "POST"; bearer?: string; body?: unknown }>
  ): Promise<Response> {
    try {
      return await fetch(`${this.config.url.replace(/\/+$/u, "")}${path}`, {
        method: init.method,
        headers: {
          apikey: this.config.publishableKey,
          ...(init.bearer === undefined ? {} : { authorization: `Bearer ${init.bearer}` }),
          ...(init.body === undefined ? {} : { "content-type": "application/json" })
        },
        ...(init.body === undefined ? {} : { body: JSON.stringify(init.body) }),
        signal: AbortSignal.timeout(10_000)
      });
    } catch {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
  }

  public async requestChallenge(
    request: Parameters<IdentityProviderRegistry["requestChallenge"]>[0]
  ): Promise<ProviderChallengeReceipt> {
    if (request.method !== "EMAIL_OTP") {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    const response = await this.request("/auth/v1/otp", {
      method: "POST",
      body: {
        email: request.subject,
        create_user: request.purpose === "REGISTER"
      }
    });
    if (!response.ok) {
      throw response.status === 429
        ? identityError("RATE_LIMITED", { retry_after_seconds: 60 })
        : identityError("SERVICE_PERMISSION_DENIED");
    }
    return {
      reference: request.challengeId,
      expiresAt: new Date(this.clock.now().getTime() + 10 * 60 * 1000),
      maxAttempts: 5
    };
  }

  public async verifyChallenge(
    request: ProviderChallengeVerification
  ): Promise<ProviderVerificationResult> {
    if (request.method !== "EMAIL_OTP" || request.subject === undefined) {
      return { verified: false };
    }
    const response = await this.request("/auth/v1/verify", {
      method: "POST",
      body: {
        email: request.subject,
        token: request.proof,
        // V1 recovery is passwordless email OTP. Supabase's `recovery` type
        // belongs to password reset, which OD-001 explicitly defers.
        type: "email"
      }
    });
    if (!response.ok) {
      return { verified: false };
    }
    const body = (await response.json()) as {
      readonly access_token?: unknown;
      readonly expires_in?: unknown;
      readonly user?: { readonly id?: unknown };
    };
    if (
      typeof body.access_token !== "string" ||
      typeof body.user?.id !== "string" ||
      typeof body.expires_in !== "number"
    ) {
      throw identityError("SERVICE_PERMISSION_DENIED");
    }
    const claims = decodeJwtClaims(body.access_token);
    const issuedAt =
      typeof claims?.iat === "number" ? new Date(claims.iat * 1000) : this.clock.now();
    const expiresAt =
      typeof claims?.exp === "number"
        ? new Date(claims.exp * 1000)
        : new Date(this.clock.now().getTime() + body.expires_in * 1000);
    return {
      verified: true,
      accountId: body.user.id,
      factorReference: this.digester.stableUuid(`supabase:email-otp:${body.user.id}`),
      authenticatedAt: issuedAt,
      ...(typeof claims?.session_id === "string" ? { sessionId: claims.session_id } : {}),
      sessionExpiresAt: expiresAt
    };
  }

  public async verifyBearerToken(token: string): Promise<AuthenticatedAdult> {
    const response = await this.request("/auth/v1/user", {
      method: "GET",
      bearer: token
    });
    if (!response.ok) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    const user = (await response.json()) as {
      readonly id?: unknown;
      readonly email?: unknown;
    };
    const claims = decodeJwtClaims(token);
    if (
      typeof user.id !== "string" ||
      typeof claims?.session_id !== "string" ||
      typeof claims.iat !== "number" ||
      typeof claims.authorization_version !== "number" ||
      !Number.isInteger(claims.authorization_version) ||
      claims.authorization_version < 1
    ) {
      throw identityError("AUTH_INVALID_CREDENTIALS");
    }
    return {
      accountId: user.id,
      sessionId: claims.session_id,
      authenticatedAt: new Date(claims.iat * 1000),
      authorizationVersion: claims.authorization_version,
      ...(typeof user.email === "string"
        ? { subjectDigest: this.digester.digest(user.email.trim().toLocaleLowerCase("en-US")) }
        : {})
    };
  }

  public enrollFactor(input: {
    readonly actor: AuthenticatedAdult;
    readonly factorType: AuthenticationMethod;
  }): Promise<{ readonly factorReference: string }> {
    if (input.factorType !== "EMAIL_OTP") {
      return Promise.reject(identityError("SERVICE_PERMISSION_DENIED"));
    }
    return Promise.resolve({
      factorReference: this.digester.stableUuid(`supabase:email-otp:${input.actor.accountId}`)
    });
  }

  public completeRecovery(input: {
    readonly accountId: string;
    readonly recoveryId: string;
  }): Promise<{ readonly factorReference: string; readonly sessionExpiresAt: Date }> {
    return Promise.resolve({
      factorReference: this.digester.stableUuid(
        `supabase:email-otp:${input.accountId}:${input.recoveryId}`
      ),
      sessionExpiresAt: new Date(this.clock.now().getTime() + 60 * 60 * 1000)
    });
  }
}

export class LocalSyntheticIdentityProviderRegistry implements IdentityProviderRegistry {
  public constructor(
    private readonly config: LocalSyntheticIdentityConfig,
    private readonly clock: IdentityClock
  ) {}

  public enabledMethods(): readonly AuthenticationMethod[] {
    return ["PASSKEY", "EMAIL_OTP"];
  }

  public requestChallenge(): Promise<ProviderChallengeReceipt> {
    return Promise.resolve({
      reference: randomUUID(),
      expiresAt: new Date(this.clock.now().getTime() + 10 * 60 * 1000),
      maxAttempts: 5
    });
  }

  public verifyChallenge(
    request: ProviderChallengeVerification
  ): Promise<ProviderVerificationResult> {
    const verified =
      secureEqual(request.proof, this.config.proof) &&
      (request.purpose === "STEP_UP" ||
        secureEqual(request.subjectDigest, this.config.subjectDigest));
    return Promise.resolve(
      verified
        ? {
            verified: true,
            accountId: this.config.accountId,
            factorReference: randomUUID(),
            authenticatedAt: this.clock.now(),
            sessionId: this.config.sessionId,
            sessionExpiresAt: new Date(this.clock.now().getTime() + 60 * 60 * 1000)
          }
        : { verified: false }
    );
  }

  public verifyBearerToken(token: string): Promise<AuthenticatedAdult> {
    if (!secureEqual(token, this.config.bearerToken)) {
      return Promise.reject(identityError("AUTH_INVALID_CREDENTIALS"));
    }
    return Promise.resolve({
      accountId: this.config.accountId,
      sessionId: this.config.sessionId,
      authenticatedAt: this.clock.now(),
      authorizationVersion: 1,
      subjectDigest: this.config.subjectDigest
    });
  }

  public enrollFactor(): Promise<{ readonly factorReference: string }> {
    return Promise.resolve({ factorReference: randomUUID() });
  }

  public completeRecovery(): Promise<{
    readonly factorReference: string;
    readonly sessionExpiresAt: Date;
  }> {
    return Promise.resolve({
      factorReference: randomUUID(),
      sessionExpiresAt: new Date(this.clock.now().getTime() + 60 * 60 * 1000)
    });
  }
}

export const createIdentityProviderRegistry = (
  environment: LocalEnvironment,
  digester: IdentityDigester,
  clock: IdentityClock
): IdentityProviderRegistry => {
  if (environment.AP_IDENTITY_PROVIDER_MODE === "SUPABASE") {
    if (
      environment.AP_SUPABASE_URL === undefined ||
      environment.AP_SUPABASE_PUBLISHABLE_KEY === undefined
    ) {
      return new DisabledIdentityProviderRegistry();
    }
    return new SupabaseIdentityProviderRegistry(
      {
        url: environment.AP_SUPABASE_URL,
        publishableKey: environment.AP_SUPABASE_PUBLISHABLE_KEY
      },
      digester,
      clock
    );
  }

  if (environment.AP_IDENTITY_PROVIDER_MODE !== "LOCAL_SYNTHETIC") {
    return new DisabledIdentityProviderRegistry();
  }

  const subject = environment.AP_LOCAL_IDENTITY_SUBJECT;
  const accountId = environment.AP_LOCAL_IDENTITY_ACCOUNT_ID;
  const sessionId = environment.AP_LOCAL_IDENTITY_SESSION_ID;
  const proof = environment.AP_LOCAL_IDENTITY_PROOF;
  const bearerToken = environment.AP_LOCAL_IDENTITY_BEARER_TOKEN;
  if (
    subject === undefined ||
    accountId === undefined ||
    sessionId === undefined ||
    proof === undefined ||
    bearerToken === undefined
  ) {
    return new DisabledIdentityProviderRegistry();
  }

  return new LocalSyntheticIdentityProviderRegistry(
    {
      subjectDigest: digester.digest(subject.trim().toLocaleLowerCase("en-US")),
      accountId,
      sessionId,
      proof,
      bearerToken
    },
    clock
  );
};

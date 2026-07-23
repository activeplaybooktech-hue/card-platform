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
            ...(request.purpose === "STEP_UP" ? { sessionId: this.config.sessionId } : {}),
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

import { afterEach, describe, expect, it, vi } from "vitest";
import { HmacIdentityDigester } from "../src/identity/identity.crypto.js";
import { SupabaseIdentityProviderRegistry } from "../src/identity/identity.provider-registry.js";
import type { IdentityClock } from "../src/identity/identity.ports.js";

const now = new Date("2026-07-29T02:00:00.000Z");
const clock: IdentityClock = { now: () => now };
const digester = new HmacIdentityDigester(
  "test-only-provider-registry-secret-that-is-not-a-provider-key"
);
const config = {
  url: "https://synthetic-project.supabase.co",
  publishableKey: "synthetic-publishable-key"
};
const accountId = "20000000-0000-4000-8000-000000000001";
const sessionId = "30000000-0000-4000-8000-000000000001";
const challengeId = "10000000-0000-4000-8000-000000000001";
const subject = "adult@example.test";

const jwt = (claims: Readonly<Record<string, unknown>>): string =>
  [
    Buffer.from(JSON.stringify({ alg: "HS256", typ: "JWT" })).toString("base64url"),
    Buffer.from(JSON.stringify(claims)).toString("base64url"),
    "synthetic-signature"
  ].join(".");

afterEach(() => {
  vi.unstubAllGlobals();
});

describe("SupabaseIdentityProviderRegistry", () => {
  it("uses passwordless email OTP for login and account recovery", async () => {
    const accessToken = jwt({
      sub: accountId,
      session_id: sessionId,
      iat: Math.floor(now.getTime() / 1000),
      exp: Math.floor(now.getTime() / 1000) + 3600
    });
    const fetchMock = vi
      .fn<typeof fetch>()
      .mockResolvedValueOnce(new Response(null, { status: 200 }))
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            access_token: accessToken,
            expires_in: 3600,
            user: { id: accountId }
          }),
          { status: 200, headers: { "content-type": "application/json" } }
        )
      );
    vi.stubGlobal("fetch", fetchMock);
    const registry = new SupabaseIdentityProviderRegistry(config, digester, clock);

    await expect(
      registry.requestChallenge({
        challengeId,
        purpose: "RECOVERY",
        method: "EMAIL_OTP",
        subject
      })
    ).resolves.toMatchObject({
      reference: challengeId,
      maxAttempts: 5
    });
    await expect(
      registry.verifyChallenge({
        challengeId,
        purpose: "RECOVERY",
        method: "EMAIL_OTP",
        subject,
        subjectDigest: digester.digest(subject),
        proof: "12345678"
      })
    ).resolves.toMatchObject({
      verified: true,
      accountId,
      sessionId
    });

    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls[0]?.[0]).toBe("https://synthetic-project.supabase.co/auth/v1/otp");
    const challengeBody = fetchMock.mock.calls[0]?.[1]?.body;
    if (typeof challengeBody !== "string") {
      throw new Error("Expected a JSON challenge request body");
    }
    expect(JSON.parse(challengeBody)).toEqual({
      email: subject,
      create_user: false
    });
    expect(fetchMock.mock.calls[1]?.[0]).toBe(
      "https://synthetic-project.supabase.co/auth/v1/verify"
    );
    const verificationBody = fetchMock.mock.calls[1]?.[1]?.body;
    if (typeof verificationBody !== "string") {
      throw new Error("Expected a JSON verification request body");
    }
    expect(JSON.parse(verificationBody)).toEqual({
      email: subject,
      token: "12345678",
      type: "email"
    });
  });

  it("fails closed when the provider cannot be reached", async () => {
    vi.stubGlobal("fetch", vi.fn<typeof fetch>().mockRejectedValue(new Error("offline")));
    const registry = new SupabaseIdentityProviderRegistry(config, digester, clock);

    await expect(
      registry.requestChallenge({
        challengeId,
        purpose: "LOGIN",
        method: "EMAIL_OTP",
        subject
      })
    ).rejects.toMatchObject({ code: "SERVICE_PERMISSION_DENIED" });
  });

  it("keeps unapproved authentication methods disabled", async () => {
    const registry = new SupabaseIdentityProviderRegistry(config, digester, clock);

    expect(registry.enabledMethods()).toEqual(["EMAIL_OTP"]);
    await expect(
      registry.requestChallenge({
        challengeId,
        purpose: "LOGIN",
        method: "PASSKEY",
        subject
      })
    ).rejects.toMatchObject({ code: "SERVICE_PERMISSION_DENIED" });
  });
});

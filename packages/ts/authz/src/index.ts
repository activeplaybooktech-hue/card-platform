export type Permission = string & { readonly __permission: unique symbol };

export interface AuthorizationContext {
  readonly actorId: string;
  readonly actorType: string;
  readonly correlationId: string;
}

export interface AuthorizationDecision {
  readonly allowed: boolean;
  readonly reason: string;
}

export interface RecentAuthContext {
  readonly authenticatedAt: Date;
  readonly validUntil: Date;
}

export interface RecentAuthPolicy {
  evaluate(context: RecentAuthContext, now: Date): AuthorizationDecision;
}

export interface AuthorizationPolicy<Resource, Action extends string> {
  evaluate(
    context: AuthorizationContext,
    resource: Resource,
    action: Action
  ): Promise<AuthorizationDecision>;
}

export const denyByDefault = (reason = "NO_APPLICABLE_POLICY"): AuthorizationDecision => ({
  allowed: false,
  reason
});

export const identityPolicyVersion = "IH-SEC-1.0.0" as const;

export type IdentityCommandId =
  | "IH_AUTH_CHALLENGE_REQUEST"
  | "IH_AUTH_CHALLENGE_VERIFY"
  | "IH_AUTH_STEP_UP_CREATE"
  | "IH_AUTH_LOGOUT_CURRENT"
  | "IH_AUTH_REVOKE_ALL"
  | "IH_IDENTITY_FACTOR_CHANGE"
  | "IH_IDENTITY_RECOVERY_COMPLETE";

export const firstIdentitySliceCommands = [
  "IH_AUTH_CHALLENGE_REQUEST",
  "IH_AUTH_CHALLENGE_VERIFY",
  "IH_AUTH_STEP_UP_CREATE",
  "IH_AUTH_LOGOUT_CURRENT",
  "IH_AUTH_REVOKE_ALL",
  "IH_IDENTITY_FACTOR_CHANGE",
  "IH_IDENTITY_RECOVERY_COMPLETE"
] as const satisfies readonly IdentityCommandId[];

export interface IdentityActorContext {
  readonly actorType: "ADULT_PUBLIC" | "ADULT_AUTHENTICATED";
  readonly authenticatedAt?: Date;
  readonly riskRequiresStepUp?: boolean;
}

const publicCommands = new Set<IdentityCommandId>([
  "IH_AUTH_CHALLENGE_REQUEST",
  "IH_AUTH_CHALLENGE_VERIFY",
  "IH_IDENTITY_RECOVERY_COMPLETE"
]);

const authenticatedCommands = new Set<IdentityCommandId>([
  "IH_AUTH_CHALLENGE_REQUEST",
  "IH_AUTH_CHALLENGE_VERIFY",
  "IH_AUTH_STEP_UP_CREATE",
  "IH_AUTH_LOGOUT_CURRENT",
  "IH_AUTH_REVOKE_ALL",
  "IH_IDENTITY_FACTOR_CHANGE",
  "IH_IDENTITY_RECOVERY_COMPLETE"
]);

const fiveMinuteRecentAuthCommands = new Set<IdentityCommandId>([
  "IH_AUTH_REVOKE_ALL",
  "IH_IDENTITY_FACTOR_CHANGE"
]);

export const evaluateIdentityCommand = (
  commandId: IdentityCommandId,
  actor: IdentityActorContext,
  now: Date
): AuthorizationDecision => {
  const allowedCommands =
    actor.actorType === "ADULT_AUTHENTICATED" ? authenticatedCommands : publicCommands;
  if (!allowedCommands.has(commandId)) {
    return denyByDefault("ACTOR_NOT_ALLOWED");
  }

  if (!fiveMinuteRecentAuthCommands.has(commandId)) {
    return { allowed: true, reason: "POLICY_ALLOWED" };
  }

  if (actor.riskRequiresStepUp === true || actor.authenticatedAt === undefined) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }

  const ageMilliseconds = now.getTime() - actor.authenticatedAt.getTime();
  if (ageMilliseconds < 0 || ageMilliseconds > 300_000) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }

  return { allowed: true, reason: "RECENT_AUTH_VALID" };
};

export type HouseholdCommandId =
  "IH_HOUSEHOLD_CREATE" | "IH_HOUSEHOLD_READ" | "IH_HOUSEHOLD_UPDATE";

export type HouseholdRole = "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";

export interface HouseholdActorContext {
  readonly actorType: "ADULT_AUTHENTICATED" | "HOUSEHOLD_MEMBER";
  readonly role?: HouseholdRole;
  readonly membershipActive?: boolean;
  readonly authenticatedAt?: Date;
}

export const evaluateHouseholdCommand = (
  commandId: HouseholdCommandId,
  actor: HouseholdActorContext,
  now: Date
): AuthorizationDecision => {
  if (commandId === "IH_HOUSEHOLD_CREATE") {
    return actor.actorType === "ADULT_AUTHENTICATED"
      ? { allowed: true, reason: "POLICY_ALLOWED" }
      : denyByDefault("ACTOR_NOT_ALLOWED");
  }

  if (
    actor.actorType !== "HOUSEHOLD_MEMBER" ||
    actor.membershipActive !== true ||
    actor.role === undefined
  ) {
    return denyByDefault("ACTIVE_MEMBERSHIP_REQUIRED");
  }

  if (commandId === "IH_HOUSEHOLD_READ") {
    return { allowed: true, reason: "POLICY_ALLOWED" };
  }

  if (actor.role !== "ACCOUNT_OWNER" && actor.role !== "FAMILY_ADMIN") {
    return denyByDefault("ROLE_NOT_ALLOWED");
  }
  if (actor.authenticatedAt === undefined) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }
  const ageMilliseconds = now.getTime() - actor.authenticatedAt.getTime();
  if (ageMilliseconds < 0 || ageMilliseconds > 900_000) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }
  return { allowed: true, reason: "RECENT_AUTH_VALID" };
};

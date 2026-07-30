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
  | "IH_IDENTITY_RECOVERY_COMPLETE"
  | "IH_DEVICE_LIST"
  | "IH_DEVICE_REGISTER"
  | "IH_DEVICE_REVOKE"
  | "IH_SESSION_LIST"
  | "IH_SESSION_REVOKE"
  | "IH_SECURITY_ALERT_READ"
  | "IH_SECURITY_ALERT_ACKNOWLEDGE"
  | "IH_ACCOUNT_PREFERENCES_READ"
  | "IH_ACCOUNT_PREFERENCES_SAVE";

export const firstIdentitySliceCommands = [
  "IH_AUTH_CHALLENGE_REQUEST",
  "IH_AUTH_CHALLENGE_VERIFY",
  "IH_AUTH_STEP_UP_CREATE",
  "IH_AUTH_LOGOUT_CURRENT",
  "IH_AUTH_REVOKE_ALL",
  "IH_IDENTITY_FACTOR_CHANGE",
  "IH_IDENTITY_RECOVERY_COMPLETE"
] as const satisfies readonly IdentityCommandId[];

export const deviceSessionSliceCommands = [
  "IH_DEVICE_LIST",
  "IH_DEVICE_REGISTER",
  "IH_DEVICE_REVOKE",
  "IH_SESSION_LIST",
  "IH_SESSION_REVOKE",
  "IH_SECURITY_ALERT_READ",
  "IH_SECURITY_ALERT_ACKNOWLEDGE",
  "IH_ACCOUNT_PREFERENCES_READ",
  "IH_ACCOUNT_PREFERENCES_SAVE"
] as const satisfies readonly IdentityCommandId[];

export interface IdentityActorContext {
  readonly actorType: "ADULT_PUBLIC" | "ADULT_AUTHENTICATED" | "SUPPORT" | "SECURITY";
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
  "IH_IDENTITY_RECOVERY_COMPLETE",
  "IH_DEVICE_LIST",
  "IH_DEVICE_REGISTER",
  "IH_DEVICE_REVOKE",
  "IH_SESSION_LIST",
  "IH_SESSION_REVOKE",
  "IH_SECURITY_ALERT_READ",
  "IH_SECURITY_ALERT_ACKNOWLEDGE",
  "IH_ACCOUNT_PREFERENCES_READ",
  "IH_ACCOUNT_PREFERENCES_SAVE"
]);

const fiveMinuteRecentAuthCommands = new Set<IdentityCommandId>([
  "IH_AUTH_REVOKE_ALL",
  "IH_IDENTITY_FACTOR_CHANGE",
  "IH_DEVICE_REVOKE"
]);

const fifteenMinuteRecentAuthCommands = new Set<IdentityCommandId>(["IH_SESSION_REVOKE"]);

export const evaluateIdentityCommand = (
  commandId: IdentityCommandId,
  actor: IdentityActorContext,
  now: Date
): AuthorizationDecision => {
  const allowedCommands =
    actor.actorType === "ADULT_AUTHENTICATED"
      ? authenticatedCommands
      : actor.actorType === "ADULT_PUBLIC"
        ? publicCommands
        : new Set<IdentityCommandId>();
  if (!allowedCommands.has(commandId)) {
    return denyByDefault("ACTOR_NOT_ALLOWED");
  }

  if (
    !fiveMinuteRecentAuthCommands.has(commandId) &&
    !fifteenMinuteRecentAuthCommands.has(commandId)
  ) {
    return { allowed: true, reason: "POLICY_ALLOWED" };
  }

  if (actor.riskRequiresStepUp === true || actor.authenticatedAt === undefined) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }

  const ageMilliseconds = now.getTime() - actor.authenticatedAt.getTime();
  const maximumAge = fifteenMinuteRecentAuthCommands.has(commandId) ? 900_000 : 300_000;
  if (ageMilliseconds < 0 || ageMilliseconds > maximumAge) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }

  return { allowed: true, reason: "RECENT_AUTH_VALID" };
};

export type HouseholdCommandId =
  | "IH_HOUSEHOLD_CREATE"
  | "IH_HOUSEHOLD_READ"
  | "IH_HOUSEHOLD_UPDATE"
  | "IH_INVITE_CREATE"
  | "IH_INVITE_READ"
  | "IH_INVITE_ACCEPT"
  | "IH_INVITE_DECLINE"
  | "IH_INVITE_REVOKE"
  | "IH_MEMBER_LIST"
  | "IH_MEMBER_UPDATE"
  | "IH_MEMBER_REVOKE"
  | "IH_CHILD_CREATE"
  | "IH_CHILD_READ"
  | "IH_CHILD_LIST"
  | "IH_CHILD_UPDATE"
  | "IH_CHILD_ARCHIVE"
  | "IH_DIRECTORY_READ"
  | "IH_SHARED_DEVICE_READ"
  | "IH_SHARED_DEVICE_ENABLE"
  | "IH_SHARED_DEVICE_ENTER_PARENT"
  | "IH_SHARED_DEVICE_EXIT_PARENT"
  | "IH_SHARED_DEVICE_DISABLE";

export type HouseholdRole = "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";

export interface HouseholdActorContext {
  readonly actorType: "ADULT_AUTHENTICATED" | "HOUSEHOLD_MEMBER" | "INVITED_ADULT";
  readonly role?: HouseholdRole;
  readonly membershipActive?: boolean;
  readonly authenticatedAt?: Date;
  readonly targetRole?: HouseholdRole;
  readonly requestedRole?: Exclude<HouseholdRole, "ACCOUNT_OWNER">;
  readonly childScopeGranted?: boolean;
  readonly childProfileActive?: boolean;
}

export const evaluateHouseholdCommand = (
  commandId: HouseholdCommandId,
  actor: HouseholdActorContext,
  now: Date
): AuthorizationDecision => {
  if (
    commandId === "IH_INVITE_READ" ||
    commandId === "IH_INVITE_ACCEPT" ||
    commandId === "IH_INVITE_DECLINE"
  ) {
    return actor.actorType === "INVITED_ADULT"
      ? { allowed: true, reason: "POLICY_ALLOWED" }
      : denyByDefault("INVITED_ADULT_REQUIRED");
  }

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

  if (
    commandId === "IH_HOUSEHOLD_READ" ||
    commandId === "IH_MEMBER_LIST" ||
    commandId === "IH_CHILD_LIST" ||
    commandId === "IH_SHARED_DEVICE_READ"
  ) {
    return { allowed: true, reason: "POLICY_ALLOWED" };
  }

  if (commandId === "IH_DIRECTORY_READ") {
    return actor.role === "ACCOUNT_OWNER" || actor.role === "FAMILY_ADMIN"
      ? { allowed: true, reason: "POLICY_ALLOWED" }
      : denyByDefault("ROLE_NOT_ALLOWED");
  }

  if (commandId === "IH_CHILD_READ") {
    if (actor.role !== "CAREGIVER") {
      return { allowed: true, reason: "POLICY_ALLOWED" };
    }
    return actor.childScopeGranted === true && actor.childProfileActive === true
      ? { allowed: true, reason: "EXPLICIT_CHILD_SCOPE" }
      : denyByDefault("EXPLICIT_CHILD_SCOPE_REQUIRED");
  }

  if (commandId === "IH_SHARED_DEVICE_EXIT_PARENT") {
    return { allowed: true, reason: "SAFE_EXIT_ALLOWED" };
  }

  if (commandId === "IH_SHARED_DEVICE_ENTER_PARENT") {
    if (actor.authenticatedAt === undefined) {
      return denyByDefault("RECENT_AUTH_REQUIRED");
    }
    const ageMilliseconds = now.getTime() - actor.authenticatedAt.getTime();
    return ageMilliseconds >= 0 && ageMilliseconds <= 300_000
      ? { allowed: true, reason: "RECENT_AUTH_VALID" }
      : denyByDefault("RECENT_AUTH_REQUIRED");
  }

  if (actor.role !== "ACCOUNT_OWNER" && actor.role !== "FAMILY_ADMIN") {
    return denyByDefault("ROLE_NOT_ALLOWED");
  }

  if (commandId === "IH_MEMBER_UPDATE") {
    if (actor.targetRole === undefined || actor.requestedRole === undefined) {
      return denyByDefault("TARGET_CONTEXT_REQUIRED");
    }
    if (actor.targetRole === "ACCOUNT_OWNER") {
      return denyByDefault("OWNER_CHANGE_REQUIRES_TRANSFER");
    }
    if (
      actor.role === "FAMILY_ADMIN" &&
      (actor.targetRole !== "CAREGIVER" || actor.requestedRole !== "CAREGIVER")
    ) {
      return denyByDefault("COADMIN_CAREGIVER_ONLY");
    }
  }

  if (commandId === "IH_MEMBER_REVOKE") {
    if (actor.targetRole === undefined) {
      return denyByDefault("TARGET_CONTEXT_REQUIRED");
    }
    if (actor.targetRole === "ACCOUNT_OWNER") {
      return denyByDefault("OWNER_CHANGE_REQUIRES_TRANSFER");
    }
    if (actor.role === "FAMILY_ADMIN" && actor.targetRole !== "CAREGIVER") {
      return denyByDefault("COADMIN_CAREGIVER_ONLY");
    }
  }

  if (commandId === "IH_CHILD_CREATE" || commandId === "IH_CHILD_UPDATE") {
    return { allowed: true, reason: "POLICY_ALLOWED" };
  }

  if (commandId === "IH_SHARED_DEVICE_ENABLE" || commandId === "IH_SHARED_DEVICE_DISABLE") {
    if (actor.role !== "ACCOUNT_OWNER") {
      return denyByDefault("OWNER_REQUIRED");
    }
    if (commandId === "IH_SHARED_DEVICE_ENABLE") {
      return { allowed: true, reason: "POLICY_ALLOWED" };
    }
  }

  if (actor.authenticatedAt === undefined) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }
  const ageMilliseconds = now.getTime() - actor.authenticatedAt.getTime();
  const maximumAge =
    commandId === "IH_MEMBER_REVOKE" || commandId === "IH_SHARED_DEVICE_DISABLE"
      ? 300_000
      : 900_000;
  if (ageMilliseconds < 0 || ageMilliseconds > maximumAge) {
    return denyByDefault("RECENT_AUTH_REQUIRED");
  }
  return { allowed: true, reason: "RECENT_AUTH_VALID" };
};

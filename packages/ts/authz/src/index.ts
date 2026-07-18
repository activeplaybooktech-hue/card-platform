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

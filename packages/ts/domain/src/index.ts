declare const brand: unique symbol;

export type Brand<Value, Name extends string> = Value & {
  readonly [brand]: Name;
};

export type CorrelationId = Brand<string, "CorrelationId">;
export type IdempotencyKey = Brand<string, "IdempotencyKey">;
export type TraceId = Brand<string, "TraceId">;
export type UtcIsoTimestamp = Brand<string, "UtcIsoTimestamp">;

export interface VersionedEntity<Id> {
  readonly id: Id;
  readonly version: number;
  readonly createdAt: UtcIsoTimestamp;
  readonly updatedAt: UtcIsoTimestamp;
}

export * from "./identity.js";
export * from "./household.js";

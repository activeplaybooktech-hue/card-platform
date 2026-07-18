export const SYNTHETIC_FIXTURE_MARKER = "SYNTHETIC_NON_PRODUCTION" as const;

export interface SyntheticFixture {
  readonly fixtureMarker: typeof SYNTHETIC_FIXTURE_MARKER;
}

export interface Clock {
  now(): Date;
}

export class FixedClock implements Clock {
  public constructor(private readonly value: Date) {}

  public now(): Date {
    return new Date(this.value.getTime());
  }
}

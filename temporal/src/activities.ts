export interface SmokeActivityInput {
  readonly fixtureMarker: "SYNTHETIC_NON_PRODUCTION";
  readonly message: string;
}

export const fakeSmokeActivity = (input: SmokeActivityInput): Promise<string> =>
  Promise.resolve(`smoke:${input.message}`);

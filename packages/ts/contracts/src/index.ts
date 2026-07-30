export type { paths as PlatformApiV1Paths } from "./generated/platform-api-1.0.js";
export type { paths as PlatformApiV11Paths } from "./generated/platform-api-1.1.js";
export type { paths as PlatformApiV12Paths } from "./generated/platform-api-1.2.js";
export * from "./generated/schema-types.js";

export const contractVersions = ["1.0", "1.1"] as const;
export type ContractVersion = (typeof contractVersions)[number];

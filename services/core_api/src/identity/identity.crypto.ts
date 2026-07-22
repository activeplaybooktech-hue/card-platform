import { createHmac } from "node:crypto";
import type { IdentityDigester } from "./identity.ports.js";

const canonicalize = (value: unknown): unknown => {
  if (Array.isArray(value)) {
    return value.map((item) => canonicalize(item));
  }
  if (value !== null && typeof value === "object") {
    return Object.fromEntries(
      Object.entries(value as Readonly<Record<string, unknown>>)
        .sort(([left], [right]) => left.localeCompare(right))
        .map(([key, child]) => [key, canonicalize(child)])
    );
  }
  return value;
};

export class HmacIdentityDigester implements IdentityDigester {
  public constructor(private readonly secret: string) {}

  public digest(value: string): string {
    return createHmac("sha256", this.secret).update(value, "utf8").digest("hex");
  }

  public fingerprint(value: unknown): string {
    return this.digest(JSON.stringify(canonicalize(value)));
  }

  public stableUuid(value: string): string {
    const hex = this.digest(`uuid:${value}`).slice(0, 32);
    const variant = ((Number.parseInt(hex.slice(16, 17), 16) & 0x3) | 0x8).toString(16);
    return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-5${hex.slice(13, 16)}-${variant}${hex.slice(17, 20)}-${hex.slice(20, 32)}`;
  }
}

import { describe, expect, it } from "vitest";
import { RetryableError } from "../src/index.js";

describe("error taxonomy", () => {
  it("marks only the retryable error wrapper retryable", () => {
    const error = new RetryableError("LOCAL_UNAVAILABLE", "Synthetic fixture");
    expect(error.retryable).toBe(true);
    expect(error.name).toBe("RetryableError");
  });
});

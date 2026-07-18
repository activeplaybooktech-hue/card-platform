import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { ApButton, ApTextField, ApTrustNotice } from "../src/components.js";

describe("Calm Wonder web primitives", () => {
  it("exposes loading state without leaving the action enabled", () => {
    render(<ApButton loading>Lưu</ApButton>);
    expect(screen.getByRole("button", { name: "Đang xử lý" })).toBeDisabled();
    expect(screen.getByRole("button")).toHaveAttribute("aria-busy", "true");
  });

  it("connects field errors to the input", () => {
    render(<ApTextField label="Mã minh hoạ" error="Không hợp lệ" />);
    expect(screen.getByRole("textbox", { name: /Mã minh hoạ/u })).toHaveAccessibleDescription(
      "Không hợp lệ"
    );
  });

  it("renders a visible trust notice", () => {
    render(<ApTrustNotice>SYNTHETIC_NON_PRODUCTION</ApTrustNotice>);
    expect(screen.getByText("SYNTHETIC_NON_PRODUCTION")).toBeVisible();
  });
});

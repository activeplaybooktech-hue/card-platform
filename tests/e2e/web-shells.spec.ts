import { expect, test } from "@playwright/test";

test("operator shell is visibly local and synthetic", async ({ page }) => {
  await page.goto("http://127.0.0.1:3002");
  await expect(page.getByRole("heading", { name: "Operator console foundation" })).toBeVisible();
  await expect(page.getByText(/Không có đăng nhập, dữ liệu production/u)).toBeVisible();
});

test("public shell contains no commerce implementation", async ({ page }) => {
  await page.goto("http://127.0.0.1:3003");
  await expect(page.getByRole("heading", { name: "Public web foundation" })).toBeVisible();
  await expect(page.getByText(/Không có giá, checkout/u)).toBeVisible();
  await expect(page.getByRole("button")).toHaveCount(0);
});

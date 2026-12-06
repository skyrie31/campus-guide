import { test, expect } from "@playwright/test";

// Explicit real public-read acceptance. No fixture, signup, login or mutation.
test.skip(
  process.env.RUN_DEPLOYMENT_READONLY !== "true",
  "Requires the real hosted public backend.",
);

test("independent web pages and static Flutter previews load responsively", async ({
  page,
}, info) => {
  for (const path of [
    "/",
    "/campus",
    "/procedures",
    "/ask",
    "/information",
    "/about",
    "/download",
  ]) {
    expect((await page.goto(path))?.status()).toBe(200);
    await expect(page.locator("h1")).toBeVisible();
    await expect(page.locator("iframe, flutter-view")).toHaveCount(0);
    expect(
      await page.evaluate(
        () => document.documentElement.scrollWidth <= innerWidth,
      ),
    ).toBe(true);
  }
  const preview = page.locator(".download-phone img");
  await expect(preview).toBeVisible();
  await preview.scrollIntoViewIfNeeded();
  await expect
    .poll(
      () =>
        preview.evaluate(
          (image) =>
            (image as HTMLImageElement).complete &&
            (image as HTMLImageElement).naturalWidth > 0,
        ),
      { timeout: 30000 },
    )
    .toBe(true);
  await page.screenshot({
    path: `test-results/deployment-download-${info.project.name}.png`,
    fullPage: true,
  });
});

test("production signed-out guards and invalid callback keep private routes closed", async ({
  page,
}) => {
  for (const path of ["/dashboard", "/favorites"]) {
    const response = await page.goto(path);
    await expect(page).toHaveURL(/\/auth$/);
    expect(response?.headers()["cache-control"]).toContain("no-store");
    await expect(
      page.getByRole("button", { name: "Log in", exact: true }),
    ).toBeVisible();
    await expect(
      page.getByText("Continue as Guest", { exact: true }),
    ).toHaveCount(0);
  }
  await page.goto("/auth/callback?error=access_denied&error_code=otp_expired");
  await expect(page).toHaveURL(/\/auth\?error=confirmation$/);
  await expect(page.locator(".notice.error")).toBeVisible();
});

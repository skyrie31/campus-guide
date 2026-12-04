import { test, expect } from "@playwright/test";

// Explicit configured-project check. No signup or hosted records are created.
test.skip(
  process.env.RUN_HOSTED_AUTH_GUEST_TESTS !== "true",
  "Opt in against the configured local app; ordinary preview tests remain separate.",
);

test("signed-out students are redirected from personal records", async ({
  page,
}) => {
  const response = await page.goto("/favorites");
  await expect(page).toHaveURL(/\/auth$/);
  await expect(
    page.getByRole("heading", { name: "Welcome, student" }),
  ).toBeVisible();
  await expect(page.getByLabel("Email address")).toBeVisible();
  expect(response?.headers()["cache-control"]).toContain("no-store");
  await expect(
    page.getByText("Favorites & personal notes", { exact: true }),
  ).toHaveCount(0);
});

test("missing or invalid confirmation codes produce a safe error", async ({
  page,
}) => {
  for (const path of [
    "/auth/callback",
    "/auth/callback?code=invalid-test-code",
  ]) {
    await page.goto(path);
    await expect(page).toHaveURL(/\/auth\?error=confirmation$/);
    await expect(page.locator("main [role=alert]")).toContainText(
      "The confirmation link could not be verified.",
    );
    await expect(page.getByLabel("Email address")).toBeVisible();
  }
});

test("invalid registration inputs make no signup request", async ({ page }) => {
  let signupRequests = 0;
  // Never let even a failed validation assertion create a hosted account.
  await page.route("**/auth/v1/signup**", async (route) => {
    signupRequests++;
    await route.abort();
  });
  await page.goto("/auth");
  await page
    .getByRole("button", { name: "New student? Create an account" })
    .click();
  const email = page.getByLabel("Email address");
  const password = page.getByLabel("Password", { exact: true });
  const confirm = page.getByLabel("Confirm password");
  const submit = page.getByRole("button", {
    name: "Create account",
    exact: true,
  });
  await email.fill("invalid-address");
  await password.fill("x".repeat(12));
  await confirm.fill("x".repeat(12));
  await submit.click();
  expect(
    await email.evaluate(
      (input: HTMLInputElement) => input.validity.typeMismatch,
    ),
  ).toBe(true);
  await email.fill("campusguide-validation@example.invalid");
  await password.fill("short");
  await confirm.fill("short");
  await submit.click();
  expect(
    await password.evaluate(
      (input: HTMLInputElement) => input.validity.tooShort,
    ),
  ).toBe(true);
  await password.fill("x".repeat(12));
  await confirm.fill("y".repeat(12));
  await submit.click();
  await expect(page.locator("main [role=alert]")).toContainText(
    "Passwords do not match.",
  );
  expect(signupRequests).toBe(0);
});

test("mocked login rejection releases the loading state", async ({ page }) => {
  let release!: () => void;
  const gate = new Promise<void>((resolve) => {
    release = resolve;
  });
  let tokenRequests = 0;
  await page.route("**/auth/v1/token**", async (route) => {
    tokenRequests++;
    await gate;
    await route.fulfill({
      status: 400,
      contentType: "application/json",
      body: JSON.stringify({
        code: "invalid_credentials",
        msg: "Invalid login credentials",
      }),
    });
  });
  try {
    await page.goto("/auth");
    await page
      .getByLabel("Email address")
      .fill("campusguide-validation@example.invalid");
    await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
    await page.getByRole("button", { name: "Log in", exact: true }).click();
    await expect(
      page.getByRole("button", { name: "Please wait…" }),
    ).toBeDisabled();
    await expect.poll(() => tokenRequests).toBe(1);
    release();
    await expect(page.locator("main [role=alert]")).toContainText(
      "Invalid login credentials",
    );
    await expect(
      page.getByRole("button", { name: "Log in", exact: true }),
    ).toBeEnabled();
    expect(tokenRequests).toBe(1);
  } finally {
    release();
  }
});

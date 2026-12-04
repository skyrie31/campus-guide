import { test, expect } from "@playwright/test";

import { fixtureUrl, projectUrl } from "./support/mock-auth.mjs";
test.beforeEach(async ({ page }) => {
  await page.route(projectUrl + "/**", async (route) => {
    const url = new URL(route.request().url());
    const response = await route.fetch({
      url: fixtureUrl + url.pathname + url.search,
    });
    await route.fulfill({ response });
  });
});
// Explicit configured-project check. No signup or hosted records are created.
test.skip(
  process.env.RUN_HOSTED_AUTH_GUEST_TESTS !== "true",
  "Opt in against the configured local app; ordinary preview tests remain separate.",
);

test("guest personal records show choices without revealing private data", async ({
  page,
}) => {
  const response = await page.goto("/favorites");
  await expect(page).toHaveURL(/\/favorites$/);
  await expect(
    page.getByRole("heading", { name: "Favorites & personal notes" }),
  ).toBeVisible();
  await expect(
    page.locator("main").getByRole("link", { name: "Sign In", exact: true }),
  ).toBeVisible();
  await expect(
    page.getByRole("link", { name: "Create an Account", exact: true }),
  ).toBeVisible();
  await expect(
    page.getByRole("link", { name: "Continue as Guest", exact: true }),
  ).toBeVisible();
  expect(response?.headers()["cache-control"]).toContain("no-store");
  await expect(page.locator("main textarea")).toHaveCount(0);
});

test("guest save prompt keeps browsing and opens the selected account mode", async ({
  page,
}, info) => {
  let privateWrites = 0;
  await page.route("**/rest/v1/favorites**", async (route) => {
    if (route.request().method() !== "GET") privateWrites++;
    await route.abort();
  });
  await page.goto("/content/LOC001");
  await page
    .getByRole("button", { name: "Save to favorites", exact: true })
    .click();
  const dialog = page.getByRole("dialog", { name: "Make CampusGuide yours" });
  await expect(dialog).toBeVisible();
  await expect(
    dialog.getByRole("link", { name: "Sign In", exact: true }),
  ).toHaveAttribute("href", "/auth");
  await expect(
    dialog.getByRole("link", { name: "Create an Account", exact: true }),
  ).toHaveAttribute("href", "/auth?mode=signup");
  await page.screenshot({
    path: `test-results/${info.project.name}-guest-prompt.png`,
    fullPage: true,
  });
  await dialog.getByRole("button", { name: "Continue as Guest" }).click();
  await expect(dialog).toHaveCount(0);
  await expect(page).toHaveURL(/\/content\/LOC001$/);
  await page
    .getByRole("button", { name: "Save to favorites", exact: true })
    .click();
  await page
    .getByRole("dialog")
    .getByRole("link", { name: "Create an Account", exact: true })
    .click();
  await expect(page.getByLabel("Confirm password")).toBeVisible();
  await page
    .getByRole("link", { name: "Continue as Guest", exact: true })
    .click();
  await expect(page).toHaveURL("/");
  expect(privateWrites).toBe(0);
});

test("account mode links retain an unrestricted route back to public information", async ({
  page,
}) => {
  await page.goto("/auth?mode=signup");
  await expect(page.getByLabel("Confirm password")).toBeVisible();
  await page
    .getByRole("button", { name: "Already registered? Log in" })
    .click();
  await expect(page.getByLabel("Confirm password")).toHaveCount(0);
  await page
    .getByRole("link", { name: "Continue as Guest", exact: true })
    .click();
  await expect(page).toHaveURL("/");
  await expect(page.locator("h1")).toBeVisible();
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
  await expect(page.locator("h1")).toHaveText("Create your account");
  const password = page.getByLabel("Password", { exact: true });
  const confirm = page.getByLabel("Confirm password");
  const submit = page.getByRole("button", {
    name: "Create account",
    exact: true,
  });
  await email.fill("invalid-address");
  await page.waitForTimeout(150);
  await expect(email).toHaveValue("invalid-address");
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

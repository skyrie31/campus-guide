import { test, expect } from "@playwright/test";
import { fixtureUrl, projectUrl } from "./support/mock-auth.mjs";

test.skip(
  process.env.RUN_AUTH_SIMULATION !== "true",
  "Isolated Auth fixture only.",
);
test.beforeEach(async ({ context, request }) => {
  await request.post(fixtureUrl + "/fixture/reset");
  await context.route(projectUrl + "/**", async (route) => {
    const url = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({
        url: fixtureUrl + url.pathname + url.search,
      }),
    });
  });
});
test.afterEach(async ({ context }) => {
  // Let outstanding Auth/profile requests finish before disposing their API
  // responses. Cross-tab sign-in can start a final root/provider refresh.
  await Promise.all(
    context.pages().map((page) => page.unrouteAll({ behavior: "wait" })),
  );
  await context.unrouteAll({ behavior: "wait" });
});

test("login survives a delayed root-layout refresh and persists the cookie through a reload", async ({
  page,
  context,
}) => {
  // A client navigation can reach Dashboard before the old /auth root refresh.
  // Delay only that refresh, not Auth, cookies or the protected server guard.
  await page.route("**/auth?**", async (route) => {
    if (route.request().headers().rsc === "1") {
      const response = await route.fetch();
      await new Promise((resolve) => setTimeout(resolve, 1500));
      await route.fulfill({ response });
    } else await route.continue();
  });
  await page.goto("/campus");
  if (
    !(await page
      .getByRole("navigation", { name: "Campus modules", exact: true })
      .isVisible())
  ) {
    await page
      .getByRole("button", { name: "Browse CampusGuide", exact: true })
      .click();
  }
  await page
    .getByRole("navigation", {
      name: /^(Campus modules|Mobile campus modules)$/,
    })
    .getByRole("link", { name: "Your dashboard" })
    .click();
  await expect(
    page.getByRole("heading", { name: "Welcome back.", exact: true }),
  ).toBeVisible();
  await page.getByLabel("Email address").fill("a@example.invalid");
  await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
  const loginResponse = page.waitForResponse(
    (response) => new URL(response.url()).pathname === "/auth/v1/token",
  );
  await page.getByRole("button", { name: "Log in", exact: true }).click();
  expect((await loginResponse).status()).toBe(200);
  await expect(
    page.getByRole("heading", { name: "Welcome back, student." }),
  ).toBeVisible();
  await expect(page).toHaveURL(/\/dashboard$/);
  expect(
    (await context.cookies()).some((cookie) =>
      cookie.name.includes("-auth-token"),
    ),
  ).toBe(true);
  await page.reload();
  await expect(
    page.getByRole("heading", { name: "Welcome back, student." }),
  ).toBeVisible();
});

test("valid Auth remains signed in when a profile is absent or its query fails", async ({
  page,
}) => {
  for (const status of [200, 503]) {
    await page.route("**/rest/v1/profiles?**", (route) =>
      route.fulfill({
        status,
        contentType: "application/json",
        body: JSON.stringify(
          status === 200 ? [] : { message: "Profile temporarily unavailable" },
        ),
      }),
    );
    await page.goto("/auth");
    if (
      await page
        .getByRole("heading", { name: "Welcome back.", exact: true })
        .count()
    ) {
      await page.getByLabel("Email address").fill("a@example.invalid");
      await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
      await page.getByRole("button", { name: "Log in", exact: true }).click();
    } else await page.goto("/dashboard");
    await expect(
      page.getByRole("heading", { name: "Welcome back, student." }),
    ).toBeVisible();
    await page.goto("/auth");
    await expect(page.locator(".account-profile-header")).toContainText(
      "a@example.invalid",
    );
    if (status === 503)
      await expect(page.locator(".account-page")).toContainText(
        "Your private profile could not be loaded",
        { timeout: 20000 },
      );
    await page.unroute("**/rest/v1/profiles?**");
  }
});

test("rejected credentials retain email and release the loading state", async ({
  page,
}) => {
  let release!: () => void;
  const gate = new Promise<void>((resolve) => {
    release = resolve;
  });
  await page.route("**/auth/v1/token**", async (route) => {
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
  await page.goto("/auth");
  await page.getByLabel("Email address").fill("a@example.invalid");
  await page.getByLabel("Password", { exact: true }).fill("incorrect-password");
  await page.getByRole("button", { name: "Log in", exact: true }).click();
  await expect(page.locator(".auth-spinner")).toBeVisible();
  await expect(
    page.getByRole("button", { name: "Please wait…", exact: true }),
  ).toBeDisabled();
  release();
  await expect(page.locator("main [role=alert]")).toContainText(
    "Invalid login credentials",
  );
  await expect(page.getByLabel("Email address")).toHaveValue(
    "a@example.invalid",
  );
  await expect(
    page.getByRole("button", { name: "Log in", exact: true }),
  ).toBeEnabled();
});

test("a signed-out layout observes login from another tab before client navigation", async ({
  page,
  context,
}) => {
  await page.goto("/auth");
  const other = await context.newPage();
  await other.goto("/auth");
  await other.getByLabel("Email address").fill("a@example.invalid");
  await other.getByLabel("Password", { exact: true }).fill("x".repeat(12));
  await other.getByRole("button", { name: "Log in", exact: true }).click();
  await expect(
    other.getByRole("heading", { name: "Welcome back, student." }),
  ).toBeVisible();
  await page.bringToFront();
  await page.evaluate(() => window.dispatchEvent(new Event("pageshow")));
  await expect(page.locator(".account-profile-header")).toContainText(
    "a@example.invalid",
  );
});

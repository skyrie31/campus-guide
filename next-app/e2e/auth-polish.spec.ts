import { test, expect } from "@playwright/test";
import {
  cookie,
  fixtureUrl,
  projectUrl,
  session,
} from "./support/mock-auth.mjs";

test.skip(
  process.env.RUN_AUTH_SIMULATION !== "true",
  "Requires isolated SSR/Auth fixtures; never hosted accounts.",
);
test.beforeEach(async ({ page, request }) => {
  await request.post(fixtureUrl + "/fixture/reset");
  await page.route(projectUrl + "/**", async (route) => {
    const url = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({
        url: fixtureUrl + url.pathname + url.search,
      }),
    });
  });
});

test("balanced centered forms, in-field independent eye controls and full-width actions", async ({
  page,
}, info) => {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(error.message));
  for (const signup of [false, true]) {
    await page.goto(signup ? "/auth?mode=signup" : "/auth");
    await page.evaluate(() => document.fonts.ready);
    await expect(page.locator("header")).toBeVisible();
    const password = page.getByLabel("Password", { exact: true });
    await password.fill("x".repeat(12));
    const eye = page.getByRole("button", {
      name: "Show password",
      exact: true,
    });
    await expect(eye.locator("svg")).toHaveCount(1);
    expect(await eye.innerText()).toBe("");
    await eye.click();
    await expect(password).toHaveAttribute("type", "text");
    if (signup) {
      await expect(
        page.getByLabel("Confirm password", { exact: true }),
      ).toHaveAttribute("type", "password");
      await page
        .getByRole("button", { name: "Show confirm password", exact: true })
        .click();
      await expect(
        page.getByLabel("Confirm password", { exact: true }),
      ).toHaveAttribute("type", "text");
    }
    await page
      .getByRole("button", { name: "Hide password", exact: true })
      .click();
    const geometry = await page.locator(".auth-layout").evaluate((card) => {
      const a = card.getBoundingClientRect(),
        m = document.querySelector("main")!.getBoundingClientRect();
      const inputs = [...card.querySelectorAll("input")].map((input) =>
        input.getBoundingClientRect(),
      );
      const button = card
        .querySelector(".auth-submit")!
        .getBoundingClientRect();
      const toggles = [...card.querySelectorAll(".auth-password-toggle")].every(
        (toggle) => {
          const r = toggle.getBoundingClientRect(),
            parent = toggle.parentElement!.getBoundingClientRect();
          return (
            r.x >= parent.x &&
            r.right <= parent.right &&
            r.y >= parent.y &&
            r.bottom <= parent.bottom
          );
        },
      );
      return {
        centerX: Math.abs(a.x + a.width / 2 - innerWidth / 2),
        centerY: Math.abs(a.y + a.height / 2 - (m.y + m.height / 2)),
        heights: inputs.map((r) => r.height),
        fullWidth: Math.abs(button.width - inputs[0].width),
        toggles,
        overflow: document.documentElement.scrollWidth > innerWidth,
      };
    });
    expect(geometry.centerX).toBeLessThan(1);
    expect(geometry.centerY).toBeLessThan(1);
    expect(geometry.heights.every((h) => Math.abs(h - 50) < 1)).toBe(true);
    expect(geometry.fullWidth).toBeLessThan(1);
    expect(geometry.toggles).toBe(true);
    expect(geometry.overflow).toBe(false);
    await expect(
      page.getByText("Continue as Guest", { exact: true }),
    ).toHaveCount(0);
    await page.screenshot({
      path: `test-results/${info.project.name}-auth-${signup ? "register" : "login"}.png`,
      fullPage: true,
    });
  }
  expect(errors).toEqual([]);
});

test("small phones, short keyboard viewports and landscape keep submission reachable", async ({
  page,
}, info) => {
  test.skip(
    info.project.name !== "desktop",
    "This case controls its own viewport matrix.",
  );
  for (const [width, height] of [
    [320, 568],
    [375, 667],
    [390, 420],
    [844, 390],
    [1920, 1080],
  ]) {
    await page.setViewportSize({ width, height });
    for (const path of ["/auth", "/auth?mode=signup"]) {
      await page.goto(path);
      await page.getByLabel("Password", { exact: true }).focus();
      await page.locator(".auth-submit").scrollIntoViewIfNeeded();
      await expect(page.locator(".auth-submit")).toBeInViewport();
      expect(
        await page.evaluate(
          () => document.documentElement.scrollWidth <= innerWidth,
        ),
      ).toBe(true);
      if (width <= 700)
        await expect(page.locator(".auth-brand-story")).toBeHidden();
    }
  }
});

test("mock registration preserves email confirmation then confirmed callback reaches dashboard", async ({
  page,
}) => {
  await page.route("**/auth/v1/signup**", async (route) => {
    expect(new URL(route.request().url()).searchParams.get("redirect_to")).toBe(
      new URL("/auth/callback", page.url()).href,
    );
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        user: { ...session(0).user, email_confirmed_at: null },
        session: null,
      }),
    });
  });
  await page.goto("/auth?mode=signup");
  await page.getByLabel("Email address").fill("a@example.invalid");
  await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
  await page
    .getByLabel("Confirm password", { exact: true })
    .fill("x".repeat(12));
  await page
    .getByRole("button", { name: "Create account", exact: true })
    .click();
  await expect(page.getByRole("status")).toContainText(
    "Check your email to confirm",
  );
  await expect(page.getByLabel("Password", { exact: true })).toHaveValue("");
  await expect(page).toHaveURL(/\/auth\?mode=signup$/);
  // Synthetic code handled only by the isolated fixture; no real email/JWT exchange.
  await page.goto("/auth/callback?code=confirmed-ui-test-code");
  await expect(page).toHaveURL(/\/dashboard$/);
  await expect(
    page.getByRole("heading", { name: "Welcome back, student." }),
  ).toBeVisible();
});

test("successful login loads dashboard; logout and direct portal requests require authentication", async ({
  page,
}) => {
  let release!: () => void;
  const gate = new Promise<void>((resolve) => {
    release = resolve;
  });
  let requests = 0;
  await page.route("**/auth/v1/token**", async (route) => {
    requests++;
    await gate;
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify(session(0)),
    });
  });
  try {
    await page.goto("/auth");
    await page.getByLabel("Email address").fill("a@example.invalid");
    await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
    await page.getByRole("button", { name: "Log in", exact: true }).click();
    await expect(
      page.getByRole("button", { name: "Please wait…", exact: true }),
    ).toBeDisabled();
    await expect(page.getByLabel("Email address")).toBeDisabled();
    await expect(page.locator(".auth-spinner")).toBeVisible();
    release();
    await expect(page).toHaveURL(/\/dashboard$/);
    expect(requests).toBe(1);
    await page.goto("/auth");
    await page.getByRole("button", { name: "Log out", exact: true }).click();
    await page
      .getByRole("dialog", { name: "Log out of CampusGuide?" })
      .getByRole("button", { name: "Log out", exact: true })
      .click();
    await expect(page).toHaveURL(/\/auth$/);
    await expect(page.getByRole("heading", { name: "Welcome back." })).toBeVisible();
    for (const path of ["/dashboard", "/favorites"]) {
      await page.goto(path);
      await expect(page).toHaveURL(/\/auth$/);
      await expect(page.locator("main")).not.toContainText("Private reminder");
    }
  } finally {
    release();
  }
});

test("unconfirmed sessions are rejected by login and by protected server routes", async ({
  page,
  context,
  request,
}) => {
  await page.route("**/auth/v1/token**", async (route) => {
    const data = session(0);
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        ...data,
        user: { ...data.user, email_confirmed_at: null },
      }),
    });
  });
  await page.goto("/auth");
  await page.getByLabel("Email address").fill("a@example.invalid");
  await page.getByLabel("Password", { exact: true }).fill("x".repeat(12));
  await page.getByRole("button", { name: "Log in", exact: true }).click();
  await expect(page.locator("main").getByRole("alert")).toContainText(
    "Confirm your email before signing in",
  );
  await context.addCookies([cookie(0)]);
  await request.post(fixtureUrl + "/fixture/unconfirmed");
  for (const path of ["/dashboard", "/favorites"]) {
    await page.goto(path);
    await expect(page).toHaveURL(/\/auth$/);
    await expect(page.locator("main textarea")).toHaveCount(0);
  }
});

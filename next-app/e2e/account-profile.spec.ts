import { test, expect } from "@playwright/test";
import { cookie, fixtureUrl, projectUrl } from "./support/mock-auth.mjs";
test.skip(
  process.env.RUN_AUTH_SIMULATION !== "true",
  "Requires isolated profile/Auth/storage fixtures; never hosted users.",
);
test.beforeEach(async ({ context, page, request }) => {
  await request.post(fixtureUrl + "/fixture/reset");
  await context.addCookies([cookie(0)]);
  await page.route(projectUrl + "/**", async (route) => {
    const u = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({ url: fixtureUrl + u.pathname + u.search }),
    });
  });
});
const png = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAACXBIWXMAAAPoAAAD6AG1e1JrAAAAEUlEQVQImWMQCbHGihiGlgQA4ukoweuvbKMAAAAASUVORK5CYII=",
  "base64",
);

test("Account confirmations stay centered after scrolling, fit short screens and lock background scrolling", async ({
  page,
}, info) => {
  await page.goto("/auth");
  await expect(
    page.getByRole("button", { name: "Edit Profile", exact: true }),
  ).toBeEnabled();
  const viewport = page.viewportSize()!;
  const sizes =
    info.project.name === "desktop"
      ? [viewport, { width: 320, height: 360 }, { width: 844, height: 390 }]
      : [viewport];
  const assertPanel = async () => {
    const box = (await page.locator(".account-dialog").boundingBox())!;
    const size = page.viewportSize()!;
    expect(Math.abs(box.x + box.width / 2 - size.width / 2)).toBeLessThan(2);
    expect(Math.abs(box.y + box.height / 2 - size.height / 2)).toBeLessThan(2);
    expect(box.x).toBeGreaterThanOrEqual(16);
    expect(box.y).toBeGreaterThanOrEqual(16);
    expect(box.x + box.width).toBeLessThanOrEqual(size.width - 16);
    expect(box.y + box.height).toBeLessThanOrEqual(size.height - 16);
  };
  for (const size of sizes) {
    await page.setViewportSize(size);
    await page.getByRole("button", { name: "Log out", exact: true }).click();
    const dialog = page.getByRole("dialog", {
      name: "Log out of CampusGuide?",
    });
    await expect(dialog).toBeVisible();
    await expect(dialog).toHaveCSS("position", "fixed");
    await expect(dialog).toHaveCSS("z-index", "600");
    await assertPanel();
    await expect(page.locator("body")).toHaveCSS("overflow", "hidden");
    const top = await page.evaluate(() => scrollY);
    await page.mouse.move(5, 5);
    await page.mouse.wheel(0, -500);
    await page.evaluate(() => new Promise(requestAnimationFrame));
    expect(await page.evaluate(() => scrollY)).toBe(top);
    await page.screenshot({
      path: `test-results/${info.project.name}-logout-centered-${size.width}.png`,
    });
    await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
    await expect(page.locator("body")).not.toHaveCSS("overflow", "hidden");
  }
  await page.setViewportSize(viewport);
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page.getByLabel("Full name", { exact: true }).fill("Unsaved fixture");
  await page.getByRole("button", { name: "Cancel", exact: true }).click();
  const discard = page.getByRole("dialog", {
    name: "Discard unsaved changes?",
  });
  await expect(discard).toBeVisible();
  await assertPanel();
  await expect(page.locator("body")).toHaveCSS("overflow", "hidden");
  await page.screenshot({
    path: `test-results/${info.project.name}-discard-centered.png`,
  });
  await page.keyboard.press("Escape");
  await expect(discard).not.toBeVisible();
  await expect(page.getByLabel("Full name", { exact: true })).toHaveValue(
    "Unsaved fixture",
  );
  await expect(page.locator("body")).not.toHaveCSS("overflow", "hidden");
});

test("actual user profile, edit/save and refresh synchronize dashboard/navigation display", async ({
  page,
  request,
}, info) => {
  const errors: string[] = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await page.goto("/auth");
  await expect(page.locator(".account-profile-header h2")).toHaveText("Alex");
  await expect(page.locator(".account-profile-header")).toContainText(
    "a@example.invalid",
  );
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page.getByLabel("Full name", { exact: true }).fill("Updated Student A");
  await page
    .getByLabel("Preferred display name", { exact: true })
    .fill("Campus Alex");
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator(".account-profile-header h2")).toHaveText(
    "Campus Alex",
  );
  await expect(page.locator(".account-page")).toContainText(
    "Profile changes saved.",
  );
  await request.post(fixtureUrl + "/fixture/profile-change");
  await page
    .getByRole("button", { name: "Refresh account", exact: true })
    .click();
  await expect(page.locator(".account-profile-header h2")).toHaveText(
    "Changed on another platform",
  );
  await page.goto("/dashboard");
  await expect(page.locator(".dashboard-account")).toContainText(
    "Changed on another platform",
  );
  await expect(page.locator("header .profile-identity")).toContainText(
    "Changed on another platform",
  );
  await page.goto("/auth");
  await expect(page.locator(".account-profile-header h2")).toHaveText(
    "Changed on another platform",
  );
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= innerWidth,
    ),
  ).toBe(true);
  await page.screenshot({
    path: `test-results/${info.project.name}-account-profile.png`,
    fullPage: true,
  });
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page.screenshot({
    path: `test-results/${info.project.name}-account-editor.png`,
    fullPage: true,
  });
  expect(errors).toEqual([]);
});
test("unsaved edits require confirmation for Cancel, navigation and browser Back", async ({
  page,
}) => {
  await page.goto("/dashboard");
  await page.goto("/auth");
  await expect(
    page.getByRole("button", { name: "Edit Profile", exact: true }),
  ).toBeEnabled();
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page.getByLabel("Full name", { exact: true }).fill("Unsaved");
  await page.getByRole("button", { name: "Cancel", exact: true }).click();
  const dialog = page.getByRole("dialog", { name: "Discard unsaved changes?" });
  await expect(dialog).toBeVisible();
  await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
  await expect(page.getByLabel("Full name", { exact: true })).toHaveValue(
    "Unsaved",
  );
  await page.goBack();
  await expect(dialog).toBeVisible();
  await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
  await page.locator("header .brand").click();
  await expect(dialog).toBeVisible();
  await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
  await page.getByRole("button", { name: "Cancel", exact: true }).click();
  await dialog
    .getByRole("button", { name: "Discard changes", exact: true })
    .click();
  await expect(page.locator(".account-profile-header h2")).toHaveText("Alex");
});
test("private avatar upload/removal and invalid image validation", async ({
  page,
}) => {
  await page.goto("/auth");
  await expect(
    page.getByRole("button", { name: "Edit Profile", exact: true }),
  ).toBeEnabled();
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page
    .getByLabel("Change profile picture", { exact: true })
    .setInputFiles({ name: "avatar.png", mimeType: "image/png", buffer: png });
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(
    page.locator(".account-profile-header .profile-avatar img"),
  ).toBeVisible();
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page
    .getByRole("button", { name: "Remove profile picture", exact: true })
    .click();
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(
    page.locator(".account-profile-header .profile-avatar img"),
  ).toHaveCount(0);
  await page.getByRole("button", { name: "Edit Profile", exact: true }).click();
  await page
    .getByLabel("Change profile picture", { exact: true })
    .setInputFiles({
      name: "too-big.png",
      mimeType: "image/png",
      buffer: Buffer.alloc(2097153),
    });
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator("main [role=alert]")).toContainText(
    "no larger than 2 MB",
  );
  await page
    .getByLabel("Change profile picture", { exact: true })
    .setInputFiles({
      name: "unsafe.svg",
      mimeType: "image/svg+xml",
      buffer: Buffer.from("<svg/>"),
    });
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator("main [role=alert]")).toContainText(
    "valid JPEG, PNG or WebP",
  );
});
test("secure password and email updates require current credentials and preserve pending verification", async ({
  page,
  request,
}) => {
  let writes = 0;
  await page.route("**/auth/v1/user", async (route) => {
    if (route.request().method() === "PUT") writes++;
    const u = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({ url: fixtureUrl + u.pathname + u.search }),
    });
  });
  await page.goto("/auth");
  await page
    .getByRole("button", { name: "Change password", exact: true })
    .click();
  await page
    .getByLabel("Current password", { exact: true })
    .fill("x".repeat(12));
  await page.getByLabel("New password", { exact: true }).fill("y".repeat(12));
  await page
    .getByLabel("Confirm new password", { exact: true })
    .fill("z".repeat(12));
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator("main [role=alert]")).toContainText("matching");
  expect(writes).toBe(0);
  await page
    .getByLabel("Confirm new password", { exact: true })
    .fill("y".repeat(12));
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator(".account-page")).toContainText(
    "Password changed securely.",
  );
  expect(writes).toBe(1);
  await page
    .getByRole("button", { name: "Update email address", exact: true })
    .click();
  await page
    .getByLabel("Current password", { exact: true })
    .fill("x".repeat(12));
  await page
    .getByLabel("New email address", { exact: true })
    .fill("updated@example.invalid");
  await page.getByRole("button", { name: "Save Changes", exact: true }).click();
  await expect(page.locator(".account-page")).toContainText(
    "Check the confirmation emails",
  );
  await expect(page.locator(".account-profile-header")).toContainText(
    "a@example.invalid",
  );
  await request.post(fixtureUrl + "/fixture/confirm-email");
  await page
    .getByRole("button", { name: "Refresh account", exact: true })
    .click();
  await expect(page.locator(".account-profile-header")).toContainText(
    "updated@example.invalid",
  );
});
test("logout Cancel keeps session; confirmation clears private UI and prevents protected Back access", async ({
  page,
}) => {
  let logouts = 0;
  await page.route("**/auth/v1/logout**", async (route) => {
    logouts++;
    const u = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({ url: fixtureUrl + u.pathname + u.search }),
    });
  });
  await page.goto("/dashboard");
  await page.goto("/auth");
  await expect(page.locator(".account-profile-header h2")).toHaveText("Alex");
  await page.getByRole("button", { name: "Log out", exact: true }).click();
  const dialog = page.getByRole("dialog", { name: "Log out of CampusGuide?" });
  await expect(dialog).toContainText(
    "Your saved locations, procedures, and personal notes will remain in your account.",
  );
  await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
  expect(logouts).toBe(0);
  await page.getByRole("button", { name: "Log out", exact: true }).click();
  await dialog.getByRole("button", { name: "Log out", exact: true }).click();
  await expect(
    page.getByRole("heading", { name: "Welcome back." }),
  ).toBeVisible();
  expect(logouts).toBe(1);
  await page.goBack();
  await expect(page).toHaveURL(/\/auth$/);
  await expect(page.locator(".account-profile-header")).toHaveCount(0);
});
test("failed logout reports a readable error and switching owners clears private profile", async ({
  page,
  context,
}) => {
  await page.goto("/auth");
  await expect(page.locator(".account-profile-header h2")).toHaveText("Alex");
  await page.route("**/auth/v1/logout**", (route) =>
    route.fulfill({
      status: 500,
      contentType: "application/json",
      body: JSON.stringify({ msg: "Temporary failure" }),
    }),
  );
  await page.getByRole("button", { name: "Log out", exact: true }).click();
  await page
    .getByRole("dialog", { name: "Log out of CampusGuide?" })
    .getByRole("button", { name: "Log out", exact: true })
    .click();
  await expect(page.locator("main [role=alert]")).toContainText(
    /Unable to log out|remote sign-out could not be confirmed/,
  );
  await context.addCookies([cookie(1)]);
  await page.reload();
  await expect(page.locator(".account-profile-header h2")).toHaveText("Bea");
  await expect(page.locator(".account-page")).not.toContainText("Student A");
});

import { test, expect } from "@playwright/test";
import {
  appUrl,
  cookie,
  fixtureUrl,
  projectUrl,
} from "./support/mock-auth.mjs";

// Synthetic sessions and a dedicated SSR process/loopback API, never hosted users.
test.skip(
  process.env.RUN_AUTH_SIMULATION !== "true",
  "Requires isolated Auth fixture and SSR preload.",
);
test.use({ baseURL: appUrl });
test.beforeEach(async ({ context, page, request }) => {
  await request.post(fixtureUrl + "/fixture/reset");
  await context.addCookies([cookie(0)]);
  await page.route(projectUrl + "/**", async (route) => {
    const url = new URL(route.request().url());
    const response = await route.fetch({
      url: fixtureUrl + url.pathname + url.search,
    });
    await route.fulfill({ response });
  });
});

test("signed-in students save directly and see their own personal records", async ({
  page,
}) => {
  await page.goto("/content/PROC001");
  await page
    .getByRole("button", { name: "Save to favorites", exact: true })
    .click();
  await expect(page.getByRole("status")).toContainText(
    "Saved to your favorites.",
  );
  await expect(page.getByRole("dialog")).toHaveCount(0);
  await page.goto("/favorites");
  await expect(page.getByLabel("Edit note")).toHaveValue("Private reminder A");
  await expect(page.locator("main")).not.toContainText("Private reminder B");
  await expect(
    page.getByRole("link", { name: "Enrollment", exact: true }),
  ).toBeVisible();
});

test("refresh replaces saved records changed by another client", async ({
  page,
  request,
}) => {
  await page.goto("/favorites");
  await expect(page.getByLabel("Edit note")).toHaveValue("Private reminder A");
  await request.post(fixtureUrl + "/fixture/change-note");
  await page.getByRole("button", { name: "Refresh saved records" }).click();
  await expect(page.getByLabel("Edit note")).toHaveValue(
    "Changed by another client",
  );
});

test("switching accounts and signing out clears the prior personal UI", async ({
  page,
  context,
}) => {
  await page.goto("/favorites");
  await expect(page.getByLabel("Edit note")).toHaveValue("Private reminder A");
  await context.addCookies([cookie(1)]);
  await page.reload();
  await expect(page.getByLabel("Edit note")).toHaveValue("Private reminder B");
  await page.goto("/auth");
  await page.getByRole("button", { name: "Log out" }).click();
  await page
    .getByRole("dialog", { name: "Log out of CampusGuide?" })
    .getByRole("button", { name: "Log out", exact: true })
    .click();
  await expect(page).toHaveURL(appUrl + "/auth");
  await expect(page.getByRole("heading", { name: "Welcome back." })).toBeVisible();
  await page.goto("/favorites");
  await expect(
    page.locator("main").getByRole("link", { name: "Sign up", exact: true }),
  ).toBeVisible();
  await expect(page.getByLabel("Edit note")).toHaveCount(0);
});

test("synthetic notes CRUD, cascading favorite removal and private global search", async ({
  page,
  context,
}) => {
  await page.goto("/search");
  await page
    .getByLabel("Search the campus guide", { exact: true })
    .fill("Private reminder");
  await expect(page.locator("main")).toContainText("Private reminder A");
  await expect(page.locator("main")).not.toContainText("Private reminder B");
  await page.goto("/favorites");
  await page
    .getByLabel("Edit note", { exact: true })
    .fill("Synthetic revised reminder");
  await page.getByRole("button", { name: "Save changes", exact: true }).click();
  await expect(page.getByRole("status")).toHaveText("Note updated.");
  await page
    .getByLabel("Add a personal note", { exact: true })
    .fill("Synthetic added reminder");
  await page.getByRole("button", { name: "Add note", exact: true }).click();
  await expect(page.getByLabel("Edit note")).toHaveCount(2);
  page.once("dialog", (dialog) => dialog.accept());
  await page
    .getByRole("button", { name: "Delete note", exact: true })
    .last()
    .click();
  await expect(page.getByLabel("Edit note")).toHaveCount(1);
  page.once("dialog", (dialog) => dialog.accept());
  await page
    .getByRole("button", { name: "Remove favorite", exact: true })
    .click();
  await expect(page.getByLabel("Edit note")).toHaveCount(0);
  await expect(page.locator("main")).toContainText("Your favorites start here");
  await context.addCookies([cookie(1)]);
  await page.goto("/search");
  await page
    .getByLabel("Search the campus guide", { exact: true })
    .fill("Private reminder");
  await expect(page.locator("main")).toContainText("Private reminder B");
  await expect(page.locator("main")).not.toContainText(
    "Synthetic revised reminder",
  );
});

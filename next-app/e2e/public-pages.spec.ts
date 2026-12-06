import { test, expect } from "@playwright/test";
import { fixtureUrl, projectUrl } from "./support/mock-auth.mjs";
test.beforeEach(async ({ page }) => {
  await page.route(projectUrl + "/**", async (route) => {
    const u = new URL(route.request().url());
    const response = await route.fetch({
      url: fixtureUrl + u.pathname + u.search,
    });
    await route.fulfill({ response });
  });
});
test("public routes, all catalog detail links, assets, responsive layout and errors", async ({
  page,
}, info) => {
  const errors: string[] = [];
  page.on("pageerror", (e) => errors.push(e.message));
  for (const path of [
    "/",
    "/campus",
    "/procedures",
    "/ask",
    "/information",
    "/favorites",
    "/auth",
    "/dashboard",
    "/search",
    "/about",
    "/download",
  ]) {
    expect((await page.goto(path))?.status(), path).toBe(200);
    await expect(page.locator("h1")).toBeVisible();
    await page.waitForLoadState("networkidle");
    expect(
      await page.evaluate(
        () => document.documentElement.scrollWidth <= innerWidth,
      ),
      "Overflow " + path,
    ).toBe(true);
    if (path === "/favorites" || path === "/dashboard")
      await expect(
        page
          .locator("main")
          .getByRole("link", { name: "Sign up", exact: true }),
      ).toBeVisible();
    if (["/information", "/procedures", "/campus"].includes(path)) {
      const links = await page
        .locator('main a[href^="/content/"]')
        .evaluateAll((a) => [
          ...new Set(a.map((x) => x.getAttribute("href")!)),
        ]);
      for (const href of links)
        expect((await page.request.get(href)).status(), href).toBe(200);
    }
  }
  await page.goto("/");
  await page.screenshot({
    path: `test-results/${info.project.name}-home.png`,
    fullPage: true,
  });
  expect(errors).toEqual([]);
});
test("location search, categories, route geometry, zoom, pan, reset and fullscreen", async ({
  page,
}, info) => {
  await page.goto("/campus");
  await page.getByLabel("Search locations", { exact: true }).fill("library");
  await expect(page.locator(".location-row")).toHaveCount(1);
  await page.getByLabel("Search locations", { exact: true }).fill("");
  await page.getByRole("button", { name: "Services", exact: true }).click();
  await expect(page.locator(".location-row")).toHaveCount(1);
  await expect(page.locator(".location-row")).toContainText(
    "Student Affairs Office",
  );
  await page.getByRole("button", { name: "All", exact: true }).click();
  await expect(page.locator(".location-row")).toHaveCount(65);
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("REF");
  await page.getByLabel("Destination", { exact: true }).selectOption("LOC002");
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator("[data-testid=walking-route]")).toBeVisible();
  await expect(page.locator(".route-steps")).toContainText("southeast");
  const map = page.locator("[data-testid=campus-map]"),
    stage = page.locator("[data-testid=map-stage]");
  await page.getByRole("button", { name: "Reset map", exact: true }).click();
  await page.getByRole("button", { name: "Zoom in", exact: true }).click();
  await expect(map.getByText("150%", { exact: true })).toBeVisible();
  await page.locator(".map-viewport").focus();
  await page.keyboard.press("ArrowRight");
  await expect(stage).toHaveAttribute("style", /translate\(-30px/);
  await page.getByRole("button", { name: "Reset map", exact: true }).click();
  await expect(map.getByText("100%", { exact: true })).toBeVisible();
  const aligned = await page.locator(".map-stage").evaluate((el) => {
    const a = el.querySelector("img")!.getBoundingClientRect(),
      b = el.querySelector("svg")!.getBoundingClientRect();
    return (
      Math.abs(a.x - b.x) < 1 &&
      Math.abs(a.y - b.y) < 1 &&
      Math.abs(a.width - b.width) < 1 &&
      Math.abs(a.height - b.height) < 1
    );
  });
  expect(aligned).toBe(true);
  await page
    .getByRole("button", { name: "Full-screen map", exact: true })
    .click();
  await expect(map).toHaveClass(/fullscreen/);
  expect(
    await map.evaluate((element) => {
      const bounds = element.getBoundingClientRect();
      return [0.1, 0.5, 0.9].every((x) =>
        [24, bounds.height * 0.5, bounds.height * 0.95].every((y) => {
          const top = document.elementFromPoint(
            bounds.x + bounds.width * x,
            bounds.y + y,
          );
          return top !== null && element.contains(top);
        }),
      );
    }),
    "Expanded map must cover the header and outside route instructions",
  ).toBe(true);
  await page.screenshot({ path: `test-results/${info.project.name}-map.png` });
  await page.keyboard.press("Escape");
  await expect(map).not.toHaveClass(/fullscreen/);
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("LOC001");
  await page
    .getByRole("button", { name: "Swap starting location and destination" })
    .click();
  await expect(
    page.getByLabel("Starting location", { exact: true }),
  ).toHaveValue("LOC002");
  await expect(page.getByLabel("Destination", { exact: true })).toHaveValue(
    "LOC001",
  );
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator("[data-testid=walking-route]")).toBeVisible();
  await page
    .getByLabel("Destination", { exact: true })
    .selectOption({ label: "Freshwater Hatchery" });
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator(".route-results")).toContainText(
    "Walking directions are not yet available",
  );
  await expect(page.locator("[data-testid=walking-route]")).toHaveCount(0);
});
test("conversational questions, context, ID, ambiguity and unknown resources", async ({
  page,
}) => {
  await page.goto("/ask");
  const input = page.getByLabel("Ask a campus question", { exact: true });
  const send = page.getByRole("button", { name: "Send question" });
  for (const q of [
    "reg",
    "ID",
    "Where is the registrar?",
    "How do I get there?",
    "Where is IAAS?",
    "football betting",
  ]) {
    await input.fill(q);
    await send.click();
  }
  const answers = page.locator(".campus-answer");
  await expect(answers.nth(0)).toContainText("No matching information found");
  await expect(answers.nth(1)).toContainText("Student ID");
  await expect(answers.nth(2)).toContainText("Administration Building");
  await expect(answers.nth(3)).toContainText("physical verification pending");
  await expect(answers.nth(4).locator("button")).not.toHaveCount(0);
  await expect(answers.nth(5)).toContainText("No matching information found");
  await page.getByRole("button", { name: "Clear conversation" }).click();
  await expect(answers).toHaveCount(0);
  expect((await page.goto("/content/DOES-NOT-EXIST"))?.status()).toBe(404);
  await expect(
    page.getByRole("heading", { name: "Page not found" }),
  ).toBeVisible();
});

test("refreshing map data honors a newly published synthetic path closure", async ({
  page,
  request,
}) => {
  await request.post(fixtureUrl + "/fixture/reset");
  await page.goto("/campus?to=LOC002");
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("REF");
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator("[data-testid=walking-route]")).toBeVisible();
  await request.post(fixtureUrl + "/fixture/close-path");
  await page
    .getByRole("button", { name: "Refresh map data", exact: true })
    .click();
  await expect(
    page.getByRole("button", { name: "Refresh map data", exact: true }),
  ).toBeEnabled();
  await expect(page.locator("[data-testid=walking-route]")).toHaveCount(0);
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("REF");
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator(".route-results")).toContainText(
    "Walking directions are not yet available",
  );
  await expect(page.locator("[data-testid=walking-route]")).toHaveCount(0);
  await request.post(fixtureUrl + "/fixture/reset");
});

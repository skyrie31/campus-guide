import { test, expect } from "@playwright/test";
import { fixtureUrl, projectUrl } from "./support/mock-auth.mjs";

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

test("western, southern and northern routes, explicit swapping, reference reversal and map alignment", async ({
  page,
}, info) => {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(error.message));
  await page.goto("/campus");
  const start = page.getByLabel("Starting location", { exact: true });
  const destination = page.getByLabel("Destination", { exact: true });
  for (const [from, to] of [
    ["LOC035", "LOC061"],
    ["LOC013", "LOC064"],
    ["LOC021", "LOC027"],
    ["LOC065", "LOC050"],
  ]) {
    await start.selectOption(from);
    await destination.selectOption(to);
    await page
      .getByRole("button", { name: "Get Directions", exact: true })
      .click();
    await expect(page.getByTestId("walking-route")).toBeVisible();
    await expect(page.locator(".route-steps li").last()).toContainText(
      `location ${Number(to.slice(3))}`,
    );
    await page
      .getByRole("button", { name: "Swap starting location and destination" })
      .click();
    await expect(start).toHaveValue(to);
    await expect(destination).toHaveValue(from);
    await expect(page.getByTestId("walking-route")).toHaveCount(0);
    await page
      .getByRole("button", { name: "Get Directions", exact: true })
      .click();
    await expect(page.getByTestId("walking-route")).toBeVisible();
    await expect(page.locator(".route-steps li").last()).toContainText(
      `location ${Number(from.slice(3))}`,
    );
  }
  await page.goto("/campus?from=LOC064&to=REF");
  await expect(destination).toHaveValue("REF");
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.getByTestId("walking-route")).toBeVisible();
  await expect(page.locator(".route-steps li").last()).toContainText(
    "printed YOU ARE HERE",
  );
  await page
    .getByRole("button", { name: "Swap starting location and destination" })
    .click();
  await expect(start).toHaveValue("REF");
  await expect(destination).toHaveValue("LOC064");
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.getByTestId("walking-route")).toBeVisible();
  await page.getByRole("button", { name: "Reset map", exact: true }).click();
  const aligned = await page.getByTestId("map-stage").evaluate((stage) => {
    const a = stage.querySelector("img")!.getBoundingClientRect(),
      b = stage.querySelector("svg")!.getBoundingClientRect();
    return ["x", "y", "width", "height"].every(
      (key) =>
        Math.abs(
          (a[key as keyof DOMRect] as number) -
            (b[key as keyof DOMRect] as number),
        ) < 1,
    );
  });
  expect(aligned).toBe(true);
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= innerWidth,
    ),
  ).toBe(true);
  await page.locator(".campus-layout").screenshot({
    path: `test-results/${info.project.name}-locator-completion.png`,
  });
  expect(errors).toEqual([]);
});

test("shared cottage lanes and all seven unmarked approaches give honest position-only guidance", async ({
  page,
}) => {
  await page.goto("/campus?from=LOC033&to=LOC038");
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator(".route-results")).toContainText(
    "does not imply the same building",
  );
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("LOC002");
  for (const to of [
    "LOC049",
    "LOC053",
    "LOC054",
    "LOC055",
    "LOC056",
    "LOC057",
    "LOC058",
  ]) {
    await page.getByLabel("Destination", { exact: true }).selectOption(to);
    await page
      .getByRole("button", { name: "Get Directions", exact: true })
      .click();
    await expect(page.locator(".route-results")).toContainText(
      "Walking directions are not yet available",
    );
    await expect(page.locator(".route-results")).toContainText(
      to === "LOC049"
        ? "Academic Building area"
        : "connected pedestrian approach",
    );
    await expect(page.getByTestId("walking-route")).toHaveCount(0);
  }
  await page
    .getByLabel("Starting location", { exact: true })
    .selectOption("LOC049");
  await page.getByLabel("Destination", { exact: true }).selectOption("LOC002");
  await page
    .getByRole("button", { name: "Get Directions", exact: true })
    .click();
  await expect(page.locator(".route-results")).toContainText(
    "Academic Building area",
  );
  await expect(page.locator(".route-disclaimer")).toContainText(
    "Map-based guidance — physical verification pending.",
  );
});

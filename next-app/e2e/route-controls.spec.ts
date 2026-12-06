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

test("empty defaults, explicit generation, swap and complete clear preserve permanent markers", async ({
  page,
}, info) => {
  await page.goto("/campus");
  const start = page.getByLabel("Starting location", { exact: true });
  const destination = page.getByLabel("Destination", { exact: true });
  const generate = page.getByRole("button", {
    name: "Get Directions",
    exact: true,
  });
  const clear = page.getByRole("button", { name: "Clear Route", exact: true });
  const map = page.getByTestId("campus-map");
  const markers = page.locator("[data-location-id]");
  const initialMarkers = await markers.count();
  expect(initialMarkers).toBeGreaterThan(0);
  const expectEmpty = async () => {
    await expect(start).toHaveValue("");
    await expect(destination).toHaveValue("");
    await expect(start.locator("option:checked")).toHaveText(
      "Select starting location",
    );
    await expect(destination.locator("option:checked")).toHaveText(
      "Select destination",
    );
    await expect(generate).toBeDisabled();
    await expect(page.getByTestId("walking-route")).toHaveCount(0);
    await expect(
      page.locator("[data-route-step], .route-results, .route-steps"),
    ).toHaveCount(0);
    await expect(map.getByText("100%", { exact: true })).toBeVisible();
    await expect(page.getByTestId("map-stage")).toHaveAttribute(
      "style",
      /translate\(0px, 0px\) scale\(1\)/,
    );
    await expect(markers).toHaveCount(initialMarkers);
  };
  await expectEmpty();
  await map.getByRole("button", { name: "Zoom in", exact: true }).click();
  await clear.click(); // Clear also resets an explored map with no route.
  await expectEmpty();
  await start.selectOption("REF");
  await expect(generate).toBeDisabled();
  await expect(destination.locator('option[value="REF"]')).toBeDisabled();
  await destination.selectOption("LOC002");
  await expect(start.locator('option[value="LOC002"]')).toBeDisabled();
  await expect(generate).toBeEnabled();
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await generate.click();
  await expect(page.getByTestId("walking-route")).toBeVisible();
  await expect(page.locator("[data-route-step]").first()).toBeVisible();
  await page
    .getByRole("button", { name: "Swap starting location and destination" })
    .click();
  await expect(start).toHaveValue("LOC002");
  await expect(destination).toHaveValue("REF");
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await expect(page.locator(".route-results")).toHaveCount(0);
  await generate.click();
  await expect(page.getByTestId("walking-route")).toBeVisible();
  await map.getByRole("button", { name: "Zoom in", exact: true }).click();
  await page.locator(".map-viewport").focus();
  await page.keyboard.press("ArrowRight");
  await clear.click();
  await expectEmpty();
  await start.selectOption("REF");
  await destination.selectOption("LOC049");
  await generate.click();
  await expect(page.locator(".route-results .notice")).toBeVisible();
  await clear.click();
  await expectEmpty();
  await map.screenshot({
    path: `test-results/${info.project.name}-cleared-route.png`,
  });
});

test("contextual links prefill only explicit choices and clearing removes their URL state", async ({
  page,
}) => {
  await page.goto("/campus?from=REF&to=LOC002");
  await expect(page.getByTestId("walking-route")).toHaveCount(0);
  await page.getByRole("button", { name: "Clear Route", exact: true }).click();
  await expect(page).toHaveURL(/\/campus$/);
  await page
    .getByRole("button", { name: "Refresh map data", exact: true })
    .click();
  await expect(
    page.getByLabel("Starting location", { exact: true }),
  ).toHaveValue("");
  await expect(page.getByLabel("Destination", { exact: true })).toHaveValue("");
  await expect(
    page.getByRole("button", { name: "Get Directions", exact: true }),
  ).toBeDisabled();
});

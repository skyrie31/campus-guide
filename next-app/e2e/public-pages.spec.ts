import { test, expect } from "@playwright/test";
test("public routes, all catalog detail links, assets, responsive layout and errors", async ({
  page,
}, info) => {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("console", (msg) => {
    if (msg.type() === "error") errors.push(msg.text());
  });
  page.on("requestfailed", (request) => {
    if (request.failure()?.errorText !== "net::ERR_ABORTED")
      errors.push(`Failed request: ${request.url()}`);
  });
  for (const path of [
    "/",
    "/campus",
    "/procedures",
    "/ask",
    "/information",
    "/favorites",
    "/auth",
  ]) {
    const response = await page.goto(path);
    expect(response?.status(), path).toBe(200);
    await expect(page.locator("h1")).toBeVisible();
    await page.waitForLoadState("networkidle");
    expect(
      await page.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
      `Overflow at ${path}`,
    ).toBe(true);
    if (path === "/favorites") {
      await expect(
        page.getByRole("link", { name: "Sign In", exact: true }),
      ).toBeVisible();
      await expect(
        page.getByRole("link", { name: "Create an Account", exact: true }),
      ).toBeVisible();
    }
    if (path === "/favorites" || path === "/auth")
      await expect(
        page.getByRole("link", { name: "Continue as Guest", exact: true }),
      ).toBeVisible();
    if (
      path === "/information" ||
      path === "/procedures" ||
      path === "/campus" ||
      path === "/ask"
    ) {
      const urls = await page
        .locator('main a[href^="/content/"]')
        .evaluateAll((links) =>
          links.map((link) => link.getAttribute("href")!),
        );
      for (const url of urls) {
        const detail = await page.request.get(url);
        expect(detail.status(), url).toBe(200);
      }
    }
  }
  await page.goto("/");
  await page.screenshot({
    path: `test-results/${info.project.name}-home.png`,
    fullPage: true,
  });
  expect(errors).toEqual([]);
});
test("location search, category filters and map zoom, drag, reset and full screen", async ({
  page,
}, info) => {
  await page.goto("/campus");
  await page.getByLabel("Search locations").fill("library");
  await expect(page.locator("article")).toHaveCount(1);
  await expect(
    page.getByRole("link", { name: "Library / LIRC" }),
  ).toBeVisible();
  await page.getByLabel("Search locations").fill("");
  await page.getByRole("button", { name: "Services", exact: true }).click();
  await expect(page.locator("article")).toHaveCount(1);
  await expect(
    page.getByRole("link", { name: "Student Affairs Office" }),
  ).toBeVisible();
  await page.getByRole("button", { name: "All", exact: true }).click();
  const map = page.getByRole("region", { name: "Interactive DNSC campus map" }),
    image = map.locator("img");
  await expect(image).toBeVisible();
  expect(
    await image.evaluate((img: HTMLImageElement) => img.naturalWidth),
  ).toBeGreaterThan(0);
  await page.getByRole("button", { name: "Zoom in", exact: true }).click();
  await expect(map.getByText("150%", { exact: true })).toBeVisible();
  const viewport = page.locator(".map-viewport");
  await viewport.focus();
  await page.keyboard.press("ArrowRight");
  await expect(image).toHaveAttribute("style", /translate\(-30px/);
  await page.getByRole("button", { name: "Reset map" }).click();
  await expect(map.getByText("100%", { exact: true })).toBeVisible();
  await page
    .getByRole("button", { name: "Full-screen map", exact: true })
    .click();
  await expect(map).toHaveClass(/fullscreen/);
  await page.screenshot({ path: `test-results/${info.project.name}-map.png` });
  await page.keyboard.press("Escape");
  await expect(map).not.toHaveClass(/fullscreen/);
});
test("FAQ relevance, ID abbreviation, detail navigation and unknown resource", async ({
  page,
}) => {
  await page.goto("/ask");
  const input = page.getByLabel("Ask a campus question");
  await input.fill("reg");
  await expect(page.getByText(/No matching information found/)).toBeVisible();
  await input.fill("ID");
  await expect(
    page.getByRole("link", { name: "How do I get my student ID?" }),
  ).toBeVisible();
  await input.fill("Where is the registrar?");
  await expect(
    page.getByRole("link", { name: "Where is the Registrar?" }),
  ).toBeVisible();
  await page.getByRole("link", { name: "Where is the Registrar?" }).click();
  await expect(page.locator("main")).toContainText("Administration Building");
  const response = await page.goto("/content/DOES-NOT-EXIST");
  expect(response?.status()).toBe(404);
  await expect(
    page.getByRole("heading", { name: "Page not found" }),
  ).toBeVisible();
});

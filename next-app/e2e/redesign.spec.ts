import { test, expect } from "@playwright/test";
import { cookie, fixtureUrl, projectUrl } from "./support/mock-auth.mjs";
import { mkdirSync } from "node:fs";
import { resolve } from "node:path";
test.skip(
  process.env.RUN_AUTH_SIMULATION !== "true",
  "Requires isolated fixture preload.",
);
test("all seven required web widths have loaded media, aligned routes and usable navigation", async ({
  page,
  context,
}, info) => {
  test.skip(
    info.project.name !== "desktop",
    "The test explicitly controls all seven sizes.",
  );
  test.setTimeout(240000);
  const out = resolve("../docs/verification/web-expansion");
  mkdirSync(out, { recursive: true });
  const errors: string[] = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.route(projectUrl + "/**", async (route) => {
    const u = new URL(route.request().url());
    await route.fulfill({
      response: await route.fetch({ url: fixtureUrl + u.pathname + u.search }),
    });
  });
  for (const width of [320, 375, 390, 768, 1024, 1440, 1920]) {
    await page.setViewportSize({ width, height: width < 700 ? 844 : 1000 });
    for (const [name, path] of [
      ["home", "/"],
      ["campus", "/campus?to=LOC002"],
      ["ask", "/ask"],
      ["auth", "/auth?mode=signup"],
      ["download", "/download"],
    ]) {
      expect((await page.goto(path))?.status()).toBe(200);
      await page.waitForLoadState("networkidle");
      // Full-page screenshots alone do not trigger lazy images below the viewport.
      await page.locator("img").evaluateAll(async (elements) => {
        const images = elements as HTMLImageElement[];
        await Promise.all(
          images.map(async (image) => {
            image.loading = "eager";
            await image.decode();
          }),
        );
      });
      expect(
        await page.evaluate(
          () => document.documentElement.scrollWidth <= innerWidth,
        ),
        `${name} overflow at ${width}`,
      ).toBe(true);
      expect(
        await page
          .locator("img")
          .evaluateAll((images) =>
            images.every(
              (image) => (image as HTMLImageElement).naturalWidth > 0,
            ),
          ),
        `${name} missing image`,
      ).toBe(true);
      if (name === "campus") {
        await expect(page.locator("[data-testid=walking-route]")).toBeVisible();
        expect(
          await page.locator(".map-stage").evaluate((el) => {
            const a = el.querySelector("img")!.getBoundingClientRect(),
              b = el.querySelector("svg")!.getBoundingClientRect();
            return (
              Math.abs(a.width - b.width) < 1 &&
              Math.abs(a.height - b.height) < 1
            );
          }),
        ).toBe(true);
      }
      if (name === "home")
        expect(
          await page.locator(".hero-visual").evaluate((element) => {
            const phone = element
                .querySelector(".phone-frame")!
                .getBoundingClientRect(),
              caption = element
                .querySelector(".visual-caption")!
                .getBoundingClientRect();
            return (
              phone.right <= caption.left ||
              phone.left >= caption.right ||
              phone.bottom <= caption.top ||
              phone.top >= caption.bottom
            );
          }),
          `Phone caption overlaps the preview at ${width}`,
        ).toBe(true);
      if (width < 960) {
        await page
          .getByRole("button", { name: "Open navigation", exact: true })
          .click();
        await expect(
          page.getByRole("navigation", { name: "Mobile navigation" }),
        ).toBeVisible();
        await page.keyboard.press("Escape");
      }
      if ([390, 1440].includes(width))
        await page.screenshot({
          path: resolve(out, `${name}-${width}.png`),
          fullPage: name !== "campus",
        });
    }
  }
  await context.addCookies([cookie(0)]);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/dashboard");
  await expect(page.locator("h1")).toHaveText("Welcome back, student.");
  await page
    .locator("img")
    .evaluateAll(async (images) =>
      Promise.all(images.map((image) => (image as HTMLImageElement).decode())),
    );
  await page.screenshot({
    path: resolve(out, "dashboard-1440.png"),
    fullPage: true,
  });
  expect(errors).toEqual([]);
});
test("real local APK responds to HEAD, ranges and a complete verified download", async ({
  request,
}) => {
  const fs = await import("node:fs/promises"),
    crypto = await import("node:crypto");
  const metadata = JSON.parse(
    await fs.readFile(resolve("../tmp/release/android.json"), "utf8"),
  );
  const head = await request.head("/api/download/android");
  expect(head.status()).toBe(200);
  expect(head.headers()["etag"]).toBe(`"${metadata.sha256}"`);
  expect(head.headers()["accept-ranges"]).toBe("bytes");
  const part = await request.get("/api/download/android", {
    headers: { Range: "bytes=0-3" },
  });
  expect(part.status()).toBe(206);
  expect([...(await part.body())]).toEqual([80, 75, 3, 4]);
  expect(
    (
      await request.get("/api/download/android", {
        headers: { Range: "bytes=999999999-" },
      })
    ).status(),
  ).toBe(416);
  const download = await request.get("/api/download/android");
  expect(download.status()).toBe(200);
  expect((await download.body()).length).toBe(metadata.bytes);
  expect(
    crypto
      .createHash("sha256")
      .update(await download.body())
      .digest("hex"),
  ).toBe(metadata.sha256);
  expect((await request.get("/download")).status()).toBe(200);
});

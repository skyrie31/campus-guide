import { test, expect } from "@playwright/test";
import { resolve } from "node:path";
test("real local APK responds to HEAD, ranges and a complete verified download", async ({
  request,
  page,
}, info) => {
  if (process.env.EXPECT_PUBLIC_APK_UNAVAILABLE === "true") {
    expect((await request.get("/api/download/android")).status()).toBe(503);
    await page.goto("/download");
    await expect(
      page.getByText("Public Android download is not published yet.", {
        exact: true,
      }),
    ).toBeVisible();
    await expect(page.locator('a[href="/api/download/android"]')).toHaveCount(
      0,
    );
    await page.screenshot({
      path: `test-results/android-unpublished-${info.project.name}.png`,
      fullPage: true,
    });
    return;
  }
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
  await page.goto("/download");
  await expect(page.getByText(metadata.version, { exact: true })).toBeVisible();
  await page.screenshot({
    path: `test-results/android-verified-${info.project.name}.png`,
    fullPage: true,
  });
});

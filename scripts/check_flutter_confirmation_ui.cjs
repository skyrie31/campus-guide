// Actual compiled Flutter browser acceptance with isolated synthetic HTTP.
// Run after flutter build web and python scripts/serve_flutter_preview.py.
// No hosted signup/confirmation request is allowed through this harness.
const fs = require("node:fs"),
  path = require("node:path");
const req = require("node:module").createRequire(
  path.resolve("next-app/package.json"),
);
const { chromium, expect } = req("@playwright/test");
const source = fs.readFileSync(
  "lib/services/public_client_configuration.dart",
  "utf8",
);
const config = {
  SUPABASE_URL: source.match(/static const url\s*=\s*'([^']+)'/)[1],
};
const catalog = JSON.parse(
  fs.readFileSync("next-app/src/data/catalog.json", "utf8"),
);
const base = process.env.FLUTTER_SITE_URL || "http://127.0.0.1:4300";
const framed = process.env.FLUTTER_FRAMED === "true";
const callbackBase = base + (framed ? "/app" : "");
const out = path.resolve(
  framed ? "tmp/deployment/flutter-browser" : "tmp/confirmation-routing",
);
const receipt = {
  mode: "real compiled Flutter UI; isolated Auth/catalog HTTP only",
  hostedWrites: 0,
  signup: 0,
  exchange: 0,
  unhandled: 0,
};
let browser,
  latestPage,
  phase = "startup";
const surface = (page) => (framed ? page.frameLocator("#campusguide") : page);
const encode = (x) => Buffer.from(JSON.stringify(x)).toString("base64url");
function session() {
  const exp = Math.floor(Date.now() / 1000) + 3600;
  return {
    access_token: `${encode({ alg: "HS256" })}.${encode({ sub: "00000000-0000-0000-0000-000000000001", exp })}.synthetic`,
    refresh_token: "test",
    token_type: "bearer",
    expires_in: 3600,
    expires_at: exp,
    user: {
      id: "00000000-0000-0000-0000-000000000001",
      aud: "authenticated",
      role: "authenticated",
      email: "fixture@example.invalid",
      email_confirmed_at: "2026-12-07T00:00:00Z",
      created_at: "2026-12-04T00:00:00Z",
      app_metadata: {},
      user_metadata: {},
    },
  };
}
async function enable(page) {
  await surface(page)
    .locator("flutter-view")
    .waitFor({ state: "attached", timeout: 60000 });
  const control = surface(page).getByRole("button", {
    name: "Enable accessibility",
  });
  if (await control.count()) await control.dispatchEvent("click");
}
async function enter(page, label, value) {
  const input = surface(page).getByLabel(label, { exact: true });
  await input.click();
  await expect(input).toBeFocused();
  await page.waitForTimeout(150);
  await page.keyboard.press("ControlOrMeta+A");
  await page.keyboard.type(value, { delay: 25 });
  await page.waitForTimeout(100);
  await page.keyboard.press("Tab");
}
(async () => {
  fs.mkdirSync(out, { recursive: true });
  browser = await chromium.launch({ channel: "msedge", headless: true });
  const context = await browser.newContext({
    viewport: { width: 390, height: 844 },
  });
  await context.route("**/*", async (route) => {
    const request = route.request(),
      url = new URL(request.url());
    const backendPath = ["/auth/v1/", "/rest/v1/", "/storage/v1/"].some(
      (prefix) => url.pathname.startsWith(prefix),
    );
    if (url.origin !== new URL(config.SUPABASE_URL).origin) {
      if (backendPath) {
        receipt.unhandled++;
        return route.abort();
      }
      return route.continue();
    }
    const headers = {
      "access-control-allow-origin": "*",
      "access-control-allow-headers": "*",
      "access-control-allow-methods": "*",
    };
    if (request.method() === "OPTIONS")
      return route.fulfill({ status: 204, headers });
    let body,
      status = 200;
    if (url.pathname === "/auth/v1/signup") {
      receipt.signup++;
      expect(url.searchParams.get("redirect_to")).toBe(
        callbackBase + "/?campusguide_auth=callback",
      );
      expect(request.postDataJSON().code_challenge_method).toBe("s256");
      body = { user: { ...session().user, email_confirmed_at: null } };
    } else if (url.pathname === "/auth/v1/token") {
      expect(url.searchParams.get("grant_type")).toBe("pkce");
      expect(request.postDataJSON().code_verifier.length).toBeGreaterThan(30);
      receipt.exchange++;
      body = session();
    } else if (url.pathname === "/auth/v1/user") body = session().user;
    else if (url.pathname === "/auth/v1/logout") body = {};
    else if (url.pathname === "/rest/v1/campus_content") body = catalog;
    else if (url.pathname === "/rest/v1/profiles")
      body = {
        user_id: session().user.id,
        full_name: "Synthetic Student",
        display_name: "Alex",
        avatar_path: null,
        updated_at: "2026-12-07T00:00:00Z",
      };
    else if (
      ["/rest/v1/favorites", "/rest/v1/personal_notes"].includes(url.pathname)
    )
      body = [];
    else if (
      url.pathname.includes("/campus_nav_") ||
      url.pathname.endsWith("/campus_location_navigation")
    ) {
      status = 404;
      body = { code: "PGRST205" };
    } else {
      receipt.unhandled++;
      return route.abort();
    }
    return route.fulfill({
      status,
      headers,
      contentType: "application/json",
      body: JSON.stringify(body),
    });
  });
  const page = await context.newPage();
  latestPage = page;
  await page.goto(base);
  await enable(page);
  if (framed) {
    phase = "phone-frame";
    for (const [width, height] of [
      [1440, 1000],
      [768, 1024],
      [390, 844],
      [844, 390],
    ]) {
      await page.setViewportSize({ width, height });
      await page.waitForTimeout(200);
      const dimensions = await page
        .locator("#campusguide")
        .evaluate((element) => {
          const box = element.getBoundingClientRect();
          return {
            width: box.width,
            height: box.height,
            radius: getComputedStyle(element).borderRadius,
            innerWidth: element.contentWindow.innerWidth,
            innerHeight: element.contentWindow.innerHeight,
            outerWidth: innerWidth,
            outerHeight: innerHeight,
          };
        });
      expect(dimensions.width).toBeLessThanOrEqual(width);
      expect(dimensions.height).toBeLessThanOrEqual(height);
      if (width <= 600) {
        expect(dimensions.radius).toBe("0px");
        expect(dimensions.width).toBe(width);
        expect(dimensions.height).toBe(height);
      } else {
        expect(dimensions.innerWidth).toBe(390);
        expect(dimensions.innerHeight).toBe(844);
        expect(dimensions.radius).toBe("37px");
      }
      await expect(
        surface(page).getByRole("button", { name: "Sign In", exact: true }),
      ).toBeVisible();
      await page.screenshot({
        path: path.join(out, `frame-${width}x${height}.png`),
      });
    }
    receipt.frameMatrix =
      "PASS: desktop/tablet/mobile/landscape; actual Flutter login";
    await page.setViewportSize({ width: 1440, height: 1000 });
  }
  await surface(page)
    .getByRole("button", {
      name: "Don't have an account? Register",
      exact: true,
    })
    .click();
  await enter(page, "Email address", "fixture@example.invalid");
  await enter(page, "Password", "x".repeat(12));
  await enter(page, "Confirm password", "x".repeat(12));
  phase = "signup";
  await surface(page)
    .getByRole("button", { name: "Create Account", exact: true })
    .click();
  await expect(
    surface(page)
      .getByText("Check your email to confirm your account, then sign in.", {
        exact: true,
      })
      .last(),
  ).toBeVisible({ timeout: 15000 });
  phase = "callback";
  await page.goto(
    callbackBase + "/?campusguide_auth=callback&code=confirmed-ui-test-code",
  );
  await enable(page);
  await expect(
    surface(page).getByText("What can we help you find today?", {
      exact: true,
    }),
  ).toBeVisible({ timeout: 60000 });
  await expect(page).toHaveURL(base + "/");
  expect(receipt.exchange).toBe(1);
  await expect(
    surface(page).getByRole("button", { name: /^Student account/ }),
  ).toBeVisible();
  await expect(surface(page).getByText("Alex", { exact: true })).toHaveCount(0);
  await page.screenshot({ path: path.join(out, "home-390.png") });
  phase = "restart";
  await page.reload();
  await enable(page);
  await expect(
    surface(page).getByText("What can we help you find today?", {
      exact: true,
    }),
  ).toBeVisible({ timeout: 60000 });
  expect(receipt.exchange).toBe(1);
  phase = "routes";
  await surface(page)
    .getByRole("tab", { name: /Campus/ })
    .click();
  await surface(page)
    .getByRole("button", { name: "Walking directions", exact: true })
    .click();
  const start = surface(page).getByRole("button", {
      name: /^Starting location /,
    }),
    destination = surface(page).getByRole("button", { name: /^Destination / });
  await expect(start).toHaveAccessibleName(
    "Starting location Select starting location",
  );
  await expect(destination).toHaveAccessibleName(
    "Destination Select destination",
  );
  const generate = surface(page).getByRole("button", {
    name: "Get Directions",
    exact: true,
  });
  await expect(generate).toBeDisabled();
  await surface(page)
    .getByRole("button", { name: "Clear Route", exact: true })
    .click();
  await expect(start).toHaveAccessibleName(
    "Starting location Select starting location",
  );
  await expect(destination).toHaveAccessibleName(
    "Destination Select destination",
  );
  await expect(generate).toBeDisabled();
  await expect(
    surface(page).getByText("Step-by-step walking guide", { exact: true }),
  ).toHaveCount(0);
  await page.screenshot({ path: path.join(out, "routes-cleared-390.png") });
  phase = "expired";
  await context.clearCookies();
  await page.evaluate(() => localStorage.clear());
  await page.goto(
    callbackBase +
      "/?campusguide_auth=callback#error=access_denied&error_code=otp_expired",
  );
  await enable(page);
  await expect(
    surface(page)
      .getByText(
        "This confirmation link is invalid or has expired. Please sign in or request a new confirmation email.",
        { exact: true },
      )
      .last(),
  ).toBeVisible({ timeout: 60000 });
  await expect(page).toHaveURL(base + "/");
  receipt.result = "PASS";
  receipt.homeProfileRowAbsent = true;
  receipt.headerAvatarRetained = true;
  receipt.callbackAndRestart = true;
  receipt.routeInitialAndClear = true;
  receipt.expiredLink = true;
  if (framed) {
    phase = "touch-landscape";
    const mobile = await browser.newContext({
      viewport: { width: 844, height: 390 },
      isMobile: true,
      hasTouch: true,
    });
    await mobile.route(config.SUPABASE_URL + "/**", (route) => route.abort());
    const mobilePage = await mobile.newPage();
    latestPage = mobilePage;
    await mobilePage.goto(base);
    await enable(mobilePage);
    const dimensions = await mobilePage
      .locator("#campusguide")
      .evaluate((element) => ({
        width: element.getBoundingClientRect().width,
        height: element.getBoundingClientRect().height,
        radius: getComputedStyle(element).borderRadius,
      }));
    expect(dimensions).toEqual({ width: 844, height: 390, radius: "0px" });
    await expect(
      surface(mobilePage).getByRole("button", { name: "Sign In", exact: true }),
    ).toBeVisible();
    await mobilePage.screenshot({
      path: path.join(out, "touch-landscape-844x390.png"),
    });
    receipt.touchLandscape = "PASS: no decorative frame";
    await mobile.close();
    latestPage = page;
  }
})()
  .catch(async (error) => {
    if (latestPage && !latestPage.isClosed())
      await latestPage.screenshot({ path: path.join(out, "failure.png") });
    receipt.result = "FAIL";
    receipt.phase = phase;
    receipt.errorType = error.name;
    process.exitCode = 1;
  })
  .finally(async () => {
    await browser?.close();
    fs.writeFileSync(
      path.join(out, "browser.json"),
      JSON.stringify(receipt, null, 2),
    );
    console.log(JSON.stringify(receipt));
  });

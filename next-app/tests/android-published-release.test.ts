import { test } from "node:test";
import assert from "node:assert/strict";
import { publishedAndroidRelease } from "../src/lib/android-published-release";

const release = {
  version: "1.1.1+3",
  bytes: 123,
  sha256: "a".repeat(64),
  builtOn: "2026-12-07",
  minSdk: 24,
  sourceCommit: "b".repeat(40),
  published: true,
  productionSigned: true,
  nativeInstallationVerified: true,
  authAcceptanceVerified: true,
  url: "https://github.com/skyrie31/campus-guide/releases/download/v1.1.1-3/CampusGuide-1.1.1-3.apk",
};
test("only accepted versioned releases from the existing repository can enable public downloads", () => {
  assert.equal(
    publishedAndroidRelease({ schemaVersion: 1, release })?.kind,
    "github",
  );
  for (const changes of [
    { productionSigned: false },
    { nativeInstallationVerified: false },
    { authAcceptanceVerified: false },
    { published: false },
    { sha256: "" },
    { bytes: -1 },
    { sourceCommit: "" },
    { version: "1.1.2+4" },
    { url: release.url + "?token=forbidden" },
    { url: "https://example.invalid/app.apk" },
    { url: release.url.replace("skyrie31", "someone") },
  ])
    assert.equal(
      publishedAndroidRelease({
        schemaVersion: 1,
        release: { ...release, ...changes },
      }),
      null,
    );
  assert.equal(
    publishedAndroidRelease({ schemaVersion: 1, release: null }),
    null,
  );
});

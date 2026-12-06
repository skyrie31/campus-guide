import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtemp, mkdir, readFile, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { createHash } from "node:crypto";
import { verifiedAndroidDownload } from "../src/lib/android-artifact";

const hash = (bytes: string | Buffer) =>
  createHash("sha256").update(bytes).digest("hex");
async function fixture() {
  const root = await mkdtemp(join(tmpdir(), "campusguide-apk-check-"));
  const apk = join(root, "build/app/outputs/flutter-apk/app-release.apk");
  const receipt = join(root, "tmp/release/android.json");
  const source = "lib/services/public_client_configuration.dart";
  for (const path of [apk, receipt, join(root, source)])
    await mkdir(dirname(path), { recursive: true });
  await writeFile(apk, "synthetic artifact");
  await writeFile(join(root, source), "synthetic public configuration");
  await writeFile(join(root, "pubspec.yaml"), "version: 1.1.1+3");
  const manifest = {
    schemaVersion: 2,
    available: true,
    buildMode: "release",
    configurationVerified: true,
    hostedConnectivityVerified: true,
    signatureVerified: true,
    bytes: 18,
    version: "1.1.1+3",
    sha256: hash(await readFile(apk)),
    builtOn: "2026-12-06",
    published: false,
    productionSigned: false,
    nativeInstallationVerified: false,
    authAcceptanceVerified: false,
    sourceHashes: {
      [source]: hash("synthetic public configuration"),
      "pubspec.yaml": hash("version: 1.1.1+3"),
    },
  };
  const save = () => writeFile(receipt, JSON.stringify(manifest));
  await save();
  return { root, apk, manifest, save };
}

test("download accepts a matching verified local artifact and rejects replaced bytes", async () => {
  const f = await fixture();
  assert.equal(
    (await verifiedAndroidDownload(f.root, false))?.version,
    "1.1.1+3",
  );
  await writeFile(f.apk, "replaced artifact!");
  assert.equal(await verifiedAndroidDownload(f.root, false), null);
});

test("stale source, old receipts and failed build attempts cannot enable a download", async () => {
  for (const change of [
    "source",
    "legacy",
    "failed",
    "configuration",
    "hosted",
  ]) {
    const f = await fixture();
    if (change === "source")
      await writeFile(join(f.root, "pubspec.yaml"), "version: 1.1.2+4");
    if (change === "legacy") f.manifest.schemaVersion = 1;
    if (change === "failed") f.manifest.available = false;
    if (change === "configuration") f.manifest.configurationVerified = false;
    if (change === "hosted") f.manifest.hostedConnectivityVerified = false;
    await f.save();
    assert.equal(await verifiedAndroidDownload(f.root, false), null, change);
  }
});

test("production requires publication, release signing and native/Auth acceptance together", async () => {
  const f = await fixture();
  assert.equal(await verifiedAndroidDownload(f.root, true), null);
  f.manifest.published = true;
  f.manifest.productionSigned = true;
  f.manifest.nativeInstallationVerified = true;
  await f.save();
  assert.equal(await verifiedAndroidDownload(f.root, true), null);
  f.manifest.authAcceptanceVerified = true;
  await f.save();
  assert.equal(
    (await verifiedAndroidDownload(f.root, true))?.signing,
    "Release-signed build",
  );
});

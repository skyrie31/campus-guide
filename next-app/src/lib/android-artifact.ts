import { readFile, stat } from "node:fs/promises";
import { resolve, sep } from "node:path";
import { createHash } from "node:crypto";
let verifiedFingerprint: string | undefined;
export async function verifiedAndroidDownload(
  root: string,
  production: boolean,
) {
  const apkPath = resolve(
    root,
    "build/app/outputs/flutter-apk/app-release.apk",
  );
  try {
    const manifest = JSON.parse(
      await readFile(resolve(root, "tmp/release/android.json"), "utf8"),
    );
    const file = await stat(apkPath);
    if (
      manifest.schemaVersion !== 2 ||
      manifest.available !== true ||
      manifest.buildMode !== "release" ||
      manifest.configurationVerified !== true ||
      manifest.hostedConnectivityVerified !== true ||
      manifest.signatureVerified !== true ||
      !manifest.sourceHashes ||
      !/^[a-f0-9]{64}$/.test(manifest.sha256) ||
      file.size !== manifest.bytes ||
      !/^\d+\.\d+\.\d+\+\d+$/.test(manifest.version)
    )
      return null;
    // Public production distribution requires a separate approved release after
    // native/Auth acceptance. Local development can inspect evaluation builds.
    if (
      production &&
      (manifest.published !== true ||
        manifest.productionSigned !== true ||
        manifest.nativeInstallationVerified !== true ||
        manifest.authAcceptanceVerified !== true)
    )
      return null;
    if (
      !manifest.sourceHashes["lib/services/public_client_configuration.dart"] ||
      !manifest.sourceHashes["pubspec.yaml"]
    )
      return null;
    for (const [path, expected] of Object.entries(manifest.sourceHashes)) {
      const source = resolve(root, path);
      if (
        !source.startsWith(root + sep) ||
        typeof expected !== "string" ||
        createHash("sha256")
          .update(await readFile(source))
          .digest("hex") !== expected
      )
        return null;
    }
    const fingerprint = `${apkPath}:${file.mtimeMs}:${file.size}:${manifest.sha256}`;
    if (verifiedFingerprint !== fingerprint) {
      const bytes = await readFile(apkPath);
      if (createHash("sha256").update(bytes).digest("hex") !== manifest.sha256)
        return null;
      verifiedFingerprint = fingerprint;
    }
    return {
      kind: "local" as const,
      version: String(manifest.version),
      bytes: file.size,
      sha256: String(manifest.sha256),
      builtOn: String(manifest.builtOn),
      signing:
        manifest.productionSigned === true
          ? "Release-signed build"
          : "Debug-signed local evaluation build",
      path: apkPath,
    };
  } catch {
    return null;
  }
}

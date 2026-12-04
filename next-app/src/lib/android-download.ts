import "server-only";
import { readFile, stat } from "node:fs/promises";
import { resolve } from "node:path";
import { createHash } from "node:crypto";
// A fixed ignored local artifact only; never accept a path or URL from a request.
export const apkPath = resolve(
  process.cwd(),
  "../build/app/outputs/flutter-apk/app-release.apk",
);
let verifiedFingerprint: string | undefined;
export async function androidDownload() {
  try {
    const manifest = JSON.parse(
      await readFile(
        resolve(process.cwd(), "../tmp/release/android.json"),
        "utf8",
      ),
    );
    const file = await stat(apkPath);
    if (
      !/^[a-f0-9]{64}$/.test(manifest.sha256) ||
      file.size !== manifest.bytes ||
      !/^\d+\.\d+\.\d+\+\d+$/.test(manifest.version)
    )
      return null;
    const fingerprint = `${file.mtimeMs}:${file.size}:${manifest.sha256}`;
    if (verifiedFingerprint !== fingerprint) {
      const bytes = await readFile(apkPath);
      if (createHash("sha256").update(bytes).digest("hex") !== manifest.sha256)
        return null;
      verifiedFingerprint = fingerprint;
    }
    return {
      version: String(manifest.version),
      bytes: file.size,
      sha256: String(manifest.sha256),
      builtOn: String(manifest.builtOn),
      signing: "Debug-signed local evaluation build",
      path: apkPath,
    };
  } catch {
    return null;
  }
}

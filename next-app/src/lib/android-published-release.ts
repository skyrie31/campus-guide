type PublishedAndroidRelease = {
  kind: "github";
  version: string;
  bytes: number;
  sha256: string;
  builtOn: string;
  minSdk: number;
  signing: string;
  url: string;
};

// Only the publication verifier writes this public metadata after matching the
// uploaded bytes to the accepted, production-signed local APK. No local paths.
export function publishedAndroidRelease(
  value: unknown,
): PublishedAndroidRelease | null {
  if (!value || typeof value !== "object") return null;
  const document = value as Record<string, unknown>;
  if (
    document.schemaVersion !== 1 ||
    !document.release ||
    typeof document.release !== "object"
  )
    return null;
  const r = document.release as Record<string, unknown>;
  if (
    typeof r.version !== "string" ||
    !/^\d+\.\d+\.\d+\+\d+$/.test(r.version) ||
    typeof r.sha256 !== "string" ||
    !/^[a-f0-9]{64}$/.test(r.sha256) ||
    typeof r.bytes !== "number" ||
    !Number.isSafeInteger(r.bytes) ||
    r.bytes < 1 ||
    typeof r.minSdk !== "number" ||
    !Number.isSafeInteger(r.minSdk) ||
    r.minSdk < 24 ||
    typeof r.builtOn !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(r.builtOn) ||
    typeof r.sourceCommit !== "string" ||
    !/^[a-f0-9]{40}$/.test(r.sourceCommit) ||
    r.published !== true ||
    r.productionSigned !== true ||
    r.nativeInstallationVerified !== true ||
    r.authAcceptanceVerified !== true
  )
    return null;
  const label = r.version.replace("+", "-");
  const expected = `https://github.com/skyrie31/campus-guide/releases/download/v${label}/CampusGuide-${label}.apk`;
  if (r.url !== expected) return null;
  return {
    kind: "github",
    version: r.version,
    bytes: r.bytes,
    sha256: r.sha256,
    builtOn: r.builtOn,
    minSdk: r.minSdk,
    signing: "Release-signed build",
    url: expected,
  };
}

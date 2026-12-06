import type { NextConfig } from "next";
import path from "node:path";
import { readFileSync } from "node:fs";
import { PHASE_PRODUCTION_BUILD } from "next/constants";
import { validateProductionConfiguration } from "./src/lib/production-configuration";
import previewManifest from "./src/data/flutter-previews.json";
const config: NextConfig = {
  devIndicators: false,
  // Flutter and Next.js consume the same reviewed JSON and bundled fonts.
  turbopack: { root: path.resolve(__dirname, "..") },
  outputFileTracingRoot: path.resolve(__dirname, ".."),
  outputFileTracingExcludes: {
    "/*": [
      "../build/**/*",
      "../tmp/**/*",
      "../.audit-tools/**/*",
      "../.env*",
      "./.env*",
      "../.secrets/**/*",
      "../private/**/*",
      "../student-records/**/*",
      "../signed-documents/**/*",
      "../**/*.jks",
      "../**/*.keystore",
      "../**/key.properties",
      "../lib/services/docs/FINAL_TERM_PROJECTPROPOSAL.pdf",
    ],
  },
  poweredByHeader: false,
  images: {
    localPatterns: [
      { pathname: "/images/**", search: "" },
      { pathname: "/previews/**", search: "" },
      ...Object.entries(previewManifest.files).map(([screen, file]) => ({
        pathname: `/previews/flutter-${screen}.png`,
        search: `?v=${file.sha256.slice(0, 12)}`,
      })),
    ],
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
          { key: "X-Frame-Options", value: "DENY" },
          {
            key: "Permissions-Policy",
            value: "camera=(), microphone=(), geolocation=()",
          },
        ],
      },
    ];
  },
};
export default function nextConfig(phase: string): NextConfig {
  if (phase === PHASE_PRODUCTION_BUILD) {
    // Next loads environment variables before evaluating its configuration.
    // The shared backend is intentional; a misconfigured deployment must fail.
    const source = readFileSync(
      path.resolve(
        __dirname,
        "../lib/services/public_client_configuration.dart",
      ),
      "utf8",
    );
    validateProductionConfiguration(process.env, {
      url: source.match(/static const url\s*=\s*'([^']+)'/)?.[1] ?? "",
      key:
        source.match(/static const publishableKey\s*=\s*'([^']+)'/)?.[1] ?? "",
    });
  }
  return config;
}

import type { NextConfig } from "next";
import path from "node:path";
import previewManifest from "./src/data/flutter-previews.json";
const config: NextConfig = {
  devIndicators: false,
  // Flutter and Next.js consume the same reviewed JSON and bundled fonts.
  turbopack: { root: path.resolve(__dirname, "..") },
  outputFileTracingRoot: path.resolve(__dirname, ".."),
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
export default config;

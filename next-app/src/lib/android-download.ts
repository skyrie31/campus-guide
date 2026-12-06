import "server-only";
import { resolve } from "node:path";
import { verifiedAndroidDownload } from "./android-artifact";
import metadata from "@/data/android-release.json";
import { publishedAndroidRelease } from "./android-published-release";
// Fixed local artifact only; paths never come from a request.
export const apkPath = resolve(
  process.cwd(),
  "../build/app/outputs/flutter-apk/app-release.apk",
);
export async function androidDownload() {
  const published = publishedAndroidRelease(metadata);
  if (published) return published;
  // Vercel never needs the local APK, signing material or build receipts.
  if (process.env.NODE_ENV === "production") return null;
  return verifiedAndroidDownload(resolve(process.cwd(), ".."), false);
}

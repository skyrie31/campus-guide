import "server-only";
import { resolve } from "node:path";
import { verifiedAndroidDownload } from "./android-artifact";
// Fixed local artifact only; paths never come from a request.
export const apkPath = resolve(
  process.cwd(),
  "../build/app/outputs/flutter-apk/app-release.apk",
);
export async function androidDownload() {
  return verifiedAndroidDownload(
    resolve(process.cwd(), ".."),
    process.env.NODE_ENV === "production",
  );
}

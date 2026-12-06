import { readFile } from "node:fs/promises";
import { androidDownload } from "@/lib/android-download";
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export async function GET(request: Request) {
  const info = await androidDownload();
  if (!info)
    return new Response(
      "A verified local APK is not available. Public release is pending.",
      { status: 503 },
    );
  if (info.kind === "github") {
    return new Response(null, {
      status: 307,
      headers: {
        Location: info.url,
        "Cache-Control": "no-store",
        "Referrer-Policy": "no-referrer",
      },
    });
  }
  const headers = new Headers({
    "Content-Type": "application/vnd.android.package-archive",
    "Content-Disposition": `attachment; filename="CampusGuide-${info.version.replace("+", "-")}-evaluation.apk"`,
    "Accept-Ranges": "bytes",
    "Cache-Control": "private, no-store",
    ETag: `"${info.sha256}"`,
    "X-Content-Type-Options": "nosniff",
  });
  const range = request.headers.get("range");
  let start = 0,
    end = info.bytes - 1;
  if (range) {
    const match = range.match(/^bytes=(\d*)-(\d*)$/);
    if (!match || (!match[1] && !match[2]))
      return new Response(null, {
        status: 416,
        headers: { "Content-Range": `bytes */${info.bytes}` },
      });
    if (!match[1]) start = Math.max(0, info.bytes - Number(match[2]));
    else {
      start = Number(match[1]);
      if (match[2]) end = Math.min(end, Number(match[2]));
    }
    if (
      !Number.isSafeInteger(start) ||
      !Number.isSafeInteger(end) ||
      start > end ||
      start >= info.bytes
    )
      return new Response(null, {
        status: 416,
        headers: { "Content-Range": `bytes */${info.bytes}` },
      });
    headers.set("Content-Range", `bytes ${start}-${end}/${info.bytes}`);
  }
  // Next.js 16 strips framing headers; the server controls transfer encoding.
  // Content-Range and ETag retain the exact byte extent and artifact identity.
  return new Response(
    request.method === "HEAD"
      ? null
      : new Uint8Array((await readFile(info.path)).subarray(start, end + 1)),
    { status: range ? 206 : 200, headers },
  );
}
export const HEAD = GET;

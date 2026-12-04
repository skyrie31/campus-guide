import { NextResponse } from "next/server";
import { serverClient } from "@/lib/supabase/server";
import { authCallbackOrigin } from "@/lib/auth-redirect";
export async function GET(request: Request) {
  const url = new URL(request.url),
    code = url.searchParams.get("code"),
    origin = authCallbackOrigin(request);
  const client = await serverClient();
  if (client && code) {
    const { error } = await client.auth.exchangeCodeForSession(code);
    if (!error) return NextResponse.redirect(new URL("/dashboard", origin));
  }
  return NextResponse.redirect(new URL("/auth?error=confirmation", origin));
}

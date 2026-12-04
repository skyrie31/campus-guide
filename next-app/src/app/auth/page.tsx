import { serverClient } from "@/lib/supabase/server";
import { AuthForm } from "@/components/auth-form";
import Link from "next/link";
export const dynamic = "force-dynamic";
export default async function Auth({
  searchParams,
}: {
  searchParams: Promise<{ error?: string; mode?: string }>;
}) {
  const client = await serverClient(),
    { error, mode } = await searchParams;
  const user = client ? (await client.auth.getUser()).data.user : null;
  return (
    <section className="narrow card">
      <p className="eyebrow">Your CampusGuide</p>
      <h1>{user ? "Your account" : "Welcome, student"}</h1>
      {error && (
        <p className="notice error" role="alert">
          The confirmation link could not be verified. Request a new link or try
          signing in.
        </p>
      )}
      {!client ? (
        <p className="notice">
          Account services are not configured yet. You can still browse public
          campus information.
        </p>
      ) : (
        <>
          <p>
            {user
              ? `Signed in as ${user.email}`
              : "Sign in to save locations, procedures, and personal notes."}
          </p>
          <AuthForm
            key={`${user?.id ?? "guest"}:${mode}`}
            signedIn={!!user}
            initialSignup={mode === "signup"}
          />
        </>
      )}
      <p>
        <Link href="/">
          {user ? "Browse campus information" : "Continue as Guest"}
        </Link>
      </p>
    </section>
  );
}

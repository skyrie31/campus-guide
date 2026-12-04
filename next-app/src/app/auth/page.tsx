import { serverClient } from "@/lib/supabase/server";
import { AuthForm } from "@/components/auth-form";
import Link from "next/link";
import Image from "next/image";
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
    <div className="auth-layout">
      <aside className="auth-editorial">
        <Image
          src="/images/campus_guide_logo.png"
          alt="CampusGuide logo"
          width={54}
          height={70}
        />
        <p className="eyebrow">Your campus, together</p>
        <h2>
          A familiar place.
          <br />A confident start.
        </h2>
        <p>
          Keep your places, procedures and personal reminders close. Use one
          account on the web and Android.
        </p>
        <Link href="/campus">Explore CampusGuide</Link>
      </aside>
      <section className="auth-form-panel">
        <p className="eyebrow">Your CampusGuide</p>
        {error && (
          <p className="notice error" role="alert">
            The confirmation link could not be verified. Request a new link or
            try signing in.
          </p>
        )}
        {!client ? (
          <>
            <h1>Welcome to CampusGuide</h1>
            <p className="notice">
              Account services are not configured yet. You can still browse
              public campus information.
            </p>
          </>
        ) : (
          <>
            <AuthForm
              key={`${user?.id ?? "guest"}:${mode}`}
              signedIn={!!user}
              initialSignup={mode === "signup"}
              accountLabel={user?.email}
            />
          </>
        )}
        <p>
          <Link href="/">
            {user ? "Browse campus information" : "Continue as Guest"}
          </Link>
        </p>
      </section>
    </div>
  );
}

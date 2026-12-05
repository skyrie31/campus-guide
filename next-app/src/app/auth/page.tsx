import { serverClient } from "@/lib/supabase/server";
import { AuthForm } from "@/components/auth-form";
import Image from "next/image";
import { AccountPanel } from "@/components/account-panel";
export const dynamic = "force-dynamic";
export default async function Auth({
  searchParams,
}: {
  searchParams: Promise<{ error?: string; mode?: string }>;
}) {
  const client = await serverClient(),
    { error } = await searchParams;
  const user = client ? (await client.auth.getUser()).data.user : null;
  if (user?.email_confirmed_at) return <AccountPanel key={user.id} />;
  return (
    <div className="auth-layout">
      <aside className="auth-editorial">
        <div className="auth-brand">
          <Image
            src="/images/campus_guide_logo.png"
            alt="CampusGuide logo"
            width={88}
            height={112}
            priority
          />
          <span>
            CampusGuide<small>Your first steps at DNSC</small>
          </span>
        </div>
        <div className="auth-brand-story">
          <p className="eyebrow">Your campus, together</p>
          <h2>
            A familiar place.
            <br />A confident start.
          </h2>
          <p>
            Keep your places, procedures and personal reminders close. Use one
            account on the web and Android.
          </p>
        </div>
      </aside>
      <section className="auth-form-panel">
        <p className="eyebrow">Your CampusGuide</p>
        {error && (
          <p className="notice error" role="alert">
            {error === "logout"
              ? "You are signed out on this device, but remote sign-out could not be confirmed. Check your connection before signing in again."
              : "The confirmation link could not be verified. Request a new link or try signing in."}
          </p>
        )}
        {user && !user.email_confirmed_at && (
          <p className="notice" role="status">
            Confirm your email before signing in. Check your inbox for the
            confirmation link.
          </p>
        )}
        {!client ? (
          <>
            <h1>Welcome to CampusGuide</h1>
            <p className="notice">
              Account services are not configured yet. Please contact the
              CampusGuide team to enable student sign-in.
            </p>
          </>
        ) : (
          <>
            <AuthForm key={user?.id ?? "signed-out"} />
          </>
        )}
      </section>
    </div>
  );
}

"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { browserClient } from "@/lib/supabase/client";
export function AuthForm({
  signedIn,
  initialSignup = false,
  accountLabel,
}: {
  signedIn: boolean;
  initialSignup?: boolean;
  accountLabel?: string;
}) {
  const [signup, setSignup] = useState(initialSignup),
    [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [failed, setFailed] = useState(false),
    [visible, setVisible] = useState(false);
  const router = useRouter();
  async function submit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setMessage("");
    setFailed(false);
    const form = new FormData(event.currentTarget),
      email = String(form.get("email") ?? "").trim(),
      password = String(form.get("password") ?? "");
    try {
      const client = browserClient();
      if (signedIn) {
        const { error } = await client.auth.signOut();
        if (error) throw error;
        router.replace("/");
        router.refresh();
        return;
      }
      if (signup && password !== form.get("confirm"))
        throw new Error("Passwords do not match.");
      const { error } = signup
        ? await client.auth.signUp({
            email,
            password,
            options: {
              emailRedirectTo: `${window.location.origin}/auth/callback`,
            },
          })
        : await client.auth.signInWithPassword({ email, password });
      if (error) throw error;
      if (signup) {
        setMessage("Check your email to confirm your account, then sign in.");
      } else {
        router.replace("/dashboard");
        router.refresh();
      }
    } catch (error) {
      setFailed(true);
      setMessage(
        error instanceof Error
          ? error.message
          : "Account request failed. Please try again.",
      );
    } finally {
      setBusy(false);
    }
  }
  return (
    <>
      <h1>
        {signedIn
          ? "Your account"
          : signup
            ? "Create your account"
            : "Welcome back."}
      </h1>
      <p>
        {signedIn
          ? `Signed in as ${accountLabel ?? "student"}`
          : signup
            ? "Create one account for CampusGuide on the web and Android."
            : "Sign in to save locations, procedures, and personal notes."}
      </p>
      <form onSubmit={submit}>
        {!signedIn && (
          <>
            <label htmlFor="email">Email address</label>
            <input
              id="email"
              name="email"
              type="email"
              autoComplete="email"
              maxLength={254}
              required
            />
            <label htmlFor="password">Password</label>
            <input
              id="password"
              name="password"
              type={visible ? "text" : "password"}
              autoComplete={signup ? "new-password" : "current-password"}
              minLength={signup ? 8 : 1}
              maxLength={128}
              required
            />
            <button
              className="text-button"
              type="button"
              aria-pressed={visible}
              onClick={() => setVisible(!visible)}
            >
              {visible ? "Hide password" : "Show password"}
            </button>
            {signup && (
              <>
                <label htmlFor="confirm">Confirm password</label>
                <input
                  id="confirm"
                  name="confirm"
                  type={visible ? "text" : "password"}
                  autoComplete="new-password"
                  required
                />
              </>
            )}
            <p className="muted">
              {signup
                ? "Use at least 8 characters. Confirm your email before signing in."
                : "Use the same account as your CampusGuide mobile app."}
            </p>
          </>
        )}
        <button disabled={busy}>
          {busy
            ? "Please wait…"
            : signedIn
              ? "Log out"
              : signup
                ? "Create account"
                : "Log in"}
        </button>
      </form>
      {!signedIn && (
        <p>
          <button
            type="button"
            className="secondary"
            disabled={busy}
            onClick={() => {
              setSignup(!signup);
              setMessage("");
            }}
          >
            {signup
              ? "Already registered? Log in"
              : "New student? Create an account"}
          </button>
        </p>
      )}
      {message && (
        <p
          role={failed ? "alert" : "status"}
          className={`notice ${failed ? "error" : ""}`}
        >
          {message}
        </p>
      )}
    </>
  );
}

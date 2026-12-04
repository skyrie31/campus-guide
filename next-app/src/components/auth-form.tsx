"use client";
import { useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { browserClient } from "@/lib/supabase/client";
import { Icon } from "./icon";
export function AuthForm({
  signedIn,
  accountLabel,
}: {
  signedIn: boolean;
  accountLabel?: string;
}) {
  const signup = useSearchParams().get("mode") === "signup";
  const [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [failed, setFailed] = useState(false),
    [visible, setVisible] = useState(false),
    [confirmVisible, setConfirmVisible] = useState(false);
  const router = useRouter();
  async function submit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    const element = event.currentTarget;
    setBusy(true);
    setMessage("");
    setFailed(false);
    const form = new FormData(element),
      email = String(form.get("email") ?? "").trim(),
      password = String(form.get("password") ?? "");
    try {
      const client = browserClient();
      if (signedIn) {
        const { error } = await client.auth.signOut();
        if (error) throw error;
        router.replace("/auth");
        router.refresh();
        return;
      }
      if (signup && password !== form.get("confirm"))
        throw new Error("Passwords do not match.");
      const { data, error } = signup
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
        element.reset();
        setVisible(false);
        setConfirmVisible(false);
      } else {
        if (!data.session || !data.user?.email_confirmed_at) {
          await client.auth.signOut();
          throw new Error(
            "Confirm your email before signing in. Check your inbox for the confirmation link.",
          );
        }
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
      <form onSubmit={submit} aria-busy={busy}>
        {!signedIn && (
          <>
            <label htmlFor="email">Email address</label>
            <input
              id="email"
              name="email"
              type="email"
              autoComplete="email"
              maxLength={254}
              disabled={busy}
              required
            />
            <label htmlFor="password">Password</label>
            <div className="auth-password-field">
              <input
                id="password"
                name="password"
                type={visible ? "text" : "password"}
                autoComplete={signup ? "new-password" : "current-password"}
                aria-describedby="auth-password-hint"
                minLength={signup ? 8 : 1}
                maxLength={128}
                disabled={busy}
                required
              />
              <button
                className="auth-password-toggle"
                type="button"
                aria-pressed={visible}
                aria-label={visible ? "Hide password" : "Show password"}
                aria-controls="password"
                disabled={busy}
                onClick={() => setVisible(!visible)}
              >
                <Icon name={visible ? "eye-off" : "eye"} size={20} />
              </button>
            </div>
            {signup && (
              <>
                <label htmlFor="confirm">Confirm password</label>
                <div className="auth-password-field">
                  <input
                    id="confirm"
                    name="confirm"
                    type={confirmVisible ? "text" : "password"}
                    autoComplete="new-password"
                    minLength={8}
                    maxLength={128}
                    disabled={busy}
                    aria-describedby="auth-password-hint"
                    required
                  />
                  <button
                    type="button"
                    className="auth-password-toggle"
                    aria-label={
                      confirmVisible
                        ? "Hide confirm password"
                        : "Show confirm password"
                    }
                    aria-pressed={confirmVisible}
                    aria-controls="confirm"
                    disabled={busy}
                    onClick={() => setConfirmVisible(!confirmVisible)}
                  >
                    <Icon name={confirmVisible ? "eye-off" : "eye"} size={20} />
                  </button>
                </div>
              </>
            )}
            <p className="auth-form-hint" id="auth-password-hint">
              {signup
                ? "Use at least 8 characters. Confirm your email before signing in."
                : "Use the same account as your CampusGuide mobile app."}
            </p>
          </>
        )}
        {message && (
          <p
            id="auth-feedback"
            role={failed ? "alert" : "status"}
            className={`notice auth-feedback ${failed ? "error" : ""}`}
          >
            {message}
          </p>
        )}
        <button className="auth-submit" disabled={busy}>
          {busy && <span className="auth-spinner" aria-hidden="true" />}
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
        <p className="auth-mode-switch">
          {signup ? "Already have an account? " : "Don't have an account? "}
          <a
            href={signup ? "/auth" : "/auth?mode=signup"}
            aria-disabled={busy}
            onClick={(event) => {
              if (
                event.metaKey ||
                event.ctrlKey ||
                event.shiftKey ||
                event.altKey
              )
                return;
              event.preventDefault();
              if (busy) return;
              window.history.replaceState(
                null,
                "",
                signup ? "/auth" : "/auth?mode=signup",
              );
              setMessage("");
              setFailed(false);
              setVisible(false);
              setConfirmVisible(false);
            }}
          >
            {signup ? "Log in" : "Sign up"}
          </a>
        </p>
      )}
    </>
  );
}

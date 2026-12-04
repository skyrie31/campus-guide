"use client";
import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { browserClient } from "@/lib/supabase/client";
import { configured } from "@/lib/supabase/config";
import { GuestAuthDialog } from "./guest-auth-prompt";
export function SaveButton({
  contentId,
  available = true,
  compact = false,
}: {
  contentId: string;
  available?: boolean;
  compact?: boolean;
}) {
  const [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [error, setError] = useState(false),
    [showGuestPrompt, setShowGuestPrompt] = useState(false);
  const version = useRef({ value: 0 });
  useEffect(() => {
    if (!configured) return;
    const tracker = version.current;
    const {
      data: { subscription },
    } = browserClient().auth.onAuthStateChange(() => {
      tracker.value++;
      setMessage("");
      setShowGuestPrompt(false);
    });
    return () => {
      tracker.value++;
      subscription.unsubscribe();
    };
  }, []);
  async function save() {
    if (busy) return;
    setBusy(true);
    setError(false);
    const requestVersion = version.current.value;
    try {
      if (!configured) {
        setShowGuestPrompt(true);
        return;
      }
      const client = browserClient();
      const {
        data: { user },
        error: authError,
      } = await client.auth.getUser();
      if (authError || !user) {
        setShowGuestPrompt(true);
        return;
      }
      if (requestVersion !== version.current.value) return;
      const { error } = await client
        .from("favorites")
        .insert({ user_id: user.id, content_id: contentId });
      if (error && error.code !== "23505") throw error;
      if (requestVersion !== version.current.value) return;
      setMessage(
        error
          ? "This item is already in your favorites."
          : "Saved to your favorites.",
      );
    } catch (e) {
      if (requestVersion !== version.current.value) return;
      setError(true);
      setMessage(
        e instanceof Error
          ? e.message
          : "Could not save this item. Please try again.",
      );
    } finally {
      setBusy(false);
    }
  }
  return (
    <>
      {!available ? (
        <p className="fine-print save-pending">
          Saving this newly reviewed entry becomes available after the shared
          catalog is published.
        </p>
      ) : (
        <>
          <div className="actions">
            <button disabled={busy} onClick={save}>
              {busy ? "Saving…" : "Save to favorites"}
            </button>
            {!compact && <Link href="/favorites">View favorites & notes</Link>}
          </div>
          {showGuestPrompt && (
            <GuestAuthDialog onClose={() => setShowGuestPrompt(false)} />
          )}
          {!configured && (
            <p className="muted">
              Saving will be available when account services are configured.
            </p>
          )}
          {message && (
            <p
              role={error ? "alert" : "status"}
              className={`notice ${error ? "error" : ""}`}
            >
              {message}
            </p>
          )}
        </>
      )}
    </>
  );
}

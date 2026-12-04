"use client";
import { useState } from "react";
import Link from "next/link";
import { browserClient } from "@/lib/supabase/client";
import { configured } from "@/lib/supabase/config";
import { GuestAuthDialog } from "./guest-auth-prompt";
export function SaveButton({ contentId }: { contentId: string }) {
  const [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [error, setError] = useState(false),
    [showGuestPrompt, setShowGuestPrompt] = useState(false);
  async function save() {
    if (busy) return;
    setBusy(true);
    setError(false);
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
      const { error } = await client
        .from("favorites")
        .insert({ user_id: user.id, content_id: contentId });
      if (error && error.code !== "23505") throw error;
      setMessage(
        error
          ? "This item is already in your favorites."
          : "Saved to your favorites.",
      );
    } catch (e) {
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
      <div className="actions">
        <button disabled={busy} onClick={save}>
          {busy ? "Saving…" : "Save to favorites"}
        </button>
        <Link href="/favorites">View favorites & notes</Link>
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
  );
}

"use client";
import { useEffect, useRef, useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { browserClient } from "@/lib/supabase/client";
import type { Content, Note } from "@/lib/types";
import { Icon } from "./icon";
export function FavoritesManager({
  initialItems,
  initialNotes,
  ownerId,
}: {
  initialItems: Content[];
  initialNotes: Note[];
  ownerId: string;
}) {
  const [items, setItems] = useState(initialItems),
    [notes, setNotes] = useState(initialNotes),
    [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [failed, setFailed] = useState(false),
    [editingNote, setEditingNote] = useState<string | null>(null);
  const router = useRouter();
  const activeOwner = useRef<string | null>(ownerId);
  const [refreshing, startRefresh] = useTransition();
  useEffect(() => {
    const {
      data: { subscription },
    } = browserClient().auth.onAuthStateChange((_event, session) => {
      activeOwner.current = session?.user.id ?? null;
      if (session?.user.id !== ownerId) {
        setItems([]);
        setNotes([]);
        setEditingNote(null);
        router.replace("/favorites");
        router.refresh();
      }
    });
    return () => subscription.unsubscribe();
  }, [ownerId, router]);
  async function mutate(action: () => Promise<void>, success: string) {
    if (busy) return;
    setBusy(true);
    setMessage("");
    setFailed(false);
    try {
      await action();
      if (activeOwner.current !== ownerId) return;
      setMessage(success);
    } catch {
      if (activeOwner.current !== ownerId) return;
      setFailed(true);
      setMessage("Your change could not be saved. Please try again.");
    } finally {
      setBusy(false);
    }
  }
  async function saveNote(
    event: React.FormEvent<HTMLFormElement>,
    contentId: string,
    note?: Note,
  ) {
    event.preventDefault();
    const form = event.currentTarget;
    const body = String(new FormData(form).get("body") ?? "").trim();
    if (!body || body.length > 2000) {
      setFailed(true);
      setMessage("Enter a note of 1 to 2000 characters.");
      return;
    }
    await mutate(
      async () => {
        const client = browserClient(),
          {
            data: { user },
          } = await client.auth.getUser();
        if (!user || user.id !== ownerId) throw new Error("Sign in required");
        const result = note
          ? await client
              .from("personal_notes")
              .update({ body })
              .eq("id", note.id)
              .eq("user_id", user.id)
              .select("id,content_id,body,updated_at")
              .single()
          : await client
              .from("personal_notes")
              .insert({ user_id: user.id, content_id: contentId, body })
              .select("id,content_id,body,updated_at")
              .single();
        if (result.error) throw result.error;
        if (activeOwner.current !== ownerId) return;
        setNotes((old) => [
          ...old.filter((x) => x.id !== result.data.id),
          result.data as Note,
        ]);
        if (!note) form.reset();
        else setEditingNote(null);
      },
      note ? "Note updated." : "Note added.",
    );
  }
  function removeNote(note: Note) {
    if (!window.confirm("Delete this personal note?")) return;
    void mutate(async () => {
      const client = browserClient(),
        {
          data: { user },
        } = await client.auth.getUser();
      if (!user || user.id !== ownerId) throw new Error();
      const { data, error } = await client
        .from("personal_notes")
        .delete()
        .eq("id", note.id)
        .eq("user_id", user.id)
        .select("id");
      if (error || !data?.length) throw error ?? new Error();
      if (activeOwner.current !== ownerId) return;
      setNotes((old) => old.filter((x) => x.id !== note.id));
    }, "Note deleted.");
  }
  function removeFavorite(item: Content) {
    if (!window.confirm("Remove this favorite and all of its personal notes?"))
      return;
    void mutate(async () => {
      const client = browserClient(),
        {
          data: { user },
        } = await client.auth.getUser();
      if (!user || user.id !== ownerId) throw new Error();
      const { data, error } = await client
        .from("favorites")
        .delete()
        .eq("content_id", item.id)
        .eq("user_id", user.id)
        .select("content_id");
      if (error || !data?.length) throw error ?? new Error();
      if (activeOwner.current !== ownerId) return;
      setItems((old) => old.filter((x) => x.id !== item.id));
      setNotes((old) => old.filter((x) => x.content_id !== item.id));
    }, "Favorite and associated notes removed.");
  }
  return (
    <>
      <div className="actions">
        <button
          className="secondary"
          disabled={busy || refreshing}
          onClick={() => startRefresh(() => router.refresh())}
        >
          {refreshing ? "Refreshing…" : "Refresh saved records"}
        </button>
        <span className="muted">
          Refresh to see changes from your other device.
        </span>
      </div>
      {message && (
        <p
          className={`notice ${failed ? "error" : ""}`}
          role={failed ? "alert" : "status"}
        >
          {message}
        </p>
      )}
      {!items.length ? (
        <section className="card">
          <h2>Your favorites start here</h2>
          <p>
            Save a campus location or procedure to keep it handy and add
            personal notes.
          </p>
          <Link href="/campus">Explore campus locations</Link>
        </section>
      ) : (
        <div className="grid">
          {items.map((item) => (
            <section className="card" key={item.id}>
              <p className="eyebrow">{item.kind}</p>
              <h2>
                <Link href={`/content/${item.id}`}>{item.title}</Link>
              </h2>
              <button
                disabled={busy}
                className="secondary"
                onClick={() => removeFavorite(item)}
              >
                Remove favorite
              </button>
              <h3>Personal notes</h3>
              {!notes.some((note) => note.content_id === item.id) && (
                <p className="personal-notes-empty">
                  No personal notes yet. Add a reminder below.
                </p>
              )}
              {notes
                .filter((n) => n.content_id === item.id)
                .map((note) => (
                  <article
                    className="personal-note-card"
                    key={note.id}
                    aria-label={`Personal Note: ${item.title}`}
                  >
                    <div className="personal-note-header">
                      <span className="personal-note-label">
                        <Icon name="notes" size={17} />
                        Personal Note
                      </span>
                      <div className="personal-note-actions">
                        <button
                          type="button"
                          disabled={busy}
                          aria-label="Edit personal note"
                          onClick={() => setEditingNote(note.id)}
                        >
                          Edit
                        </button>
                        <button
                          type="button"
                          disabled={busy}
                          aria-label="Delete note"
                          onClick={() => removeNote(note)}
                        >
                          Delete
                        </button>
                      </div>
                    </div>
                    <Link
                      className="personal-note-item"
                      href={`/content/${item.id}`}
                    >
                      <Icon
                        name={item.kind === "location" ? "pin" : "book"}
                        size={16}
                      />
                      {item.title}
                    </Link>
                    {editingNote === note.id ? (
                      <form onSubmit={(e) => void saveNote(e, item.id, note)}>
                        <label htmlFor={`note-${note.id}`}>Edit note</label>
                        <textarea
                          id={`note-${note.id}`}
                          name="body"
                          defaultValue={note.body}
                          required
                          maxLength={2000}
                        />
                        <div className="actions">
                          <button disabled={busy}>Save changes</button>
                          <button
                            type="button"
                            disabled={busy}
                            className="secondary"
                            onClick={() => setEditingNote(null)}
                          >
                            Cancel
                          </button>
                        </div>
                      </form>
                    ) : (
                      <p className="personal-note-body">{note.body}</p>
                    )}
                    <footer className="personal-note-updated">
                      Updated{" "}
                      <time dateTime={note.updated_at}>
                        {new Intl.DateTimeFormat("en", {
                          dateStyle: "medium",
                          timeStyle: "short",
                          timeZone: "UTC",
                        }).format(new Date(note.updated_at))}{" "}
                        UTC
                      </time>
                    </footer>
                  </article>
                ))}
              <form
                className="note"
                onSubmit={(e) => void saveNote(e, item.id)}
              >
                <label htmlFor={`new-${item.id}`}>Add a personal note</label>
                <textarea
                  name="body"
                  id={`new-${item.id}`}
                  placeholder="What would you like to remember?"
                  maxLength={2000}
                  required
                />
                <p className="muted">
                  Up to 2000 characters. Visible only to your account.
                </p>
                <button disabled={busy}>Add note</button>
              </form>
            </section>
          ))}
        </div>
      )}
    </>
  );
}

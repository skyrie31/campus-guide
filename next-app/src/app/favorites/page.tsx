import { createHash } from "node:crypto";
import { serverClient } from "@/lib/supabase/server";
import type { Content, Note } from "@/lib/types";
import { FavoritesManager } from "@/components/favorites-manager";
import { redirect } from "next/navigation";
export const dynamic = "force-dynamic";
export default async function Favorites() {
  const client = await serverClient();
  if (!client) redirect("/auth");
  const {
    data: { user },
    error: authError,
  } = await client.auth.getUser();
  if (authError || !user?.email_confirmed_at) redirect("/auth");
  const [favorites, notes] = await Promise.all([
    client
      .from("favorites")
      .select("content_id,campus_content(*)")
      .eq("user_id", user.id)
      .order("created_at"),
    client
      .from("personal_notes")
      .select("id,content_id,body,updated_at")
      .eq("user_id", user.id)
      .order("created_at"),
  ]);
  if (favorites.error || notes.error)
    return (
      <>
        <h1>Favorites & personal notes</h1>
        <p className="notice error" role="alert">
          Your saved records could not be loaded. Please refresh to try again.
        </p>
      </>
    );
  const items = favorites.data
    .map((x) => x.campus_content as unknown as Content)
    .filter(Boolean);
  // A refresh must replace local UI state even when the owner is unchanged.
  const revision = createHash("sha256")
    .update(JSON.stringify([favorites.data, notes.data]))
    .digest("hex");
  return (
    <>
      <p className="eyebrow">Your own corner of campus</p>
      <h1>Favorites & personal notes</h1>
      <p className="lead">
        Your saved places, procedures, and reminders, shared with your
        CampusGuide mobile account.
      </p>
      <FavoritesManager
        key={`${user.id}:${revision}`}
        ownerId={user.id}
        initialItems={items}
        initialNotes={notes.data as Note[]}
      />
    </>
  );
}

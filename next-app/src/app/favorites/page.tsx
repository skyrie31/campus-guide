import { redirect } from "next/navigation";
import Link from "next/link";
import { serverClient } from "@/lib/supabase/server";
import type { Content, Note } from "@/lib/types";
import { FavoritesManager } from "@/components/favorites-manager";
export const dynamic = "force-dynamic";
export default async function Favorites() {
  const client = await serverClient();
  if (!client)
    return (
      <>
        <h1>Favorites & personal notes</h1>
        <p className="notice">
          Account services are not configured yet. Saving and personal notes
          require a student account.
        </p>
        <Link href="/campus">Browse campus information</Link>
      </>
    );
  const {
    data: { user },
    error: authError,
  } = await client.auth.getUser();
  if (authError || !user) redirect("/auth");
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
  return (
    <>
      <p className="eyebrow">Your own corner of campus</p>
      <h1>Favorites & personal notes</h1>
      <p className="lead">
        Your saved places, procedures, and reminders, shared with your
        CampusGuide mobile account.
      </p>
      <FavoritesManager
        key={user.id}
        ownerId={user.id}
        initialItems={items}
        initialNotes={notes.data as Note[]}
      />
    </>
  );
}

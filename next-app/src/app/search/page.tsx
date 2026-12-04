import { catalog } from "@/lib/catalog";
import { serverClient } from "@/lib/supabase/server";
import {
  GlobalSearch,
  type PrivateSearchItem,
} from "@/components/global-search";
import { PageHeading } from "@/components/page-heading";
import { CatalogNotice } from "@/components/catalog-notice";
export const dynamic = "force-dynamic";
export default async function SearchPage() {
  const data = await catalog(),
    client = await serverClient();
  const user = client ? (await client.auth.getUser()).data.user : null;
  const privateItems: PrivateSearchItem[] = [];
  let privateError = false;
  if (user && client) {
    const [favorites, notes] = await Promise.all([
      client.from("favorites").select("content_id").eq("user_id", user.id),
      client
        .from("personal_notes")
        .select("id,content_id,body")
        .eq("user_id", user.id),
    ]);
    privateError = !!(favorites.error || notes.error);
    if (!privateError) {
      for (const f of favorites.data ?? []) {
        const item = data.items.find((x) => x.id === f.content_id);
        if (item)
          privateItems.push({
            id: item.id,
            title: item.title,
            body: item.body,
            type: "Favorite",
          });
      }
      for (const n of notes.data ?? [])
        privateItems.push({
          id: n.id,
          title:
            data.items.find((x) => x.id === n.content_id)?.title ??
            "Personal note",
          body: n.body,
          type: "Personal note",
        });
    }
  }
  return (
    <>
      <PageHeading
        eyebrow="Find what you need"
        title="Search CampusGuide"
        description="One search for places, procedures and practical campus answers."
      />
      <CatalogNotice {...data} />
      {privateError && (
        <p className="notice error">
          Your private records could not be loaded. Public search remains
          available.
        </p>
      )}
      <GlobalSearch
        key={user?.id ?? "guest"}
        items={data.items}
        privateItems={privateItems}
        ownerId={user?.id ?? null}
      />
    </>
  );
}

import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { ContentCard } from "@/components/content-card";
export default async function Information() {
  const data = await catalog();
  return (
    <>
      <p className="eyebrow">Our college</p>
      <h1>Get to know DNSC</h1>
      <CatalogNotice {...data} />
      <div className="grid">
        {data.items
          .filter((x) => x.kind === "information")
          .map((x) => (
            <ContentCard key={x.id} item={x} />
          ))}
      </div>
    </>
  );
}

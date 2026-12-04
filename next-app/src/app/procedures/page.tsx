import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { ContentCard } from "@/components/content-card";
export default async function Procedures() {
  const data = await catalog();
  return (
    <>
      <p className="eyebrow">One step at a time</p>
      <h1>Student procedures</h1>
      <p className="lead">
        Prepare your documents and find the office that can help.
      </p>
      <CatalogNotice {...data} />
      <div className="grid">
        {data.items
          .filter((x) => x.kind === "procedure")
          .map((x) => (
            <ContentCard key={x.id} item={x} />
          ))}
      </div>
    </>
  );
}

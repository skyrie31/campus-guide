import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { CatalogExplorer } from "@/components/catalog-explorer";
export default async function Ask() {
  const data = await catalog();
  return (
    <>
      <p className="eyebrow">A helping hand</p>
      <h1>Ask Campus</h1>
      <p className="lead">
        Search our frequently asked questions. Answers come from the campus
        guide.
      </p>
      <CatalogNotice {...data} />
      <CatalogExplorer
        items={data.items.filter((x) => x.kind === "faq")}
        mode="faq"
      />
    </>
  );
}

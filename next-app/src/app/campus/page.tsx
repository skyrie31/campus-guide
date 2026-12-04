import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { CampusMap } from "@/components/campus-map";
import { CatalogExplorer } from "@/components/catalog-explorer";
export default async function Campus() {
  const data = await catalog();
  const locations = data.items.filter((x) => x.kind === "location");
  return (
    <>
      <p className="eyebrow">Find your way</p>
      <h1>Explore the campus</h1>
      <p className="lead">A familiar place starts with knowing where to go.</p>
      <CatalogNotice {...data} />
      <CampusMap />
      <h2>Campus locations</h2>
      <CatalogExplorer items={locations} mode="location" />
    </>
  );
}

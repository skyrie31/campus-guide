import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { CampusExplorer } from "@/components/campus-explorer";
import { PageHeading } from "@/components/page-heading";
import { createHash } from "node:crypto";
export default async function Campus({
  searchParams,
}: {
  searchParams: Promise<{ to?: string; from?: string }>;
}) {
  const data = await catalog({ navigation: true });
  const query = await searchParams;
  const locations = data.items.filter((x) => x.kind === "location");
  return (
    <>
      <PageHeading
        eyebrow="Find your way"
        title="Explore the campus"
        description="Find an office, follow a mapped pathway and make your next stop familiar."
      />
      <CatalogNotice {...data} />
      <CampusExplorer
        key={`${query.from}:${query.to}:${createHash("sha256").update(JSON.stringify(data.navigation)).digest("hex")}`}
        items={locations}
        graph={data.navigation}
        initialDestination={
          query.to === "REF" || locations.some((x) => x.id === query.to)
            ? query.to
            : undefined
        }
        initialStart={
          query.from && locations.some((x) => x.id === query.from)
            ? query.from
            : "REF"
        }
        autoRoute={!!query.to}
      />
    </>
  );
}

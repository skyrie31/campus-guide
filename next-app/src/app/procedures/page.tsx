import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { ResourceList } from "@/components/resource-list";
import { PageHeading } from "@/components/page-heading";
export default async function Procedures() {
  const data = await catalog();
  return (
    <>
      <PageHeading
        eyebrow="One step at a time"
        title="Student procedures"
        description="Know what to prepare and where to go. Confirm current requirements with the responsible office."
      />
      <CatalogNotice {...data} />
      <ResourceList items={data.items.filter((x) => x.kind === "procedure")} />
    </>
  );
}

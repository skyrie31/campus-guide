import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { ResourceList } from "@/components/resource-list";
import { PageHeading } from "@/components/page-heading";
export default async function Information() {
  const data = await catalog();
  return (
    <>
      <PageHeading
        eyebrow="Our college"
        title="Get to know DNSC"
        description="The college’s identity, student community and essential information in one place."
      />
      <CatalogNotice {...data} />
      <ResourceList
        items={data.items.filter((x) => x.kind === "information")}
      />
    </>
  );
}

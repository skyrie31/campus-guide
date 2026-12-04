import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { AskCampus } from "@/components/ask-campus";
import { PageHeading } from "@/components/page-heading";
export default async function Ask() {
  const data = await catalog({ navigation: true });
  return (
    <>
      <PageHeading
        eyebrow="A helping hand"
        title="Ask Campus"
        description="Practical answers for your first days, drawn from the campus guide."
      />
      <CatalogNotice {...data} />
      <AskCampus items={data.items} graph={data.navigation} />
    </>
  );
}

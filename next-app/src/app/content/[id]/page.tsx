import Link from "next/link";
import { notFound } from "next/navigation";
import { catalog } from "@/lib/catalog";
import { CatalogNotice } from "@/components/catalog-notice";
import { SaveButton } from "@/components/save-button";
export default async function Detail({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params,
    data = await catalog(),
    item = data.items.find((x) => x.id === id);
  if (data.error)
    return (
      <>
        <h1>Campus information unavailable</h1>
        <CatalogNotice {...data} />
      </>
    );
  if (!item) notFound();
  const d = item.details;
  return (
    <>
      <Link
        href={
          item.kind === "location"
            ? "/campus"
            : item.kind === "procedure"
              ? "/procedures"
              : item.kind === "faq"
                ? "/ask"
                : "/information"
        }
      >
        Back to{" "}
        {item.kind === "location"
          ? "campus"
          : item.kind === "procedure"
            ? "procedures"
            : item.kind === "faq"
              ? "Ask Campus"
              : "school information"}
      </Link>
      <CatalogNotice {...data} />
      <p className="eyebrow">{item.category}</p>
      <h1>{item.title}</h1>
      <article className="card">
        <p className="preline">{item.body}</p>
        <dl>
          {Object.entries({
            Building: d.building,
            Room: d.room,
            "Office hours": d.officeHours,
            Contact: d.contact,
            "Responsible office": d.office,
          })
            .filter(([, v]) => v)
            .map(([k, v]) => (
              <div key={k}>
                <dt>{k}</dt>
                <dd>{v}</dd>
              </div>
            ))}
        </dl>
        {d.requirements && (
          <>
            <h2>What to prepare</h2>
            <ul>
              {d.requirements.map((x) => (
                <li key={x}>{x}</li>
              ))}
            </ul>
          </>
        )}
        {d.steps && (
          <>
            <h2>Steps</h2>
            <ol>
              {d.steps.map((x) => (
                <li key={x}>{x}</li>
              ))}
            </ol>
          </>
        )}
        {item.location_id && (
          <p>
            <Link href={`/content/${item.location_id}`}>
              View responsible location
            </Link>
          </p>
        )}
        {item.kind === "location" && (
          <p>
            <Link href="/campus">Open campus map</Link>
          </p>
        )}
      </article>
      {["location", "procedure"].includes(item.kind) && (
        <section className="card" style={{ marginTop: 20 }}>
          <h2>Keep this for later</h2>
          <SaveButton contentId={id} />
        </section>
      )}
    </>
  );
}

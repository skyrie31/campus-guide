"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { browserClient } from "@/lib/supabase/client";
import { configured } from "@/lib/supabase/config";
import Link from "next/link";
import type { Content } from "@/lib/types";
import { search, normalize, tokens } from "@/lib/search";
import { ResourceList } from "./resource-list";
import { Icon } from "./icon";
export type PrivateSearchItem = {
  id: string;
  title: string;
  body: string;
  type: "Favorite" | "Personal note";
};
export function GlobalSearch({
  items,
  privateItems,
  ownerId,
}: {
  items: Content[];
  privateItems: PrivateSearchItem[];
  ownerId: string | null;
}) {
  const [query, setQuery] = useState(""),
    [kind, setKind] = useState("All");
  const [hidden, setHidden] = useState(false);
  const router = useRouter();
  const signedIn = !!ownerId && !hidden;
  useEffect(() => {
    if (!configured) return;
    const {
      data: { subscription },
    } = browserClient().auth.onAuthStateChange((_event, session) => {
      if ((session?.user.id ?? null) !== ownerId) {
        setHidden(true);
        router.refresh();
      }
    });
    return () => subscription.unsubscribe();
  }, [ownerId, router]);
  const results = query.trim()
    ? search(items, query).filter((x) => kind === "All" || x.kind === kind)
    : [];
  const words = [...tokens(query)];
  const personal =
    signedIn && (kind === "All" || kind === "private")
      ? privateItems.filter(
          (x) =>
            words.length &&
            words.every((w) =>
              tokens(normalize(x.title + " " + x.body)).has(w),
            ),
        )
      : [];
  return (
    <>
      <label htmlFor="global-query">Search the campus guide</label>
      <div className="search-box">
        <Icon name="search" />
        <input
          id="global-query"
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Locations, procedures, questions and information"
        />
        {query && (
          <button aria-label="Clear search" onClick={() => setQuery("")}>
            <Icon name="close" size={16} />
          </button>
        )}
      </div>
      <div className="filters">
        {[
          ["All", "All"],
          ["location", "Locations"],
          ["procedure", "Procedures"],
          ["faq", "FAQs"],
          ["information", "Information"],
          ...(signedIn ? [["private", "My saved records"]] : []),
        ].map(([value, label]) => (
          <button
            key={value}
            aria-pressed={kind === value}
            onClick={() => setKind(value)}
          >
            {label}
          </button>
        ))}
      </div>
      {!query.trim() ? (
        <div className="empty-state">
          <Icon name="search" size={32} />
          <h2>What are you looking for?</h2>
          <p>Try Library, student ID, enrollment or the name of an office.</p>
        </div>
      ) : (
        <>
          <p className="result-count" aria-live="polite">
            {results.length + personal.length} results
          </p>
          {!!results.length && <ResourceList items={results} />}{" "}
          {!!personal.length && (
            <section>
              <h2 className="section-title">Private to your account</h2>
              <div className="resource-list">
                {personal.map((x) => (
                  <Link
                    key={x.type + x.id}
                    href="/favorites"
                    className="resource-row"
                  >
                    <Icon name="star" />
                    <div>
                      <p className="eyebrow">{x.type}</p>
                      <h3>{x.title}</h3>
                      <p>{x.body}</p>
                    </div>
                    <Icon name="arrow" size={18} />
                  </Link>
                ))}
              </div>
            </section>
          )}
          {!results.length && !personal.length && (
            <div className="empty-state">
              <h2>No matching information found.</h2>
              <p>Use a complete place name or a different campus keyword.</p>
            </div>
          )}
        </>
      )}
      {!signedIn && (
        <p className="fine-print">
          Public campus information is searchable.{" "}
          <Link href="/auth">Sign in</Link> to search your own favorites and
          personal notes.
        </p>
      )}
    </>
  );
}

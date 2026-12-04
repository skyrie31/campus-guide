"use client";
import { useState } from "react";
import { search } from "@/lib/search";
import type { Content } from "@/lib/types";
import { ContentCard } from "./content-card";
export function CatalogExplorer({
  items,
  mode,
}: {
  items: Content[];
  mode: "location" | "faq";
}) {
  const [query, setQuery] = useState(""),
    [category, setCategory] = useState("All");
  const categories = ["All", ...new Set(items.map((x) => x.category))];
  let visible = query.trim() ? search(items, query) : items;
  visible = visible.filter(
    (x) => category === "All" || x.category === category,
  );
  return (
    <>
      <label htmlFor="campus-search">
        {mode === "faq" ? "Ask a campus question" : "Search locations"}
      </label>
      <input
        id="campus-search"
        type="search"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder={
          mode === "faq"
            ? "Where is the registrar?"
            : "Name, building or service"
        }
      />
      <div className="filters" aria-label="Category filters">
        {categories.map((x) => (
          <button
            key={x}
            aria-pressed={x === category}
            className="secondary"
            onClick={() => setCategory(x)}
          >
            {x}
          </button>
        ))}
      </div>
      <p aria-live="polite">
        {visible.length} {visible.length === 1 ? "result" : "results"}
      </p>
      <div className="grid">
        {visible.map((x) => (
          <ContentCard key={x.id} item={x} />
        ))}
      </div>
      {!visible.length && (
        <p className="notice">
          No matching information found. Try a complete keyword such as Library,
          Registrar, Enrollment, or ID.
        </p>
      )}
    </>
  );
}

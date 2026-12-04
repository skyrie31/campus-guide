import type { Content } from "@/lib/types";
import { sourceReferences } from "@/lib/knowledge";
import { Icon } from "./icon";
export function SourceInfo({ item }: { item: Content }) {
  const label =
    item.details.verification === "map-reviewed"
      ? "Reviewed against the supplied map"
      : item.details.verification === "official-web"
        ? "Official source reviewed"
        : item.details.verification === "application-source"
          ? "Based on implemented app features"
          : item.details.verification === "label-review"
            ? "Map label needs campus confirmation"
            : "Preserved project guide";
  return (
    <aside className="source-info">
      <p>
        <Icon name="book" size={15} />
        {label}
        {item.details.verifiedOn && (
          <time dateTime={item.details.verifiedOn}>
            {" "}
            · Reviewed {item.details.verifiedOn}
          </time>
        )}
      </p>
      {item.details.reviewNote && (
        <p className="source-review-note">{item.details.reviewNote}</p>
      )}
      <div>
        {sourceReferences(item).map((source) =>
          "url" in source ? (
            <a
              key={source.id}
              href={source.url}
              target="_blank"
              rel="noreferrer"
            >
              {source.title}
              <Icon name="external" size={12} />
            </a>
          ) : (
            <span key={source.id}>{source.title}</span>
          ),
        )}
      </div>
    </aside>
  );
}

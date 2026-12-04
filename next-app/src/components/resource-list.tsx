import Link from "next/link";
import type { Content } from "@/lib/types";
import { Icon } from "./icon";
export function ResourceList({ items }: { items: Content[] }) {
  return (
    <div className="resource-list">
      {items.map((item) => (
        <Link
          className="resource-row"
          href={`/content/${item.id}`}
          key={item.id}
        >
          <Icon name={item.kind === "procedure" ? "book" : "notes"} />
          <div>
            <p className="eyebrow">{item.category}</p>
            <h2>{item.title}</h2>
            <p>
              {item.body.length > 170
                ? item.body.slice(0, 170) + "…"
                : item.body}
            </p>
          </div>
          <Icon name="arrow" size={18} />
        </Link>
      ))}
    </div>
  );
}

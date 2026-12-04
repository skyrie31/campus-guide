import Link from "next/link";
import type { Content } from "@/lib/types";
export function ContentCard({ item }: { item: Content }) {
  return (
    <article className="card">
      <p className="eyebrow">{item.category}</p>
      <h2>
        <Link href={`/content/${item.id}`}>{item.title}</Link>
      </h2>
      <p>
        {item.body.length > 180 ? `${item.body.slice(0, 180)}…` : item.body}
      </p>
    </article>
  );
}

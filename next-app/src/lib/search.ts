import type { Content } from "./types";
const stopWords = new Set(
  "a an the is are was were be been being of in on at to for and or but with this that these those it its as by from i you he she we they do does did can could will would should my your his her our their what where when who how which why me about have has had so if not".split(
    " ",
  ),
);
export function tokens(text: string): Set<string> {
  return new Set(
    text
      .toLowerCase()
      .split(/[^a-z0-9]+/)
      .filter((w) => (w.length >= 3 || w === "id") && !stopWords.has(w)),
  );
}
export function search(items: Content[], query: string): Content[] {
  const words = tokens(query);
  if (!words.size) return [];
  return items
    .map((item) => {
      const candidate = tokens(
        [
          item.title,
          item.body,
          item.category,
          JSON.stringify(item.details),
        ].join(" "),
      );
      const matches = [...words].filter((w) => candidate.has(w)).length;
      const title = tokens(item.title);
      const score =
        matches * 10 + [...words].filter((w) => title.has(w)).length * 3;
      return { item, score, matches };
    })
    .filter((x) => x.matches / words.size >= 0.5)
    .sort((a, b) => b.score - a.score)
    .map((x) => x.item);
}

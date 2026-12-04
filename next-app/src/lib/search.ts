import type { Content } from "./types";
import { questionRules } from "./knowledge";
const stopWords = new Set([...questionRules.queryFillers, "s"]);
export function normalize(text: string): string {
  let value = text
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[^a-z0-9]+/g, " ")
    .trim()
    .replace(/\s+/g, " ");
  for (const [phrase, replacement] of Object.entries(
    questionRules.phraseAliases,
  ).sort((a, b) => b[0].length - a[0].length))
    value = value.replace(new RegExp(`\\b${phrase}\\b`, "g"), replacement);
  return value;
}
export function tokens(text: string): Set<string> {
  return new Set(
    normalize(text)
      .split(" ")
      .filter(
        (w) => (w.length >= 3 || w === "id" || w === "ic") && !stopWords.has(w),
      ),
  );
}
export function oneTypo(a: string, b: string): boolean {
  if (
    a.length < 5 ||
    b.length < 5 ||
    Math.abs(a.length - b.length) > 1 ||
    a.startsWith(b) ||
    b.startsWith(a)
  )
    return false;
  if (a.length === b.length) {
    const diff = [...a].map((_, i) => i).filter((i) => a[i] !== b[i]);
    return (
      diff.length === 1 ||
      (diff.length === 2 &&
        diff[1] === diff[0] + 1 &&
        a[diff[0]] === b[diff[1]] &&
        a[diff[1]] === b[diff[0]])
    );
  }
  const shorter = a.length < b.length ? a : b,
    longer = a.length < b.length ? b : a;
  let i = 0,
    j = 0,
    skipped = false;
  while (i < shorter.length && j < longer.length) {
    if (shorter[i] === longer[j]) {
      i++;
      j++;
    } else if (!skipped) {
      skipped = true;
      j++;
    } else return false;
  }
  return true;
}
export function search(items: Content[], query: string): Content[] {
  const words = tokens(query);
  if (
    !words.size ||
    questionRules.unsupportedTopics.some((word) =>
      normalize(query).includes(word),
    )
  )
    return [];
  return items
    .map((item) => {
      const primary = tokens(
        [
          item.title,
          ...(item.details.aliases ?? []),
          ...(item.details.keywords ?? []),
          ...(item.details.alternatives ?? []),
        ].join(" "),
      );
      const all = tokens(
        [
          item.title,
          item.body,
          item.category,
          item.details.building,
          item.details.office,
          ...(item.details.aliases ?? []),
          ...(item.details.keywords ?? []),
        ]
          .filter(Boolean)
          .join(" "),
      );
      const exact = [...words].filter((w) => all.has(w)).length;
      const title = [...words].filter((w) => primary.has(w)).length;
      const fuzzy = [...words].filter(
        (w) => !all.has(w) && [...primary].some((c) => oneTypo(w, c)),
      ).length;
      const kindPriority =
        item.kind === "location"
          ? 6
          : item.kind === "procedure"
            ? 4
            : item.kind === "information"
              ? 2
              : 0;
      return {
        item,
        ratio: (exact + fuzzy * 0.8) / words.size,
        score:
          exact * 10 +
          title * 8 +
          fuzzy * 4 +
          kindPriority +
          (normalize(item.title) === normalize(query) ? 100 : 0),
      };
    })
    .filter((x) => x.ratio >= 0.5 && x.score > 0)
    .sort((a, b) => b.score - a.score || a.item.id.localeCompare(b.item.id))
    .map((x) => x.item);
}

import knowledge from "../../../shared/campus-knowledge.json";
import type { Content } from "./types";

export const sources = knowledge.sources;
export const questionRules = knowledge.matching;
export const reviewedAdditions = knowledge.records as Content[];
export const reviewIssues = knowledge.reviewIssues;

// One reviewed bundle is also an asset of the Flutter app and the SQL exporter.
// Hosted records win. Staged additions never masquerade as hosted favorites.
export function mergeCatalog(hosted: Content[]): Content[] {
  const metadata = knowledge.enrichments as Record<string, Content["details"]>;
  const seen = new Set(hosted.map((item) => item.id));
  return [
    ...hosted.map((item) => ({
      ...item,
      details: { ...metadata[item.id], ...item.details },
    })),
    ...reviewedAdditions
      .filter((item) => !seen.has(item.id))
      .map((item) => ({ ...item, pendingSharedPublication: true })),
  ];
}

export function sourceReferences(item: Content) {
  return (item.details.sourceIds ?? ["project"])
    .map((id) => ({ id, ...sources[id as keyof typeof sources] }))
    .filter((source) => source.title);
}

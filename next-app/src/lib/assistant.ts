import type { Content } from "./types";
import { normalize, tokens, oneTypo, search } from "./search";
import { questionRules } from "./knowledge";
import {
  walkingRoute,
  type NavigationGraph,
  type WalkingRoute,
} from "./navigation";

export type CampusAnswer = {
  status: "answered" | "clarify" | "unavailable";
  title: string;
  text: string;
  intent: string;
  record?: Content;
  location?: Content;
  start?: Content;
  requirements?: string[];
  steps?: string[];
  route?: WalkingRoute;
  candidates?: Content[];
  related?: Content[];
};
const has = (text: string, phrase: string) =>
  ` ${text} `.includes(` ${normalize(phrase)} `);
function names(record: Content): string[] {
  const aliases = [record.title, ...(record.details.aliases ?? [])];
  if (record.id === "LOC002") aliases.push("library", "lirc");
  if (record.id === "LOC001") aliases.push("registrar", "registrar office");
  if (record.id === "LOC003") aliases.push("accounting office", "accounting");
  if (record.id === "LOC004")
    aliases.push("student affairs", "student affairs office");
  if (record.id === "PROC001")
    aliases.push("enrollment", "enroll", "registration");
  if (record.id === "PROC002")
    aliases.push("student id", "school id", "id", "identification");
  if (record.id === "PROC003")
    aliases.push(
      "documents",
      "document request",
      "academic records",
      "school documents",
    );
  if (record.id === "PROC004") aliases.push("clearance");
  return aliases.map(normalize);
}
function entities(
  items: Content[],
  query: string,
  kind: Content["kind"],
): Content[] {
  const ranked = items
    .filter((item) => item.kind === kind)
    .map((item) => {
      const matches = names(item).filter((name) => has(query, name));
      return {
        item,
        score: Math.max(
          0,
          ...matches.map((name) => name.split(" ").length * 10 + name.length),
        ),
      };
    })
    .filter((x) => x.score > 0);
  if (ranked.length) {
    const top = Math.max(...ranked.map((r) => r.score));
    return ranked
      .filter(
        (r) =>
          r.score >= top ||
          !ranked.some(
            (other) =>
              other.score > r.score &&
              names(other.item).some((n) =>
                names(r.item).some((a) => n.startsWith(a + " ")),
              ),
          ),
      )
      .map((r) => r.item);
  }
  const words = tokens(query);
  return items.filter(
    (item) =>
      item.kind === kind &&
      names(item).some((name) => {
        const meaningful = [...tokens(name)];
        return (
          meaningful.length === 1 &&
          [...words].some((word) => oneTypo(word, meaningful[0]))
        );
      }),
  );
}
const empty = (): CampusAnswer => ({
  status: "unavailable",
  title: "No matching information found.",
  text: "Try a campus location, a student procedure, school information or a CampusGuide question.",
  intent: "unsupported",
});
const clarification = (candidates: Content[]): CampusAnswer => ({
  status: "clarify",
  title: "Which place or procedure do you mean?",
  text: "Choose a specific match so I can use the right campus information.",
  intent: "clarification",
  candidates,
});

export function answerQuestion(
  items: Content[],
  query: string,
  graph: NavigationGraph | null,
  previous?: CampusAnswer,
): CampusAnswer {
  const q = normalize(query);
  if (questionRules.unsupportedTopics.some((word) => q.includes(word)))
    return empty();
  let effective = q;
  if (previous?.record && questionRules.followups.includes(q))
    effective = normalize(q + " " + previous.record.title);
  if (!tokens(effective).size) return empty();
  let locations = entities(items, effective, "location");
  if (!locations.length && /\b(iaas|ited|ilegg)\b/.test(effective)) {
    const abbreviation = effective.match(/\b(iaas|ited|ilegg)\b/)![1];
    locations = items.filter(
      (item) =>
        item.kind === "location" &&
        normalize(item.title).startsWith(abbreviation + " "),
    );
  }
  const procedures = entities(items, effective, "procedure");
  const needs = /\b(requirement|requirements|prepare|bring|need)\b/.test(
    effective,
  );
  const routeIntent =
    /\b(directions|route|reach|which way)\b/.test(effective) ||
    /how (do i |can i |to )?(get|go|find)/.test(effective);
  const pair = effective.match(
    /\b(?:from|gikan|mula) (.+?) (?:to|padulong|papunta) (.+)$/,
  );
  let start: Content | undefined;
  if (pair) {
    const starts = entities(items, pair[1], "location"),
      ends = entities(items, pair[2], "location");
    if (starts.length !== 1 || ends.length !== 1)
      return clarification([
        ...new Map(
          [...starts, ...ends].map((item) => [item.id, item]),
        ).values(),
      ]);
    start = starts[0];
    locations = ends;
  }
  const protectedTopic =
    /\b(lost|replace|replacement|scholarship|hours|emergency|fees|deadline|schedule)\b/.test(
      effective,
    );
  if (procedures.length && !protectedTopic && !pair) {
    if (procedures.length > 1) return clarification(procedures);
    const record = procedures[0],
      location = items.find((item) => item.id === record.location_id);
    const queryWords = [...tokens(effective)],
      known = tokens(
        [
          ...names(record),
          "requirements steps apply prepare bring need process responsible office student school application enrollment concerns",
        ].join(" "),
      );
    if (
      queryWords.filter((word) => known.has(word)).length / queryWords.length <
      0.6
    )
      return empty();
    return {
      status: "answered",
      title: record.title,
      text: needs
        ? `Here is what the ${record.title} guide lists. Confirm current requirements with the responsible office.`
        : record.body,
      intent: needs
        ? "requirements"
        : /\boffice|where\b/.test(effective)
          ? "responsible-office"
          : "procedure",
      record,
      location,
      requirements: needs ? record.details.requirements : undefined,
      steps:
        !needs && /\b(how|steps|apply|enroll)\b/.test(effective)
          ? record.details.steps
          : undefined,
    };
  }
  if (locations.length && !protectedTopic) {
    if (locations.length > 1) return clarification(locations);
    const record = locations[0];
    const meaningful = [...tokens(effective)],
      recognized = tokens(
        [...names(record), ...(record.details.nearbyLandmarks ?? [])].join(" "),
      );
    if (
      !pair &&
      meaningful.length &&
      meaningful.filter(
        (w) => recognized.has(w) || [...recognized].some((c) => oneTypo(w, c)),
      ).length /
        meaningful.length <
        0.6
    )
      return empty();
    const route =
      routeIntent || pair
        ? walkingRoute(graph, start?.id ?? "REF", record.id, record.title)
        : undefined;
    return {
      status: "answered",
      title: record.title,
      text: route
        ? route.message
        : [
            record.details.building
              ? `Map reference: ${record.details.building}.`
              : "",
            record.body,
            record.details.nearbyLandmarks?.length
              ? `Nearby on the supplied map: ${record.details.nearbyLandmarks.join(", ")}.`
              : "",
          ]
            .filter(Boolean)
            .join("\n\n"),
      intent: route
        ? "directions"
        : /\bbeside|near\b/.test(effective)
          ? "landmarks"
          : "location",
      record,
      location: record,
      start,
      route,
    };
  }
  if (/\b(institute building|my institute)\b/.test(effective))
    return clarification(
      items.filter(
        (item) =>
          item.kind === "location" && /^(IC|IAAS|ITED|ILEGG)/.test(item.title),
      ),
    );
  const faqs = search(
    items.filter((item) => item.kind === "faq"),
    effective,
  );
  if (faqs.length) {
    const exact = faqs.find(
      (item) =>
        normalize(item.title) === effective ||
        item.details.alternatives?.some((a) => normalize(a) === effective),
    );
    const record = exact ?? faqs[0],
      info = items.find(
        (item) => item.id === record.details.relatedInformationId,
      );
    return {
      status: "answered",
      title: record.title,
      text: info?.body ?? record.body,
      intent: "faq",
      record,
      location: items.find(
        (item) => item.id === record.details.relatedLocationId,
      ),
      related: [
        info,
        items.find((item) => item.id === record.details.relatedProcedureId),
      ].filter((x): x is Content => !!x),
    };
  }
  const information = search(
    items.filter((item) => item.kind === "information"),
    effective,
  );
  return information.length
    ? {
        status: "answered",
        title: information[0].title,
        text: information[0].body,
        intent: "information",
        record: information[0],
      }
    : empty();
}
export const suggestedQuestions = [
  "Where is the library?",
  "How do I get to the clinic?",
  "What are the requirements for a student ID?",
  "How do I enroll?",
  "How do I process clearance?",
  "How do I download the Android application?",
];

import { test } from "node:test";
import assert from "node:assert/strict";
import raw from "../src/data/catalog.json";
import { mergeCatalog } from "../src/lib/knowledge";
import {
  navigationGraph as graph,
  walkingRoute,
  turn,
  validateGraph,
} from "../src/lib/navigation";
import type { Content } from "../src/lib/types";

test("shared additions preserve every original ID/body and have no duplicates", () => {
  const items = mergeCatalog(raw as Content[]);
  assert.equal(items.length, 147);
  assert.equal(new Set(items.map((item) => item.id)).size, 147);
  for (const original of raw)
    assert.equal(
      items.find((item) => item.id === original.id)!.body,
      original.body,
    );
  assert.equal(items.filter((item) => item.kind === "location").length, 65);
  assert.equal(items.filter((item) => item.kind === "faq").length, 60);
  assert.equal(
    items.find((item) => item.id === "LOC006")!.pendingSharedPublication,
    true,
  );
  assert.equal(
    mergeCatalog(
      items.map((item) => {
        const hosted = { ...item };
        delete hosted.pendingSharedPublication;
        return hosted;
      }),
    ).some((item) => item.pendingSharedPublication),
    false,
  );
});
test("map route uses reviewed edges and preserves the printed reference", () => {
  assert(validateGraph(graph));
  const route = walkingRoute(graph, "REF", "LOC002", "Library / LIRC");
  assert.equal(route.status, "available");
  assert.deepEqual(
    route.points.map((p) => p.id),
    [
      "REF",
      "REF_SE",
      "REF_LOWER",
      "SCJ",
      "SC_E",
      "BEND",
      "SPINE",
      "SP_S",
      "NAV",
      "LIRC",
    ],
  );
  assert.equal(route.steps[0].action, "start");
  assert(route.steps[0].text.includes("southeast"));
  assert(route.steps.some((step) => step.action === "left"));
  assert(route.steps.some((step) => step.action === "right"));
  assert(
    !/\b(minutes|meters|metres|accessible)\b/.test(
      route.steps.map((s) => s.text).join(" "),
    ),
  );
});
test("turns are relative to travel, not the page's left/right", () => {
  const n = (id: string, x: number, y: number) => ({
    id,
    x,
    y,
    landmark: id,
    enabled: true,
  });
  assert.equal(
    turn(n("a", 0.2, 0.5), n("b", 0.5, 0.5), n("c", 0.5, 0.8)),
    "right",
  );
  assert.equal(
    turn(n("a", 0.2, 0.5), n("b", 0.5, 0.5), n("c", 0.5, 0.2)),
    "left",
  );
  assert.equal(
    turn(n("a", 0.8, 0.5), n("b", 0.5, 0.5), n("c", 0.5, 0.8)),
    "left",
  );
  // Every compass-facing direction, measured in original map pixels.
  for (const [dx, dy] of [
    [0, -20],
    [20, -20],
    [20, 0],
    [20, 20],
    [0, 20],
    [-20, 20],
    [-20, 0],
    [-20, -20],
  ]) {
    const before = n("a", 0.5 - dx / 1024, 0.5 - dy / 589);
    const at = n("b", 0.5, 0.5);
    assert.equal(
      turn(before, at, n("right", 0.5 - dy / 1024, 0.5 + dx / 589)),
      "right",
    );
    assert.equal(
      turn(before, at, n("left", 0.5 + dy / 1024, 0.5 - dx / 589)),
      "left",
    );
    assert.equal(
      turn(before, at, n("ahead", 0.5 + dx / 1024, 0.5 + dy / 589)),
      "straight",
    );
    assert.equal(turn(before, at, before), "around");
  }
});
test("closure, restriction, disconnected and same-building routes never guess", () => {
  for (const change of [
    { enabled: false },
    { restriction: "Campus closure" },
    { status: "closed" },
    { status: "unverified" },
  ]) {
    const closed = structuredClone(graph);
    closed.edges
      .filter((e) => e.from === "REF" || e.to === "REF")
      .forEach((e) => Object.assign(e, change));
    assert.equal(walkingRoute(closed, "REF", "LOC002").status, "unavailable");
  }
  assert.equal(walkingRoute(graph, "REF", "LOC049").status, "unavailable");
  assert.equal(
    walkingRoute(graph, "LOC001", "LOC003").status,
    "same-reference",
  );
  assert.equal(walkingRoute(null, "REF", "LOC002").status, "unavailable");
  const throughBuilding = structuredClone(graph);
  throughBuilding.edges.push({
    id: "unsafe-shortcut",
    from: "ADM",
    to: "LIRC",
    enabled: true,
    status: "map-reviewed",
    bidirectional: true,
  });
  assert.equal(validateGraph(throughBuilding), false);
});

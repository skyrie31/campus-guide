import { test } from "node:test";
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import {
  navigationGraph as graph,
  walkingRoute,
  turn,
  validateGraph,
} from "../src/lib/navigation";

const ids = Object.keys(graph.markers);
const unsupported = [
  "LOC049",
  "LOC053",
  "LOC054",
  "LOC055",
  "LOC056",
  "LOC057",
  "LOC058",
];
const cost = (points: typeof graph.nodes) =>
  points
    .slice(1)
    .reduce(
      (sum, p, i) =>
        sum + Math.hypot((p.x - points[i].x) * 1024, (p.y - points[i].y) * 589),
      0,
    );

test("all 4,225 ordered campus pairs: complete supported coverage, valid steps and reversible paths", () => {
  assert(validateGraph(graph));
  assert.equal(ids.length, 65);
  assert.equal(Object.keys(graph.destinations).length, 58);
  assert.deepEqual(
    ids.filter((id) => !graph.destinations[id]).sort(),
    unsupported,
  );
  assert.equal(
    graph.guidanceLabel,
    "Map-based guidance — physical verification pending.",
  );
  let available = 0,
    shared = 0,
    unavailable = 0,
    self = 0;
  const lengths = new Map<string, number>();
  for (const from of ids)
    for (const to of ids) {
      const route = walkingRoute(graph, from, to);
      const label = `${from} -> ${to}`;
      if (unsupported.includes(from) || unsupported.includes(to)) {
        assert.equal(route.status, "unavailable", label);
        assert.equal(route.points.length, 0, label);
        assert.match(route.message, /not yet available/);
        assert(
          route.message.length > 150,
          "Explain the map evidence limitation",
        );
        if (from !== to) unavailable++;
        continue;
      }
      assert.notEqual(route.status, "unavailable", label);
      assert.equal(route.points[0].id, graph.destinations[from], label);
      assert.equal(route.points.at(-1)!.id, graph.destinations[to], label);
      assert.equal(
        new Set(route.points.map((p) => p.id)).size,
        route.points.length,
        label,
      );
      lengths.set(label, cost(route.points));
      if (from === to) {
        self++;
        assert.equal(route.status, "same-reference");
      } else if (route.status === "same-reference") shared++;
      else available++;
      for (let i = 1; i < route.points.length; i++) {
        const a = route.points[i - 1].id,
          b = route.points[i].id;
        assert(
          graph.edges.some(
            (e) =>
              e.enabled &&
              !e.restriction &&
              ["map-reviewed", "walkthrough-confirmed"].includes(e.status) &&
              ((e.from === a && e.to === b) ||
                (e.bidirectional && e.from === b && e.to === a)),
          ),
          label,
        );
      }
      if (route.status === "available") {
        assert.equal(route.steps.at(-1)!.action, "arrive");
        assert(
          route.steps[0].text.includes(graph.locationLabels![from]),
          label,
        );
        assert(
          route.steps.at(-1)!.text.includes(graph.locationLabels![to]),
          label,
        );
        let end = 0;
        route.steps.forEach((step, i) => {
          assert.equal(step.number, i + 1, label);
          assert.equal(step.startIndex, end, label);
          if (i && step.action !== "arrive")
            assert.equal(
              step.action,
              turn(
                route.points[end - 1],
                route.points[end],
                route.points[end + 1],
              ),
              label,
            );
          end = step.endIndex;
        });
        assert.equal(end, route.points.length - 1, label);
      }
    }
  for (const [pair, distance] of lengths) {
    const [a, b] = pair.split(" -> ");
    assert(Math.abs(distance - lengths.get(`${b} -> ${a}`)!) < 1e-8, pair);
  }
  assert.equal(available + shared, 3306);
  assert.equal(unavailable, 854);
  assert.equal(self, 58);
  const report = {
    total: 65,
    connected: 58,
    testedPairsIncludingSelf: 4225,
    distinctPairs: 4160,
    available,
    sameReference: shared,
    covered: available + shared,
    unavailable,
    unsupported,
  };
  if (process.env.LOCATOR_COVERAGE_REPORT)
    writeFileSync(
      process.env.LOCATOR_COVERAGE_REPORT,
      JSON.stringify(report, null, 2) + "\n",
    );
  console.log(JSON.stringify(report));
});

test("printed reference reverses; shared lanes do not imply shared buildings", () => {
  for (const id of ids) {
    const forward = walkingRoute(graph, "REF", id),
      reverse = walkingRoute(graph, id, "REF");
    if (unsupported.includes(id)) {
      assert.equal(forward.status, "unavailable", id);
      assert.equal(reverse.status, "unavailable", id);
      continue;
    }
    assert.equal(forward.status, "available", id);
    assert.equal(reverse.status, "available", id);
    assert(Math.abs(cost(forward.points) - cost(reverse.points)) < 1e-8, id);
    assert.match(reverse.steps.at(-1)!.text, /printed YOU ARE HERE/);
  }
  assert.equal(walkingRoute(graph, "REF", "REF").status, "same-reference");
  assert.match(
    walkingRoute(graph, "LOC033", "LOC038").message,
    /does not imply the same building/,
  );
});

test("closed paths detour and complete isolation fails safely without resurrecting paths", () => {
  const changed = structuredClone(graph);
  changed.edges.find((e) => e.from === "REF")!.enabled = false;
  const detour = walkingRoute(changed, "REF", "LOC002");
  assert.equal(detour.status, "available");
  assert.equal(detour.points[1].id, "W_J");
  for (const edge of changed.edges.filter(
    (e) => e.from === "REF" || e.to === "REF",
  ))
    edge.enabled = false;
  assert.equal(walkingRoute(changed, "REF", "LOC002").status, "unavailable");
  assert.equal(walkingRoute(changed, "LOC002", "REF").status, "unavailable");
  const oneWay = structuredClone(graph);
  oneWay.edges
    .filter((e) => e.from === "REF" || e.to === "REF")
    .forEach((e) => {
      if (e.from === "REF") e.enabled = false;
      else e.bidirectional = false;
    });
  assert.equal(walkingRoute(oneWay, "REF", "LOC002").status, "unavailable");
  assert.equal(walkingRoute(oneWay, "LOC002", "REF").status, "available");
});

test("unchanged original map, stable marker positions and building-shortcut rejection", () => {
  const original = readFileSync(
    new URL("../../assets/images/DNSC_MAP.jpg", import.meta.url),
  );
  assert.equal(
    createHash("sha256").update(original).digest("hex"),
    graph.map.sha256,
  );
  // Receipt of all 65 marker coordinates before this completion phase.
  assert.equal(
    createHash("sha256").update(JSON.stringify(graph.markers)).digest("hex"),
    "67be849234014a369c94a1214101cacda31d419dd33a5a44234f12a1b5d3f0c4",
  );
  assert(graph.noRouteAreas!.length > 40);
  for (const [from, to] of [
    ["ADM", "LIRC"],
    ["CAFE", "SCJ"],
    ["COTTAGE510", "FOOD_LAB"],
  ]) {
    const unsafe = structuredClone(graph);
    unsafe.edges.push({
      id: "unsafe",
      from,
      to,
      enabled: true,
      status: "map-reviewed",
      bidirectional: true,
    });
    assert.equal(
      validateGraph(unsafe),
      false,
      `${from} to ${to} cuts a building`,
    );
  }
});

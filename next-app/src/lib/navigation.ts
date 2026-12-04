import bundled from "../../../shared/campus-navigation.json";

export type NavNode = {
  id: string;
  x: number;
  y: number;
  landmark: string;
  enabled: boolean;
};
export type NavEdge = {
  id: string;
  from: string;
  to: string;
  enabled: boolean;
  status: string;
  bidirectional: boolean;
  restriction?: string | null;
};
export type NavigationGraph = {
  id: string;
  version: string;
  defaultStart: string;
  map: {
    width: number;
    height: number;
    publicAsset: string;
    sha256: string;
    north: string;
  };
  guidanceLabel: string;
  endpointNote: string;
  nodes: NavNode[];
  edges: NavEdge[];
  destinations: Record<string, string>;
  markers: Record<string, { x: number; y: number }>;
  locationLabels?: Record<string, string>;
  unavailableReasons?: Record<string, string>;
  noRouteAreas?: { label: string; points: { x: number; y: number }[] }[];
};
export type RouteStep = {
  number: number;
  action: "start" | "straight" | "left" | "right" | "around" | "arrive";
  text: string;
  landmark: string;
  startIndex: number;
  endIndex: number;
};
export type WalkingRoute = {
  status: "available" | "unavailable" | "same-reference";
  from: string;
  to: string;
  points: NavNode[];
  steps: RouteStep[];
  message: string;
};
export const navigationGraph = bundled as NavigationGraph;
export const unavailableDirections =
  "Walking directions are not yet available for this location. You can view its position on the campus map.";

export function validateGraph(graph: NavigationGraph): boolean {
  if (!graph || !Array.isArray(graph.nodes) || !Array.isArray(graph.edges))
    return false;
  if (graph.map?.width !== 1024 || graph.map?.height !== 589) return false;
  if (
    !graph.markers ||
    !Object.values(graph.markers).every(
      (p) =>
        Number.isFinite(p.x) &&
        Number.isFinite(p.y) &&
        p.x >= 0 &&
        p.x <= 1 &&
        p.y >= 0 &&
        p.y <= 1,
    )
  )
    return false;
  const ids = new Set(graph.nodes.map((node) => node.id));
  if (ids.size !== graph.nodes.length || !ids.has(graph.defaultStart))
    return false;
  if (
    !graph.nodes.every(
      (n) =>
        Number.isFinite(n.x) &&
        Number.isFinite(n.y) &&
        n.x >= 0 &&
        n.x <= 1 &&
        n.y >= 0 &&
        n.y <= 1,
    )
  )
    return false;
  const byId = new Map(graph.nodes.map((node) => [node.id, node]));
  if (
    graph.edges.some((e) => {
      const a = byId.get(e.from),
        b = byId.get(e.to);
      return a && b && a.x === b.x && a.y === b.y;
    })
  )
    return false;
  if (new Set(graph.edges.map((e) => e.id)).size !== graph.edges.length)
    return false;
  if (
    graph.edges.some(
      (e) =>
        e.enabled &&
        byId.has(e.from) &&
        byId.has(e.to) &&
        graph.noRouteAreas?.some((area) =>
          crossesBuilding(byId.get(e.from)!, byId.get(e.to)!, area.points),
        ),
    )
  )
    return false;
  return (
    graph.edges.every(
      (e) => ids.has(e.from) && ids.has(e.to) && e.from !== e.to,
    ) && Object.values(graph.destinations).every((id) => ids.has(id))
  );
}

function crossesBuilding(
  a: { x: number; y: number },
  b: { x: number; y: number },
  polygon: { x: number; y: number }[],
) {
  const inside = (p: { x: number; y: number }) => {
    let result = false;
    for (let i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      const u = polygon[i],
        v = polygon[j];
      if (
        u.y > p.y !== v.y > p.y &&
        p.x < ((v.x - u.x) * (p.y - u.y)) / (v.y - u.y) + u.x
      )
        result = !result;
    }
    return result;
  };
  // Exact intersections also catch thin outlines between sampled pixels.
  // No validation cache: freshly supplied closures must always take effect.
  if (inside(a) || inside(b)) return true;
  const cross = (u: typeof a, v: typeof a, w: typeof a) =>
    (v.x - u.x) * (w.y - u.y) - (v.y - u.y) * (w.x - u.x);
  const onSegment = (u: typeof a, v: typeof a, p: typeof a) =>
    Math.abs(cross(u, v, p)) < 1e-12 &&
    p.x >= Math.min(u.x, v.x) - 1e-12 &&
    p.x <= Math.max(u.x, v.x) + 1e-12 &&
    p.y >= Math.min(u.y, v.y) - 1e-12 &&
    p.y <= Math.max(u.y, v.y) + 1e-12;
  return polygon.some((u, i) => {
    const v = polygon[(i + 1) % polygon.length];
    return (
      (cross(a, b, u) * cross(a, b, v) < 0 &&
        cross(u, v, a) * cross(u, v, b) < 0) ||
      onSegment(a, b, u) ||
      onSegment(a, b, v) ||
      onSegment(u, v, a) ||
      onSegment(u, v, b)
    );
  });
}

function vector(a: NavNode, b: NavNode, graph: NavigationGraph) {
  return {
    x: (b.x - a.x) * graph.map.width,
    y: (b.y - a.y) * graph.map.height,
  };
}
export function turn(
  a: NavNode,
  b: NavNode,
  c: NavNode,
  graph = navigationGraph,
): RouteStep["action"] {
  const first = vector(a, b, graph),
    second = vector(b, c, graph);
  const angle =
    (Math.atan2(
      first.x * second.y - first.y * second.x,
      first.x * second.x + first.y * second.y,
    ) *
      180) /
    Math.PI;
  if (Math.abs(angle) >= 155) return "around";
  if (Math.abs(angle) < 25) return "straight";
  // Image y increases downwards: positive cross product is a right turn.
  return angle > 0 ? "right" : "left";
}

function facing(a: NavNode, b: NavNode, graph: NavigationGraph) {
  const v = vector(a, b, graph);
  const angle = ((Math.atan2(v.x, -v.y) * 180) / Math.PI + 360) % 360;
  return [
    "north",
    "northeast",
    "east",
    "southeast",
    "south",
    "southwest",
    "west",
    "northwest",
  ][Math.round(angle / 45) % 8];
}

export function walkingRoute(
  graph: NavigationGraph | null,
  from: string,
  to: string,
  destinationName = "your destination",
): WalkingRoute {
  const unavailable: WalkingRoute = {
    status: "unavailable",
    from,
    to,
    points: [],
    steps: [],
    message: unavailableDirections,
  };
  if (!graph || !validateGraph(graph)) return unavailable;
  const first =
    graph.destinations[from] ??
    (from === graph.defaultStart ? from : undefined);
  const last =
    graph.destinations[to] ?? (to === graph.defaultStart ? to : undefined);
  if (!first || !last) {
    const reason =
      graph.unavailableReasons?.[from] ?? graph.unavailableReasons?.[to];
    return reason
      ? { ...unavailable, message: `${unavailableDirections} ${reason}` }
      : unavailable;
  }
  const nodes = new Map(
    graph.nodes.filter((n) => n.enabled).map((n) => [n.id, n]),
  );
  if (!nodes.has(first) || !nodes.has(last)) return unavailable;
  if (first === last)
    return {
      ...unavailable,
      status: "same-reference",
      points: [nodes.get(first)!],
      message: `${graph.locationLabels?.[from] ?? from} and ${graph.locationLabels?.[to] ?? to} share a mapped path reference: ${nodes.get(first)!.landmark}. This does not imply the same building. Confirm the individual entrance with campus staff; final approaches are unverified.`,
    };
  const adjacency = new Map<string, { id: string; cost: number }[]>();
  for (const e of graph.edges) {
    if (
      !e.enabled ||
      !["map-reviewed", "walkthrough-confirmed"].includes(e.status) ||
      e.restriction ||
      !nodes.has(e.from) ||
      !nodes.has(e.to)
    )
      continue;
    const v = vector(nodes.get(e.from)!, nodes.get(e.to)!, graph),
      cost = Math.hypot(v.x, v.y);
    adjacency.set(e.from, [
      ...(adjacency.get(e.from) ?? []),
      { id: e.to, cost },
    ]);
    if (e.bidirectional)
      adjacency.set(e.to, [
        ...(adjacency.get(e.to) ?? []),
        { id: e.from, cost },
      ]);
  }
  const distances = new Map<string, number>([[first, 0]]),
    previous = new Map<string, string>(),
    todo = new Set(nodes.keys());
  while (todo.size) {
    const current = [...todo].sort(
      (a, b) =>
        (distances.get(a) ?? Infinity) - (distances.get(b) ?? Infinity) ||
        a.localeCompare(b),
    )[0];
    if (!Number.isFinite(distances.get(current) ?? Infinity)) break;
    todo.delete(current);
    if (current === last) break;
    for (const next of adjacency.get(current) ?? []) {
      const distance = distances.get(current)! + next.cost;
      if (
        todo.has(next.id) &&
        distance < (distances.get(next.id) ?? Infinity)
      ) {
        distances.set(next.id, distance);
        previous.set(next.id, current);
      }
    }
  }
  if (!previous.has(last)) return unavailable;
  const path = [last];
  while (path[0] !== first) {
    const p = previous.get(path[0]);
    if (!p) return unavailable;
    path.unshift(p);
  }
  const points = path.map((id) => nodes.get(id)!);
  const steps: RouteStep[] = [];
  let start = 0;
  while (start < points.length - 1) {
    let end = start + 1;
    while (
      end < points.length - 1 &&
      turn(points[end - 1], points[end], points[end + 1], graph) === "straight"
    )
      end++;
    const action =
      start === 0
        ? "start"
        : turn(points[start - 1], points[start], points[start + 1], graph);
    const movement =
      action === "start"
        ? `Face ${facing(points[0], points[1], graph)} and follow the mapped path`
        : action === "straight"
          ? "Continue along the mapped path"
          : action === "around"
            ? "Turn around on the mapped path"
            : `Turn ${action}`;
    const passed = points
      .slice(start + 1, end)
      .filter((point) => /location \d/.test(point.landmark))
      .map((point) => point.landmark);
    steps.push({
      number: steps.length + 1,
      action,
      text: `${movement}${start ? ` at ${points[start].landmark}` : ` from ${graph.locationLabels?.[from] ?? points[0].landmark}`} toward ${points[end].landmark}.${passed.length ? ` Pass ${passed.join("; ")}.` : ""}`,
      landmark: points[end].landmark,
      startIndex: start,
      endIndex: end,
    });
    start = end;
  }
  steps.push({
    number: steps.length + 1,
    action: "arrive",
    text: `Stop at ${points.at(-1)!.landmark}, the mapped reference for ${graph.locationLabels?.[to] ?? (to === graph.defaultStart ? "the printed YOU ARE HERE point" : destinationName)}. Confirm the entrance and current access with campus staff.`,
    landmark: points.at(-1)!.landmark,
    startIndex: points.length - 1,
    endIndex: points.length - 1,
  });
  return {
    status: "available",
    from,
    to,
    points,
    steps,
    message: graph.guidanceLabel,
  };
}

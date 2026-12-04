import raw from "@/data/catalog.json";
import { serverClient } from "./supabase/server";
import type { Content } from "./types";
import { mergeCatalog } from "./knowledge";
import {
  navigationGraph,
  validateGraph,
  type NavigationGraph,
} from "./navigation";
import type { SupabaseClient } from "@supabase/supabase-js";

async function sharedNavigation(
  client: SupabaseClient | null,
): Promise<NavigationGraph | null> {
  if (!client) return navigationGraph;
  const [nodes, edges, links] = await Promise.all([
    client
      .from("campus_nav_nodes")
      .select("*")
      .eq("map_id", navigationGraph.id),
    client
      .from("campus_nav_edges")
      .select("*")
      .eq("map_id", navigationGraph.id),
    client
      .from("campus_location_navigation")
      .select("*")
      .eq("map_id", navigationGraph.id),
  ]);
  const errors = [nodes.error, edges.error, links.error].filter(Boolean);
  // Only an unapplied additive migration permits the bundled map review.
  // Transport/permission errors must not restore paths that staff may have closed.
  if (errors.length)
    return errors.length === 3 &&
      errors.every((e) => ["PGRST205", "42P01"].includes(e!.code))
      ? navigationGraph
      : null;
  if (nodes.data!.some((n) => n.map_sha !== navigationGraph.map.sha256))
    return null;
  const graph: NavigationGraph = {
    ...navigationGraph,
    nodes: nodes.data!.map((n) => ({
      id: n.id,
      x: Number(n.x),
      y: Number(n.y),
      landmark: n.landmark,
      enabled: n.enabled,
    })),
    edges: edges.data!.map((e) => ({
      id: e.id,
      from: e.from_id,
      to: e.to_id,
      enabled: e.enabled,
      status: e.status,
      bidirectional: e.bidirectional,
      restriction: e.restriction,
    })),
    destinations: Object.fromEntries(
      links
        .data!.filter((x) => x.node_id)
        .map((x) => [x.content_id, x.node_id]),
    ),
    markers: Object.fromEntries(
      links.data!.map((x) => [
        x.content_id,
        { x: Number(x.position_x), y: Number(x.position_y) },
      ]),
    ),
  };
  return validateGraph(graph) ? graph : null;
}
export async function catalog(options: { navigation?: boolean } = {}): Promise<{
  items: Content[];
  preview: boolean;
  error?: string;
  navigation: NavigationGraph | null;
}> {
  const client = await serverClient();
  if (!client)
    return {
      items: mergeCatalog(raw as Content[]),
      preview: true,
      navigation: navigationGraph,
    };
  try {
    const { data, error } = await client
      .from("campus_content")
      .select("*")
      .order("id");
    if (error) throw error;
    return {
      items: mergeCatalog(data as Content[]),
      preview: false,
      navigation: options.navigation ? await sharedNavigation(client) : null,
    };
  } catch {
    return {
      items: [],
      preview: false,
      error: "Campus information could not be loaded. Please try again later.",
      navigation: null,
    };
  }
}

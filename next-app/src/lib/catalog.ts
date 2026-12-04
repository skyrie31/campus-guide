import raw from "@/data/catalog.json";
import { serverClient } from "./supabase/server";
import type { Content } from "./types";
export async function catalog(): Promise<{
  items: Content[];
  preview: boolean;
  error?: string;
}> {
  const client = await serverClient();
  if (!client) return { items: raw as Content[], preview: true };
  try {
    const { data, error } = await client
      .from("campus_content")
      .select("*")
      .order("id");
    if (error) throw error;
    return { items: data as Content[], preview: false };
  } catch {
    return {
      items: [],
      preview: false,
      error: "Campus information could not be loaded. Please try again later.",
    };
  }
}

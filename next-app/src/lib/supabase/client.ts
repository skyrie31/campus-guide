"use client";
import { createBrowserClient } from "@supabase/ssr";
import { supabaseKey, supabaseUrl } from "./config";
export function browserClient() {
  if (!supabaseUrl || !supabaseKey)
    throw new Error("Account services are not configured yet.");
  return createBrowserClient(supabaseUrl, supabaseKey);
}

// Explicit read-only hosted check. Never print configuration values or records.
import { createRequire } from "node:module";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";
import { createClient } from "@supabase/supabase-js";

const require = createRequire(import.meta.url);
const { loadEnvConfig } = require("@next/env");
const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const canonical = (value) =>
  Array.isArray(value)
    ? value.map(canonical)
    : value && typeof value === "object"
      ? Object.fromEntries(
          Object.entries(value)
            .sort(([a], [b]) => a.localeCompare(b))
            .map(([k, v]) => [k, canonical(v)]),
        )
      : value;

try {
  loadEnvConfig(root, true, {
    info() {},
    error() {
      throw new Error("Local environment could not be loaded.");
    },
  });
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
  if (!url?.startsWith("https://") || !key?.startsWith("sb_publishable_"))
    throw new Error(
      "Configure the public project URL and publishable key first.",
    );
  const flutterSource = await readFile(
    resolve(root, "../lib/services/public_client_configuration.dart"),
    "utf8",
  );
  const flutter = {
    SUPABASE_URL:
      flutterSource.match(/static const url\s*=\s*'([^']+)'/)?.[1] ?? "",
    SUPABASE_PUBLISHABLE_KEY:
      flutterSource.match(/static const publishableKey\s*=\s*'([^']+)'/)?.[1] ??
      "",
  };
  if (
    url.replace(/\/$/, "") !== flutter.SUPABASE_URL.replace(/\/$/, "") ||
    key !== flutter.SUPABASE_PUBLISHABLE_KEY
  )
    throw new Error("Flutter and Next.js configuration do not match.");
  const client = createClient(url, key, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
      detectSessionInUrl: false,
    },
  });
  const { data, error } = await client
    .from("campus_content")
    .select("id,kind,title,category,body,details,location_id")
    .order("id");
  if (error)
    throw new Error(
      "Hosted catalog request failed; inspect project/schema/RLS configuration.",
    );
  const preview = JSON.parse(
    await readFile(resolve(root, "src/data/catalog.json"), "utf8"),
  );
  const expected = preview
    .map((row) => ({ ...row, location_id: row.location_id ?? null }))
    .sort((a, b) => a.id.localeCompare(b.id));
  const match =
    JSON.stringify(canonical(data)) === JSON.stringify(canonical(expected));
  if (!match || data.length !== 25)
    throw new Error(
      "Hosted records differ from the preserved 25-record catalog; no overwrite was attempted.",
    );
  const denied = {};
  for (const table of ["favorites", "personal_notes"]) {
    const result = await client.from(table).select("user_id").limit(0);
    denied[table] =
      [401, 403].includes(result.status) && result.error?.code === "42501";
    if (!denied[table])
      throw new Error(
        "Anonymous private-table permissions require inspection.",
      );
  }
  console.log(
    JSON.stringify(
      {
        client: "Supabase JS used by Next.js",
        read_only: true,
        matching_client_configuration: true,
        campus_content_records: data.length,
        original_records_match: true,
        content_kinds: Object.fromEntries(
          ["location", "procedure", "faq", "information"].map((kind) => [
            kind,
            data.filter((x) => x.kind === kind).length,
          ]),
        ),
        anonymous_private_reads_denied: denied,
        hosted_writes_performed: false,
      },
      null,
      2,
    ),
  );
} catch (error) {
  // All thrown messages above are fixed text; SDK objects/headers are not logged.
  const known =
    error instanceof Error &&
    [
      "Local environment could not be loaded.",
      "Configure the public project URL and publishable key first.",
      "Flutter and Next.js configuration do not match.",
      "Hosted catalog request failed; inspect project/schema/RLS configuration.",
      "Hosted records differ from the preserved 25-record catalog; no overwrite was attempted.",
      "Anonymous private-table permissions require inspection.",
    ].includes(error.message);
  console.error(
    known
      ? error.message
      : "Hosted connection check failed. No configuration values were printed.",
  );
  process.exitCode = 1;
}

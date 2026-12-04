// GET-only Auth/permission checks. No credentials beyond public app config,
// account creation, sign-in, session export or hosted data writes.
import { createRequire } from "node:module";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createClient } from "@supabase/supabase-js";

const require = createRequire(import.meta.url);
const { loadEnvConfig } = require("@next/env");
const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");

try {
  loadEnvConfig(root, true, { info() {}, error() {} });
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
  if (!url?.startsWith("https://") || !key?.startsWith("sb_publishable_"))
    throw new Error();
  const options = {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
      detectSessionInUrl: false,
    },
    global: {
      fetch: (input, init) =>
        fetch(input, { ...init, signal: AbortSignal.timeout(15000) }),
    },
  };
  const anonymous = createClient(url, key, options);
  const catalog = await anonymous
    .from("campus_content")
    .select("id", { count: "exact", head: true });
  if (catalog.error || catalog.count !== 25) throw new Error();
  const anonymousDenial = {};
  for (const table of ["favorites", "personal_notes"]) {
    const result = await anonymous.from(table).select("user_id").limit(0);
    anonymousDenial[table] =
      [401, 403].includes(result.status) && result.error?.code === "42501";
    if (!anonymousDenial[table]) throw new Error();
  }
  const invalidUser = await anonymous.auth.getUser(
    "campusguide-invalid-test-token",
  );
  if (
    invalidUser.data.user ||
    !invalidUser.error ||
    ![400, 401, 403].includes(invalidUser.error.status)
  )
    throw new Error();
  const invalid = createClient(url, key, {
    ...options,
    global: {
      ...options.global,
      headers: { Authorization: "Bearer campusguide-invalid-test-token" },
    },
  });
  const invalidPrivate = await invalid
    .from("personal_notes")
    .select("user_id")
    .limit(0);
  if (
    invalidPrivate.status !== 401 ||
    !invalidPrivate.error ||
    invalidPrivate.error.code === "42501"
  )
    throw new Error();
  console.log(
    JSON.stringify(
      {
        result: "PASS",
        read_only: true,
        campus_content_records: catalog.count,
        anonymous_private_reads_denied: anonymousDenial,
        invalid_token_user_rejected: {
          status: invalidUser.error.status,
          code: invalidUser.error.code,
        },
        invalid_token_private_read_rejected: {
          status: invalidPrivate.status,
          code: invalidPrivate.error.code,
        },
        accounts_created: 0,
        sign_in_attempts: 0,
        hosted_data_writes: 0,
        real_expired_session_tested: false,
      },
      null,
      2,
    ),
  );
} catch {
  console.error(
    "Read-only Auth check did not pass. No configuration values, tokens or raw server errors were printed.",
  );
  process.exitCode = 1;
}

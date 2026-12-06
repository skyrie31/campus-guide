import { test } from "node:test";
import assert from "node:assert/strict";
import { validateProductionConfiguration } from "../src/lib/production-configuration";

test("production rejects missing, secret, incomplete and foreign client configuration", () => {
  const approved = {
    url: "https://testproject.supabase.co",
    key: "sb_publishable_" + "a".repeat(30),
  };
  const valid = {
    NEXT_PUBLIC_SUPABASE_URL: approved.url,
    NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: approved.key,
  };
  assert.doesNotThrow(() => validateProductionConfiguration(valid, approved));
  for (const invalid of [
    {},
    { ...valid, NEXT_PUBLIC_SUPABASE_URL: undefined },
    { ...valid, NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: "" },
    { ...valid, NEXT_PUBLIC_SUPABASE_URL: "https://other.supabase.co" },
    {
      ...valid,
      NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: "sb_" + "secret_" + "b".repeat(30),
    },
    { ...valid, NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: approved.key + "\n" },
  ]) {
    assert.throws(
      () => validateProductionConfiguration(invalid, approved),
      /No configuration values were logged/,
    );
  }
});

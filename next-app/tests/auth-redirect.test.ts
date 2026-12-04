import { test } from "node:test";
import assert from "node:assert/strict";
import { authCallbackOrigin } from "../src/lib/auth-redirect";

test("local confirmation redirects preserve cookie host without trusting arbitrary hosts", () => {
  const origin = (url: string, host?: string) =>
    authCallbackOrigin(new Request(url, { headers: host ? { host } : {} }));
  assert.equal(
    origin("http://localhost:3010/auth/callback", "127.0.0.1:3010"),
    "http://127.0.0.1:3010",
  );
  assert.equal(
    origin("http://127.0.0.1:3000/auth/callback", "localhost:3000"),
    "http://localhost:3000",
  );
  for (const host of [
    "evil.example",
    "127.0.0.1:9999",
    "127.0.0.1:3010@evil.example",
    "invalid host",
    "127.0.0.1:3010/elsewhere",
    "127.0.0.1:3010?override",
    "user@127.0.0.1:3010",
  ])
    assert.equal(
      origin("http://localhost:3010/auth/callback", host),
      "http://localhost:3010",
      host,
    );
  assert.equal(
    origin("https://campus.example/auth/callback", "evil.example"),
    "https://campus.example",
  );
  assert.equal(
    origin("http://localhost:3010/auth/callback"),
    "http://localhost:3010",
  );
});

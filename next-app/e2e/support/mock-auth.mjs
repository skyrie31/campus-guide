// Isolated browser/SSR fixture. Never creates accounts or writes to Supabase.
import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { resolve } from "node:path";
// These fixture commands run from next-app, like the normal Playwright command.
const root = resolve(process.cwd());
const require = createRequire(resolve(root, "package.json"));
require("@next/env").loadEnvConfig(root, true, { info() {}, error() {} });
export const fixtureUrl = "http://127.0.0.1:3131";
export const appUrl =
  process.env.PLAYWRIGHT_BASE_URL || "http://127.0.0.1:3001";
export const projectUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
export const users = [
  "00000000-0000-0000-0000-000000000001",
  "00000000-0000-0000-0000-000000000002",
];
const encode = (value) =>
  Buffer.from(JSON.stringify(value)).toString("base64url");
export function session(index) {
  const exp = Math.floor(Date.now() / 1000) + 3600;
  return {
    access_token: `${encode({ alg: "HS256" })}.${encode({ sub: users[index], exp, aud: "authenticated" })}.campusguide-ui-test`,
    refresh_token: "test",
    token_type: "bearer",
    expires_in: 3600,
    expires_at: exp,
    user: {
      id: users[index],
      aud: "authenticated",
      role: "authenticated",
      email: `${index ? "b" : "a"}@example.invalid`,
      app_metadata: {},
      user_metadata: {},
      created_at: "2026-12-04T00:00:00Z",
      email_confirmed_at: "2026-12-04T00:00:00Z",
    },
  };
}
export function cookie(index) {
  return {
    name: `sb-${new URL(projectUrl).hostname.split(".")[0]}-auth-token`,
    value: `base64-${encode(session(index))}`,
    url: appUrl,
    sameSite: /** @type {"Lax"} */ ("Lax"),
  };
}

if (process.env.CAMPUSGUIDE_AUTH_PRELOAD === "true") {
  const realFetch = globalThis.fetch;
  globalThis.fetch = async (input, init) => {
    const request = new Request(input, init);
    if (
      new URL(request.url).origin === new URL(projectUrl).origin &&
      (process.env.CAMPUSGUIDE_PUBLIC_PRELOAD === "true" ||
        request.headers.get("authorization")?.endsWith(".campusguide-ui-test"))
    ) {
      const path = new URL(request.url);
      return realFetch(
        new Request(fixtureUrl + path.pathname + path.search, request),
      );
    }
    return realFetch(request);
  };
}

if (process.argv.includes("--serve")) {
  const catalog = JSON.parse(
    readFileSync(resolve(root, "src/data/catalog.json"), "utf8"),
  );
  const navigation = JSON.parse(
    readFileSync(resolve(root, "../shared/campus-navigation.json"), "utf8"),
  );
  const additions = JSON.parse(
    readFileSync(resolve(root, "../shared/campus-knowledge.json"), "utf8"),
  ).records;
  let favorites,
    notes,
    unconfirmed = false,
    graphFixture = null;
  function reset() {
    unconfirmed = false;
    graphFixture = null;
    favorites = users.map((id, i) => ({
      owner: id,
      ids: new Set([`LOC00${i + 1}`]),
    }));
    notes = users.map((id, i) => ({
      id: `00000000-0000-0000-0000-00000000001${i}`,
      user_id: id,
      content_id: `LOC00${i + 1}`,
      body: `Private reminder ${i ? "B" : "A"}`,
      updated_at: "2026-12-04T00:00:00Z",
    }));
  }
  reset();
  createServer(async (req, res) => {
    const reply = (value, status = 200) => {
      res.writeHead(status, { "content-type": "application/json" });
      res.end(JSON.stringify(value));
    };
    try {
      const url = new URL(req.url, fixtureUrl);
      let body = "";
      for await (const chunk of req) body += chunk;
      const data = body ? JSON.parse(body) : {};
      if (url.pathname === "/fixture/reset") {
        reset();
        return reply({ ok: true });
      }
      if (url.pathname === "/fixture/unconfirmed") {
        unconfirmed = true;
        return reply({ ok: true });
      }
      if (
        url.pathname === "/auth/v1/token" &&
        url.searchParams.get("grant_type") === "pkce" &&
        data.auth_code === "confirmed-ui-test-code"
      ) {
        return reply(session(0));
      }
      if (url.pathname === "/fixture/change-note") {
        notes[0].body = "Changed by another client";
        notes[0].updated_at = "2026-12-04T01:00:00Z";
        return reply({ ok: true });
      }
      if (url.pathname === "/fixture/close-path") {
        graphFixture = structuredClone(navigation);
        graphFixture.edges
          .filter((e) => e.from === "REF" || e.to === "REF")
          .forEach((e) => {
            e.enabled = false;
          });
        return reply({ ok: true });
      }
      if (url.pathname === "/rest/v1/campus_content" && req.method === "GET")
        return reply(graphFixture ? [...catalog, ...additions] : catalog);
      if (
        [
          "campus_nav_nodes",
          "campus_nav_edges",
          "campus_location_navigation",
        ].includes(url.pathname.split("/").at(-1))
      ) {
        if (graphFixture) {
          const table = url.pathname.split("/").at(-1),
            g = graphFixture;
          return reply(
            table === "campus_nav_nodes"
              ? g.nodes.map((n) => ({
                  ...n,
                  map_id: g.id,
                  map_sha: g.map.sha256,
                }))
              : table === "campus_nav_edges"
                ? g.edges.map((e) => ({
                    ...e,
                    map_id: g.id,
                    from_id: e.from,
                    to_id: e.to,
                  }))
                : Object.entries(g.markers).map(([id, p]) => ({
                    content_id: id,
                    map_id: g.id,
                    node_id: g.destinations[id] ?? null,
                    position_x: p.x,
                    position_y: p.y,
                  })),
          );
        }
        return reply(
          {
            code: "PGRST205",
            message: "Prepared migration not applied in fixture",
          },
          404,
        );
      }
      const token = req.headers.authorization ?? "";
      if (!token.endsWith(".campusguide-ui-test"))
        return reply({ code: "bad_jwt" }, 401);
      const owner = JSON.parse(
        Buffer.from(token.split(".")[1], "base64url").toString(),
      ).sub;
      const index = users.indexOf(owner);
      if (index < 0) return reply({ code: "bad_jwt" }, 401);
      if (url.pathname === "/auth/v1/user")
        return reply({
          ...session(index).user,
          ...(unconfirmed ? { email_confirmed_at: null } : {}),
        });
      if (url.pathname === "/auth/v1/logout") return reply({});
      const table = url.pathname.split("/").at(-1);
      if (table === "campus_content" && req.method === "GET")
        return reply(catalog);
      if (
        url.searchParams.has("user_id") &&
        url.searchParams.get("user_id") !== `eq.${owner}`
      )
        return reply({ code: "42501" }, 403);
      if (table === "favorites") {
        if (req.method === "HEAD") {
          res.writeHead(200, {
            "content-range": `*/${favorites[index].ids.size}`,
          });
          return res.end();
        }
        if (req.method === "GET")
          return reply(
            [...favorites[index].ids].map((id) => ({
              content_id: id,
              campus_content: catalog.find((x) => x.id === id),
            })),
          );
        if (req.method === "POST") {
          if (data.user_id !== owner) return reply({ code: "42501" }, 403);
          if (favorites[index].ids.has(data.content_id))
            return reply({ code: "23505" }, 409);
          favorites[index].ids.add(data.content_id);
          return reply([]);
        }
        if (req.method === "DELETE") {
          const id = url.searchParams.get("content_id")?.replace(/^eq\./, "");
          if (!favorites[index].ids.has(id)) return reply([]);
          favorites[index].ids.delete(id);
          notes = notes.filter(
            (n) => n.user_id !== owner || n.content_id !== id,
          );
          return reply([{ content_id: id }]);
        }
      }
      if (table === "personal_notes" && req.method === "GET")
        return reply(notes.filter((x) => x.user_id === owner));
      if (table === "personal_notes") {
        const single = req.headers.accept?.includes("vnd.pgrst.object");
        if (req.method === "POST") {
          if (
            data.user_id !== owner ||
            !favorites[index].ids.has(data.content_id) ||
            !data.body?.trim() ||
            data.body.length > 2000
          )
            return reply({ code: "42501" }, 403);
          const note = {
            ...data,
            id: `00000000-0000-0000-0000-${String(notes.length + 20).padStart(12, "0")}`,
            updated_at: "2026-12-05T00:00:00Z",
          };
          notes.push(note);
          return reply(single ? note : [note]);
        }
        const id = url.searchParams.get("id")?.replace(/^eq\./, ""),
          note = notes.find((n) => n.id === id && n.user_id === owner);
        if (!note) return reply([]);
        if (req.method === "PATCH") {
          if (!data.body?.trim() || data.body.length > 2000)
            return reply({ code: "23514" }, 400);
          note.body = data.body;
          note.updated_at = "2026-12-05T01:00:00Z";
          return reply(single ? note : [note]);
        }
        if (req.method === "DELETE") {
          notes = notes.filter((n) => n !== note);
          return reply([{ id: note.id }]);
        }
      }
      return reply({ code: "MOCK_UNHANDLED" }, 400);
    } catch {
      reply({ code: "MOCK_FAILURE" }, 500);
    }
  }).listen(3131, "127.0.0.1", () =>
    process.stdout.write("Isolated Auth fixture ready on loopback.\n"),
  );
}

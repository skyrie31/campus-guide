import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { PGlite } from "@electric-sql/pglite";
test("prepared additions/navigation preserve originals and reject student edits", async () => {
  const db = new PGlite();
  const sql = (path: string) =>
    readFile(new URL("../../supabase/" + path, import.meta.url), "utf8");
  try {
    await db.exec(
      "create role anon; create role authenticated; create schema auth; create table auth.users(id uuid primary key); create function auth.uid() returns uuid language sql stable as $$select null::uuid$$; grant usage on schema auth,public to anon,authenticated;",
    );
    await db.exec(await sql("migrations/202612040001_campusguide.sql"));
    await db.exec(await sql("seed.sql"));
    const original = await db.query<{ id: string }>(
      "select id,kind,title,category,body,details,location_id from campus_content order by id",
    );
    const additions = await sql(
      "migrations/202612050001_reviewed_campus_additions.sql",
    );
    await db.exec(additions);
    await db.exec(additions); // Data additions are idempotent and never overwrite.
    await db.exec(await sql("migrations/202612050002_campus_navigation.sql"));
    const after = await db.query(
      "select id,kind,title,category,body,details,location_id from campus_content where id = any($1) order by id",
      [original.rows.map((r) => r.id)],
    );
    assert.deepEqual(after.rows, original.rows);
    for (const [table, expected] of [
      ["campus_content", 147],
      ["campus_nav_nodes", 111],
      ["campus_nav_edges", 118],
      ["campus_location_navigation", 65],
    ] as const) {
      await db.exec("set role anon");
      assert.equal(
        (
          await db.query<{ n: number }>(
            `select count(*)::integer as n from ${table}`,
          )
        ).rows[0].n,
        expected,
      );
      await assert.rejects(
        db.query(`delete from ${table} where false`),
        /permission denied/,
      );
      const column =
        table === "campus_location_navigation" ? "content_id" : "id";
      await assert.rejects(
        db.query(`insert into ${table} default values`),
        /permission denied/,
      );
      await assert.rejects(
        db.query(`update ${table} set ${column}=${column} where false`),
        /permission denied/,
      );
      await db.exec("reset role; set role authenticated");
      await assert.rejects(
        db.query(`delete from ${table} where false`),
        /permission denied/,
      );
      await assert.rejects(
        db.query(`insert into ${table} default values`),
        /permission denied/,
      );
      await assert.rejects(
        db.query(`update ${table} set ${column}=${column} where false`),
        /permission denied/,
      );
      await db.exec("reset role");
    }
    const rls = await db.query<{ relrowsecurity: boolean }>(
      "select relrowsecurity from pg_class where relname in ('campus_nav_nodes','campus_nav_edges','campus_location_navigation')",
    );
    assert.equal(rls.rows.length, 3);
    assert(rls.rows.every((r) => r.relrowsecurity));
    await db.exec(
      "update campus_content set body='Synthetic conflict' where id='LOC006'",
    );
    await assert.rejects(db.exec(additions), /different content/);
  } finally {
    await db.close();
  }
});

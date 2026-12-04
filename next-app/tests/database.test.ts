import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { PGlite } from "@electric-sql/pglite";

// Real local PostgreSQL engine; Auth identity is simulated. No remote requests.
test("schema, CRUD, constraints and two-user RLS in isolated PostgreSQL", async () => {
  const db = new PGlite();
  const a = "00000000-0000-0000-0000-000000000001",
    b = "00000000-0000-0000-0000-000000000002";
  try {
    const preflight = await readFile(
      new URL("../../supabase/verification/01_preflight.sql", import.meta.url),
      "utf8",
    );
    const before = await db.query<{ present: boolean }>(preflight);
    assert.equal(before.rows.length, 5);
    assert.ok(before.rows.every((row) => row.present === false));
    await db.exec(`create role anon; create role authenticated; create schema auth;
      create table auth.users(id uuid primary key);
      insert into auth.users values ('${a}'),('${b}');
      create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
      grant usage on schema auth,public to anon,authenticated;
      grant execute on function auth.uid() to anon,authenticated;`);
    await db.exec(
      await readFile(
        new URL(
          "../../supabase/migrations/202612040001_campusguide.sql",
          import.meta.url,
        ),
        "utf8",
      ),
    );
    await db.exec(
      await readFile(
        new URL("../../supabase/seed.sql", import.meta.url),
        "utf8",
      ),
    );
    const after = await db.query<{ present: boolean }>(preflight);
    assert.ok(after.rows.every((row) => row.present === true));
    const inspection = await db.query<{ configuration_report: string }>(
      await readFile(
        new URL(
          "../../supabase/verification/02_schema_and_counts.sql",
          import.meta.url,
        ),
        "utf8",
      ),
    );
    const configuration = JSON.parse(inspection.rows[0].configuration_report);
    assert.deepEqual(configuration.record_counts, {
      campus_content: 25,
      favorites: 0,
      personal_notes: 0,
    });
    assert.deepEqual(configuration.content_kinds, {
      location: 4,
      procedure: 4,
      faq: 5,
      information: 12,
    });
    assert.equal(configuration.rls.length, 3);
    assert.ok(
      configuration.rls.every((row: { enabled: boolean }) => row.enabled),
    );
    assert.equal(configuration.policies.length, 8);
    assert.equal(configuration.triggers.length, 3);
    assert.equal(configuration.functions.length, 2);
    const definitions = await db.query<{ definition_report: string }>(
      await readFile(
        new URL(
          "../../supabase/verification/03_columns_and_functions.sql",
          import.meta.url,
        ),
        "utf8",
      ),
    );
    const definitionReport = JSON.parse(definitions.rows[0].definition_report);
    assert.equal(definitionReport.columns.length, 17);
    assert.equal(
      definitionReport.columns.filter(
        (column: { not_null: boolean }) => column.not_null,
      ).length,
      16,
    );
    assert.equal(
      definitionReport.columns.filter(
        (column: { default: string | null }) => column.default !== null,
      ).length,
      6,
    );
    assert.equal(definitionReport.functions.length, 2);
    assert.ok(
      definitionReport.functions.every(
        (fn: { security_definer: boolean; definition: string }) =>
          !fn.security_definer && fn.definition.includes("RETURNS trigger"),
      ),
    );
    assert.equal(definitionReport.client_roles.length, 2);
    assert.ok(
      definitionReport.client_roles.every(
        (role: { superuser: boolean; bypass_rls: boolean }) =>
          !role.superuser && !role.bypass_rls,
      ),
    );
    assert.equal(definitionReport.constraint_validation.length, 12);
    assert.ok(
      definitionReport.constraint_validation.every(
        (constraint: { validated: boolean }) => constraint.validated,
      ),
    );
    await db.exec("set role anon");
    assert.equal(
      (await db.query("select * from public.campus_content")).rows.length,
      25,
    );
    await assert.rejects(
      db.query(
        `insert into public.campus_content(id,kind,title,category,body) values ('bad','location','bad','','')`,
      ),
    );
    await assert.rejects(db.query("select * from public.personal_notes"));
    await assert.rejects(db.query("select * from public.favorites"));
    await assert.rejects(
      db.query(
        "update public.campus_content set title='Blocked' where id='LOC001'",
      ),
    );
    await assert.rejects(
      db.query("delete from public.campus_content where id='LOC001'"),
    );
    await assert.rejects(
      db.query(
        "insert into public.favorites(user_id,content_id) values ($1,$2)",
        [a, "LOC001"],
      ),
    );
    await assert.rejects(
      db.query("delete from public.favorites where content_id='LOC001'"),
    );
    await assert.rejects(
      db.query(
        "insert into public.personal_notes(user_id,content_id,body) values ($1,$2,$3)",
        [a, "LOC001", "Blocked"],
      ),
    );
    await assert.rejects(
      db.query("update public.personal_notes set body='Blocked'"),
    );
    await assert.rejects(db.query("delete from public.personal_notes"));
    await db.exec("reset role; set role authenticated");
    await db.query("select set_config('request.jwt.claim.sub',$1,false)", [a]);
    await db.query(
      "insert into public.favorites(user_id,content_id) values ($1,$2)",
      [a, "LOC001"],
    );
    await assert.rejects(
      db.query(
        "insert into public.favorites(user_id,content_id) values ($1,$2)",
        [a, "LOC001"],
      ),
    );
    await assert.rejects(
      db.query(
        "insert into public.favorites(user_id,content_id) values ($1,$2)",
        [b, "LOC002"],
      ),
    );
    await assert.rejects(
      db.query(
        "insert into public.favorites(user_id,content_id) values ($1,$2)",
        [a, "FAQ001"],
      ),
    );
    await assert.rejects(
      db.query(
        "insert into public.favorites(user_id,content_id) values ($1,$2)",
        [a, "MISSING"],
      ),
    );
    const note = await db.query<{ id: string }>(
      "insert into public.personal_notes(user_id,content_id,body) values ($1,$2,$3) returning id",
      [a, "LOC001", "Bring documents"],
    );
    const id = note.rows[0].id;
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      1,
    );
    await db.query("update public.personal_notes set body=$1 where id=$2", [
      "Edited reminder",
      id,
    ]);
    assert.equal(
      (
        await db.query<{ body: string }>(
          "select body from public.personal_notes where id=$1",
          [id],
        )
      ).rows[0].body,
      "Edited reminder",
    );
    await assert.rejects(
      db.query("update public.personal_notes set body=$1 where id=$2", [
        " ".repeat(3),
        id,
      ]),
    );
    await assert.rejects(
      db.query("update public.personal_notes set body=$1 where id=$2", [
        "x".repeat(2001),
        id,
      ]),
    );
    await assert.rejects(
      db.query("update public.personal_notes set user_id=$1 where id=$2", [
        b,
        id,
      ]),
    );
    await assert.rejects(
      db.query(
        "update public.campus_content set title='Tampered' where id='LOC001'",
      ),
    );
    await assert.rejects(
      db.query("delete from public.campus_content where id='LOC001'"),
    );
    await db.query("select set_config('request.jwt.claim.sub',$1,false)", [b]);
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      0,
    );
    assert.equal(
      (await db.query("select * from public.favorites")).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "update public.personal_notes set body=$1 where id=$2 returning id",
          ["stolen", id],
        )
      ).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "delete from public.personal_notes where id=$1 returning id",
          [id],
        )
      ).rows.length,
      0,
    );
    await assert.rejects(
      db.query(
        "insert into public.personal_notes(user_id,content_id,body) values ($1,$2,$3)",
        [b, "LOC001", "Cross-owner relationship"],
      ),
    );
    await db.query(
      "insert into public.favorites(user_id,content_id) values ($1,$2)",
      [b, "LOC002"],
    );
    const noteB = await db.query<{ id: string }>(
      "insert into public.personal_notes(user_id,content_id,body) values ($1,$2,$3) returning id",
      [b, "LOC002", "Account B note"],
    );
    await db.query("select set_config('request.jwt.claim.sub',$1,false)", [a]);
    assert.equal(
      (
        await db.query("select id from public.personal_notes where id=$1", [
          noteB.rows[0].id,
        ])
      ).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "update public.personal_notes set body='Blocked' where id=$1 returning id",
          [noteB.rows[0].id],
        )
      ).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "delete from public.personal_notes where id=$1 returning id",
          [noteB.rows[0].id],
        )
      ).rows.length,
      0,
    );
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      1,
    );
    await db.query("delete from public.personal_notes where id=$1", [id]);
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      0,
    );
    await db.query(
      "insert into public.personal_notes(user_id,content_id,body) values ($1,$2,$3)",
      [a, "LOC001", "Cascade test"],
    );
    await db.query(
      "delete from public.favorites where user_id=$1 and content_id=$2",
      [a, "LOC001"],
    );
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      0,
    );
    await db.query("select set_config('request.jwt.claim.sub',$1,false)", [b]);
    assert.equal(
      (await db.query("select * from public.personal_notes")).rows.length,
      1,
    );
  } finally {
    await db.close();
  }
});

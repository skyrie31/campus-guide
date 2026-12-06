import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { PGlite } from "@electric-sql/pglite";

// Tests a PREPARED content correction locally, never applies hosted changes.
test("procedure review preserves original identities, private records and security; conflicts abort atomically", async () => {
  const db = new PGlite();
  const sql = (file: string) =>
    readFile(new URL("../../supabase/" + file, import.meta.url), "utf8");
  const correction = await sql(
    "migrations/202612060001_reviewed_procedure_details.sql",
  );
  try {
    await db.exec(`create role anon; create role authenticated;
      create schema auth; create table auth.users(id uuid primary key);
      create function auth.uid() returns uuid language sql stable as $$select null::uuid$$;
      grant usage on schema auth,public to anon,authenticated;`);
    await db.exec(await sql("migrations/202612040001_campusguide.sql"));
    await db.exec(await sql("seed.sql"));
    await db.exec(`insert into auth.users values ('00000000-0000-0000-0000-000000000001');
      insert into favorites(user_id,content_id) values ('00000000-0000-0000-0000-000000000001','PROC001');
      insert into personal_notes(user_id,content_id,body) values ('00000000-0000-0000-0000-000000000001','PROC001','Isolated preservation fixture');
      update campus_content set details=details || '{"localMetadata":"retain"}'::jsonb where id='PROC001';`);
    const catalog = () =>
      db.query<{ id: string; details: Record<string, unknown> }>(
        "select * from campus_content order by id",
      );
    const privateData = async () => ({
      favorites: (await db.query("select * from favorites")).rows,
      notes: (await db.query("select * from personal_notes")).rows,
    });
    const original = (await catalog()).rows;
    const personal = await privateData();
    await db.exec(correction);
    const after = (await catalog()).rows;
    assert.equal(after.length, 25);
    const corrected = new Set(["PROC001", "PROC003", "PROC004"]);
    for (let i = 0; i < after.length; i++) {
      const { details: beforeDetails, ...beforeIdentity } = original[i];
      const { details: afterDetails, ...afterIdentity } = after[i];
      assert.deepEqual(afterIdentity, beforeIdentity);
      if (!corrected.has(after[i].id as string))
        assert.deepEqual(afterDetails, beforeDetails);
      else {
        const details = afterDetails as Record<string, unknown>;
        assert.equal(details.verification, "official-web");
        assert.ok((details.steps as string[]).length);
      }
    }
    assert.equal(
      (after.find((r) => r.id === "PROC001")!.details as Record<string, unknown>)
        .localMetadata,
      "retain",
    );
    await db.exec(correction);
    assert.deepEqual((await catalog()).rows, after);
    assert.deepEqual(await privateData(), personal);
    await db.exec("set role authenticated");
    await assert.rejects(db.exec(correction), /permission denied/);
    await db.exec("rollback; reset role");
    const rls = await db.query<{ relrowsecurity: boolean }>(
      "select relrowsecurity from pg_class where relname in ('campus_content','favorites','personal_notes')",
    );
    assert.equal(rls.rows.length, 3);
    assert.ok(rls.rows.every((row) => row.relrowsecurity));

    // Reset only isolated data, then introduce a late-row conflict. PROC001
    // must roll back too, rather than leave a partly corrected catalog.
    for (const row of original)
      await db.query("update campus_content set details=$1 where id=$2", [
        JSON.stringify(row.details),
        row.id,
      ]);
    await db.exec(`update campus_content set details=jsonb_set(details,'{office}','"Synthetic concurrent correction"') where id='PROC004'`);
    const beforeConflict = (await catalog()).rows;
    await assert.rejects(db.exec(correction), /changed since review/);
    await db.exec("rollback");
    assert.deepEqual((await catalog()).rows, beforeConflict);
    assert.deepEqual(await privateData(), personal);
  } finally {
    await db.close();
  }
});

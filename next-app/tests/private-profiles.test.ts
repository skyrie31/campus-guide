import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { PGlite } from "@electric-sql/pglite";
import {
  avatarType,
  maxAvatarBytes,
  ownAvatar,
  validateNames,
} from "../src/lib/profile";
const a = "00000000-0000-0000-0000-000000000001",
  b = "00000000-0000-0000-0000-000000000002";
const file = "10000000-0000-4000-8000-000000000001.png";
test("private profile and storage policies withstand cross-owner/anonymous access and broad legacy storage grants", async () => {
  const db = new PGlite();
  try {
    await db.exec(`create role anon;create role authenticated;create schema auth;create schema storage;
    create table auth.users(id uuid primary key);insert into auth.users values('${a}'),('${b}');
    create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
    create table storage.buckets(id text primary key,name text unique,public boolean,file_size_limit bigint,allowed_mime_types text[]);
    create table storage.objects(id uuid primary key default gen_random_uuid(),bucket_id text references storage.buckets(id),name text,owner_id text,metadata jsonb);
    create function storage.foldername(text) returns text[] language sql immutable as $$select (string_to_array($1,'/'))[1:array_length(string_to_array($1,'/'),1)-1]$$;
    alter table storage.objects enable row level security;
    grant usage on schema public,auth,storage to authenticated,anon;grant select,insert,update,delete on storage.objects to authenticated,anon;
    create policy existing_broad_policy on storage.objects for all to authenticated,anon using(true) with check(true);
    insert into storage.buckets values('other','other',false,null,null);`);
    await db.exec(
      await readFile(
        new URL(
          "../../supabase/migrations/202612050003_private_profiles.sql",
          import.meta.url,
        ),
        "utf8",
      ),
    );
    const role = async (id: string) =>
      db.exec(
        `reset role;set request.jwt.claim.sub='${id}';set role authenticated;`,
      );
    await role(a);
    await db.query(
      "insert into profiles(user_id,full_name,display_name,avatar_path) values($1,$2,$3,$4)",
      [a, "Student A", "A", `${a}/${file}`],
    );
    await db.query(
      "insert into storage.objects(bucket_id,name,owner_id) values($1,$2,$3)",
      ["campus-profile-avatars", `${a}/${file}`, a],
    );
    await assert.rejects(
      db.query("insert into profiles(user_id) values($1)", [b]),
      /row-level security/,
    );
    await assert.rejects(
      db.query("update profiles set avatar_path=$1 where user_id=$2", [
        `${b}/${file}`,
        a,
      ]),
      /check constraint/,
    );
    await assert.rejects(
      db.query("update profiles set user_id=$1 where user_id=$2", [b, a]),
      /permission denied/,
    );
    await assert.rejects(
      db.query("update profiles set created_at=now() where user_id=$1", [a]),
      /permission denied/,
    );
    await assert.rejects(
      db.query("delete from profiles where user_id=$1", [a]),
      /permission denied/,
    );
    await assert.rejects(
      db.query(
        "insert into storage.objects(bucket_id,name,owner_id) values($1,$2,$3)",
        ["campus-profile-avatars", `${b}/${file}`, a],
      ),
      /row-level security/,
    );
    await role(b);
    assert.equal((await db.query("select * from profiles")).rows.length, 0);
    assert.equal(
      (await db.query("select * from storage.objects")).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "update profiles set full_name=$1 where user_id=$2 returning *",
          ["Forged", a],
        )
      ).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "delete from storage.objects where owner_id=$1 returning *",
          [a],
        )
      ).rows.length,
      0,
    );
    await role(a);
    assert.equal((await db.query("select * from profiles")).rows.length, 1);
    assert.equal(
      (await db.query("update storage.objects set name=name returning *")).rows
        .length,
      0,
      "Avatars immutable even with legacy UPDATE policy",
    );
    const before = (
      await db.query<{ updated_at: Date }>("select updated_at from profiles")
    ).rows[0].updated_at;
    await db.query("update profiles set display_name=$1 where user_id=$2", [
      "Updated A",
      a,
    ]);
    const after = (
      await db.query<{ updated_at: Date }>("select updated_at from profiles")
    ).rows[0].updated_at;
    assert(after > before);
    assert.equal(
      (
        await db.query(
          "update profiles set display_name=$1 where user_id=$2 and updated_at=$3 returning *",
          ["Stale", a, before],
        )
      ).rows.length,
      0,
    );
    assert.equal(
      (
        await db.query(
          "delete from storage.objects where owner_id=$1 returning *",
          [a],
        )
      ).rows.length,
      1,
    );
    await db.exec("reset role;set role anon;");
    await assert.rejects(
      db.query("select * from profiles"),
      /permission denied/,
    );
    assert.equal(
      (await db.query("select * from storage.objects")).rows.length,
      0,
    );
    await db.exec("reset role");
    const bucket = (
      await db.query<{
        public: boolean;
        file_size_limit: number;
        allowed_mime_types: string[];
      }>("select * from storage.buckets where id=$1", [
        "campus-profile-avatars",
      ])
    ).rows[0];
    assert.equal(bucket.public, false);
    assert.equal(Number(bucket.file_size_limit), maxAvatarBytes);
    assert.deepEqual(bucket.allowed_mime_types, [
      "image/jpeg",
      "image/png",
      "image/webp",
    ]);
  } finally {
    await db.close();
  }
});
test("profile names and avatar signature/size/path validation reject invalid private uploads", () => {
  assert.throws(() => validateNames("", "Valid"));
  assert.throws(() => validateNames("x".repeat(101), ""));
  assert.throws(() => validateNames("A\u0000B", ""));
  assert.throws(() => avatarType(new Uint8Array(maxAvatarBytes + 1)));
  assert.throws(() =>
    avatarType(new TextEncoder().encode("<svg onload=evil>")),
  );
  assert.equal(
    avatarType(new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10])).mime,
    "image/png",
  );
  assert.throws(() => ownAvatar(a, `${b}/${file}`));
  assert.throws(() => ownAvatar(a, `${a}/../other.png`));
});

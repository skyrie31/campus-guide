"""Export reviewed shared JSON into additive SQL. Never connects to Supabase."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def literal(value):
    text = json.dumps(value, ensure_ascii=False, separators=(",", ":"))
    assert "$campusguide$" not in text
    return "$campusguide$" + text + "$campusguide$::jsonb"


def export():
    knowledge = json.loads((ROOT / "shared/campus-knowledge.json").read_text(encoding="utf-8"))
    graph = json.loads((ROOT / "shared/campus-navigation.json").read_text(encoding="utf-8"))
    original = json.loads((ROOT / "next-app/src/data/catalog.json").read_text(encoding="utf-8"))
    rows = knowledge["records"]
    assert len({row["id"] for row in rows}) == len(rows)
    assert not ({row["id"] for row in rows} & {row["id"] for row in original})
    known = {row["id"]: row for row in original + rows}
    for row in rows:
        if row.get("location_id"):
            assert known[row["location_id"]]["kind"] == "location"
        for key, kind in [("relatedLocationId", "location"), ("relatedProcedureId", "procedure"), ("relatedInformationId", "information")]:
            target = row["details"].get(key)
            if target:
                assert known[target]["kind"] == kind
    data = literal(rows)
    sql = f"""-- PREPARED ONLY: explicit hosted approval required. Source: shared/campus-knowledge.json.
-- Preserves all original 25 records. Inserts only; conflicts with different content abort.
begin;
do $review$
begin
  if exists (
    select 1 from jsonb_to_recordset({data}) as proposed(id text,kind text,title text,category text,body text,details jsonb,location_id text)
    join public.campus_content existing using (id)
    where (existing.kind,existing.title,existing.category,existing.body,existing.details,existing.location_id)
      is distinct from (proposed.kind,proposed.title,proposed.category,proposed.body,proposed.details,proposed.location_id)
  ) then raise exception 'A proposed campus ID already has different content. Review; no overwrite performed.'; end if;
end;
$review$;
insert into public.campus_content(id,kind,title,category,body,details,location_id)
select id,kind,title,category,body,details,location_id
from jsonb_to_recordset({data}) as proposed(id text,kind text,title text,category text,body text,details jsonb,location_id text)
on conflict (id) do nothing;
commit;
"""
    (ROOT / "supabase/migrations/202612050001_reviewed_campus_additions.sql").write_text(sql, encoding="utf-8")
    node_rows = [{**node, "map_id": graph["id"], "map_sha": graph["map"]["sha256"]} for node in graph["nodes"]]
    edge_rows = [{"id": e["id"], "map_id": graph["id"], "from_id": e["from"], "to_id": e["to"], "enabled": e["enabled"], "status": e["status"], "bidirectional": e["bidirectional"], "restriction": e["restriction"]} for e in graph["edges"]]
    links = [{"content_id": id, "map_id": graph["id"], "node_id": graph["destinations"].get(id), "position_x": pos["x"], "position_y": pos["y"]} for id, pos in graph["markers"].items()]
    sql = """-- PREPARED ONLY: explicit hosted approval required after campus additions.
-- One shared graph; ordinary students can read but cannot edit official paths.
begin;
create table public.campus_nav_nodes (
  id text primary key,
  map_id text not null,
  map_sha text not null check (length(map_sha)=64),
  x numeric not null check (x between 0 and 1),
  y numeric not null check (y between 0 and 1),
  landmark text not null check (length(trim(landmark)) between 1 and 200),
  enabled boolean not null default true
);
create table public.campus_nav_edges (
  id text primary key,
  map_id text not null,
  from_id text not null references public.campus_nav_nodes(id) on delete restrict,
  to_id text not null references public.campus_nav_nodes(id) on delete restrict,
  enabled boolean not null default true,
  status text not null check (status in ('map-reviewed','walkthrough-confirmed','closed','unverified')),
  bidirectional boolean not null default true,
  restriction text,
  check (from_id <> to_id),
  unique (from_id,to_id)
);
create table public.campus_location_navigation (
  content_id text primary key references public.campus_content(id) on delete restrict,
  map_id text not null,
  node_id text references public.campus_nav_nodes(id) on delete restrict,
  position_x numeric not null check (position_x between 0 and 1),
  position_y numeric not null check (position_y between 0 and 1)
);
create index campus_nav_edges_from on public.campus_nav_edges(from_id);
create index campus_nav_edges_to on public.campus_nav_edges(to_id);
create index campus_navigation_location_node on public.campus_location_navigation(node_id);
alter table public.campus_nav_nodes enable row level security;
alter table public.campus_nav_edges enable row level security;
alter table public.campus_location_navigation enable row level security;
revoke all on public.campus_nav_nodes, public.campus_nav_edges, public.campus_location_navigation from anon, authenticated;
grant select on public.campus_nav_nodes, public.campus_nav_edges, public.campus_location_navigation to anon, authenticated;
create policy navigation_nodes_public_read on public.campus_nav_nodes for select to anon, authenticated using (true);
create policy navigation_edges_public_read on public.campus_nav_edges for select to anon, authenticated using (true);
create policy location_navigation_public_read on public.campus_location_navigation for select to anon, authenticated using (true);
"""
    sql += f"insert into public.campus_nav_nodes select * from jsonb_to_recordset({literal(node_rows)}) as n(id text,x numeric,y numeric,landmark text,enabled boolean,map_id text,map_sha text);\n".replace("insert into public.campus_nav_nodes select", "insert into public.campus_nav_nodes(id,x,y,landmark,enabled,map_id,map_sha) select")
    sql += f"insert into public.campus_nav_edges(id,map_id,from_id,to_id,enabled,status,bidirectional,restriction) select * from jsonb_to_recordset({literal(edge_rows)}) as e(id text,map_id text,from_id text,to_id text,enabled boolean,status text,bidirectional boolean,restriction text);\n"
    sql += f"insert into public.campus_location_navigation(content_id,map_id,node_id,position_x,position_y) select * from jsonb_to_recordset({literal(links)}) as l(content_id text,map_id text,node_id text,position_x numeric,position_y numeric);\ncommit;\n"
    (ROOT / "supabase/migrations/202612050002_campus_navigation.sql").write_text(sql, encoding="utf-8")
    print(f"Prepared {len(rows)} additive records, {len(node_rows)} nodes, {len(edge_rows)} edges, {len(links)} location references. No database contacted.")


if __name__ == "__main__":
    export()

-- Review and run on a dedicated test project first. No production execution performed.
begin;
create table public.campus_content (
  id text primary key,
  kind text not null check (kind in ('location','procedure','faq','information')),
  title text not null check (length(trim(title)) between 1 and 200),
  category text not null,
  body text not null,
  details jsonb not null default '{}'::jsonb check (jsonb_typeof(details) = 'object'),
  location_id text references public.campus_content(id) on delete restrict,
  created_at timestamptz not null default now()
);
create table public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  content_id text not null references public.campus_content(id) on delete restrict,
  created_at timestamptz not null default now(),
  primary key (user_id, content_id)
);
create table public.personal_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  content_id text not null,
  body text not null check (length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (user_id, content_id) references public.favorites(user_id, content_id) on delete cascade
);
create index personal_notes_owner_content on public.personal_notes(user_id, content_id);
create index campus_content_location on public.campus_content(location_id);

create function public.validate_campus_reference() returns trigger
language plpgsql set search_path = '' as $$
begin
  if TG_TABLE_NAME = 'favorites' then
    if not exists(select 1 from public.campus_content where id = NEW.content_id and kind in ('location','procedure')) then
      raise exception 'Only locations and procedures can be saved';
    end if;
  elsif NEW.location_id is not null then
    if NEW.kind <> 'procedure' or not exists(select 1 from public.campus_content where id = NEW.location_id and kind = 'location') then
      raise exception 'Procedures must reference a campus location';
    end if;
  end if;
  return NEW;
end;
$$;
create trigger validate_favorite before insert or update on public.favorites
for each row execute function public.validate_campus_reference();
create trigger validate_procedure before insert or update on public.campus_content
for each row execute function public.validate_campus_reference();

create function public.touch_personal_note() returns trigger
language plpgsql set search_path = '' as $$
begin
  NEW.updated_at = now();
  return NEW;
end;
$$;
create trigger personal_note_updated before update on public.personal_notes
for each row execute function public.touch_personal_note();

alter table public.campus_content enable row level security;
alter table public.favorites enable row level security;
alter table public.personal_notes enable row level security;
revoke all on public.campus_content, public.favorites, public.personal_notes from anon, authenticated;
grant select on public.campus_content to anon, authenticated;
grant select, insert, delete on public.favorites to authenticated;
grant select, insert, update, delete on public.personal_notes to authenticated;
create policy content_public_read on public.campus_content for select to anon, authenticated using (true);
create policy favorites_read_own on public.favorites for select to authenticated using ((select auth.uid()) = user_id);
create policy favorites_create_own on public.favorites for insert to authenticated with check ((select auth.uid()) = user_id);
create policy favorites_delete_own on public.favorites for delete to authenticated using ((select auth.uid()) = user_id);
create policy notes_read_own on public.personal_notes for select to authenticated using ((select auth.uid()) = user_id);
create policy notes_create_own on public.personal_notes for insert to authenticated with check ((select auth.uid()) = user_id);
create policy notes_update_own on public.personal_notes for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy notes_delete_own on public.personal_notes for delete to authenticated using ((select auth.uid()) = user_id);
commit;

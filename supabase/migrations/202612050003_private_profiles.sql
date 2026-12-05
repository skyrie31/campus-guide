-- PREPARED ONLY. Approval and 04_profile_preflight.sql review required.
-- Adds a private profile store and private avatar bucket. No existing data changed.
begin;
do $$ begin
  if to_regclass('public.profiles') is not null then
    raise exception 'profiles already exists: review and reuse its schema; do not overwrite';
  end if;
  if exists(select 1 from storage.buckets where id='campus-profile-avatars' or name='campus-profile-avatars') then
    raise exception 'Avatar bucket already exists: review and reuse; do not overwrite';
  end if;
  if not (select relrowsecurity from pg_class where oid='storage.objects'::regclass) then
    raise exception 'Storage RLS must already be enabled';
  end if;
end $$;
create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '' check (full_name=btrim(full_name) and length(full_name)<=100),
  display_name text not null default '' check (display_name=btrim(display_name) and length(display_name)<=100),
  avatar_path text check (avatar_path is null or (split_part(avatar_path,'/',1)=user_id::text and avatar_path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp)$')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create function public.touch_private_profile() returns trigger
language plpgsql set search_path='' as $$ begin
  new.created_at=old.created_at;
  new.updated_at=clock_timestamp();
  return new;
end $$;
create trigger private_profile_updated before update on public.profiles
for each row execute function public.touch_private_profile();
alter table public.profiles enable row level security;
revoke all on public.profiles from anon,authenticated;
grant select on public.profiles to authenticated;
grant insert(user_id,full_name,display_name,avatar_path),update(full_name,display_name,avatar_path) on public.profiles to authenticated;
create policy profile_read_own on public.profiles for select to authenticated using ((select auth.uid())=user_id);
create policy profile_insert_own on public.profiles for insert to authenticated with check ((select auth.uid())=user_id);
create policy profile_update_own on public.profiles for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('campus-profile-avatars','campus-profile-avatars',false,2097152,array['image/jpeg','image/png','image/webp']);
-- Restrictive fences ensure pre-existing broad permissive policies cannot grant
-- access to another student's avatar. All other buckets retain their policies.
create policy avatar_authenticated_fence on storage.objects as restrictive for all to authenticated
using (bucket_id<>'campus-profile-avatars' or (owner_id=(select auth.uid())::text and (storage.foldername(name))[1]=(select auth.uid())::text))
with check (bucket_id<>'campus-profile-avatars' or (owner_id=(select auth.uid())::text and (storage.foldername(name))[1]=(select auth.uid())::text and name ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp)$'));
create policy avatar_anonymous_fence on storage.objects as restrictive for all to anon
using (bucket_id<>'campus-profile-avatars') with check (bucket_id<>'campus-profile-avatars');
create policy avatar_no_overwrite on storage.objects as restrictive for update to authenticated
using (bucket_id<>'campus-profile-avatars') with check (bucket_id<>'campus-profile-avatars');
create policy avatar_read_own on storage.objects for select to authenticated
using (bucket_id='campus-profile-avatars' and owner_id=(select auth.uid())::text and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy avatar_insert_own on storage.objects for insert to authenticated
with check (bucket_id='campus-profile-avatars' and owner_id=(select auth.uid())::text and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy avatar_delete_own on storage.objects for delete to authenticated
using (bucket_id='campus-profile-avatars' and owner_id=(select auth.uid())::text and (storage.foldername(name))[1]=(select auth.uid())::text);
commit;

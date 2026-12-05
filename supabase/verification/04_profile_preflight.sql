-- Read-only metadata only; no user rows, emails, tokens or object names.
select jsonb_build_object(
  'profiles_present', to_regclass('public.profiles') is not null,
  'profile_columns', (select coalesce(jsonb_agg(jsonb_build_object('name', column_name, 'type', data_type)), '[]'::jsonb) from information_schema.columns where table_schema='public' and table_name='profiles'),
  'profile_policies', (select coalesce(jsonb_agg(jsonb_build_object('name',policyname,'command',cmd,'roles',roles,'using',qual,'check',with_check)), '[]'::jsonb) from pg_policies where schemaname='public' and tablename='profiles'),
  'avatar_bucket', (select coalesce(jsonb_agg(jsonb_build_object('id',id,'private',not public,'max_bytes',file_size_limit,'mime_types',allowed_mime_types)), '[]'::jsonb) from storage.buckets where id='campus-profile-avatars' or name='campus-profile-avatars'),
  'storage_rls_enabled', (select relrowsecurity from pg_class where oid='storage.objects'::regclass),
  'storage_policies', (select coalesce(jsonb_agg(jsonb_build_object('name',policyname,'command',cmd,'roles',roles,'mode',permissive,'using',qual,'check',with_check)), '[]'::jsonb) from pg_policies where schemaname='storage' and tablename='objects')
) as profile_preflight;

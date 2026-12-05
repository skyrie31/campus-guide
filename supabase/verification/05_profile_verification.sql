-- Read-only configuration/counts only. No private rows or object paths returned.
select jsonb_build_object(
 'profile_count',(select count(*) from public.profiles),
 'profiles_rls',(select relrowsecurity from pg_class where oid='public.profiles'::regclass),
 'profile_columns',(select jsonb_agg(jsonb_build_object('name',column_name,'type',data_type,'nullable',is_nullable)) from information_schema.columns where table_schema='public' and table_name='profiles'),
 'profile_constraints',(select jsonb_agg(jsonb_build_object('name',conname,'type',contype,'definition',pg_get_constraintdef(oid))) from pg_constraint where conrelid='public.profiles'::regclass),
 'profile_policies',(select jsonb_agg(jsonb_build_object('name',policyname,'command',cmd,'roles',roles,'using',qual,'check',with_check)) from pg_policies where schemaname='public' and tablename='profiles'),
 'profile_triggers',(select jsonb_agg(pg_get_triggerdef(oid)) from pg_trigger where tgrelid='public.profiles'::regclass and not tgisinternal),
 'profile_table_grants',(select coalesce(jsonb_agg(jsonb_build_object('role',grantee,'privilege',privilege_type)),'[]'::jsonb) from information_schema.role_table_grants where table_schema='public' and table_name='profiles' and grantee in ('anon','authenticated')),
 'profile_column_grants',(select coalesce(jsonb_agg(jsonb_build_object('role',grantee,'column',column_name,'privilege',privilege_type)),'[]'::jsonb) from information_schema.role_column_grants where table_schema='public' and table_name='profiles' and grantee in ('anon','authenticated')),
 'avatar_bucket',(select jsonb_build_object('id',id,'private',not public,'max_bytes',file_size_limit,'mime_types',allowed_mime_types) from storage.buckets where id='campus-profile-avatars'),
 'avatar_objects',(select count(*) from storage.objects where bucket_id='campus-profile-avatars'),
 'storage_rls',(select relrowsecurity from pg_class where oid='storage.objects'::regclass),
 'avatar_policies',(select jsonb_agg(jsonb_build_object('name',policyname,'command',cmd,'mode',permissive,'roles',roles,'using',qual,'check',with_check)) from pg_policies where schemaname='storage' and tablename='objects' and policyname like 'avatar_%')
) as profile_verification;

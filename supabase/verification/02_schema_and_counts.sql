-- READ ONLY: run only after the reviewed migration and seed have succeeded.
-- Returns configuration/aggregate counts, never private notes or user records.
select jsonb_pretty(jsonb_build_object(
  'record_counts', jsonb_build_object(
    'campus_content', (select count(*) from public.campus_content),
    'favorites', (select count(*) from public.favorites),
    'personal_notes', (select count(*) from public.personal_notes)
  ),
  'content_kinds', (select jsonb_object_agg(kind, total) from
    (select kind, count(*) as total from public.campus_content group by kind) as counts),
  'rls', (select jsonb_agg(jsonb_build_object('table', c.relname, 'enabled', c.relrowsecurity))
    from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relname in ('campus_content', 'favorites', 'personal_notes')),
  'constraints', (select jsonb_agg(jsonb_build_object(
    'table', c.conrelid::regclass::text, 'name', c.conname,
    'type', c.contype, 'definition', pg_get_constraintdef(c.oid)))
    from pg_constraint c where c.conrelid in
      ('public.campus_content'::regclass, 'public.favorites'::regclass, 'public.personal_notes'::regclass)),
  'indexes', (select jsonb_agg(jsonb_build_object('table', tablename, 'name', indexname, 'definition', indexdef))
    from pg_indexes where schemaname = 'public' and tablename in ('campus_content', 'favorites', 'personal_notes')),
  'policies', (select jsonb_agg(jsonb_build_object(
    'table', tablename, 'name', policyname, 'roles', roles,
    'command', cmd, 'using', qual, 'with_check', with_check))
    from pg_policies where schemaname = 'public' and tablename in ('campus_content', 'favorites', 'personal_notes')),
  'grants', (select jsonb_agg(jsonb_build_object('role', grantee, 'table', table_name, 'privilege', privilege_type))
    from information_schema.role_table_grants
    where table_schema = 'public' and table_name in ('campus_content', 'favorites', 'personal_notes')
      and grantee in ('anon', 'authenticated')),
  'effective_privileges', (select jsonb_agg(jsonb_build_object(
    'role', roles.name, 'table', tables.name,
    'select', has_table_privilege(roles.name, 'public.' || tables.name, 'SELECT'),
    'insert', has_table_privilege(roles.name, 'public.' || tables.name, 'INSERT'),
    'update', has_table_privilege(roles.name, 'public.' || tables.name, 'UPDATE'),
    'delete', has_table_privilege(roles.name, 'public.' || tables.name, 'DELETE')))
    from (values ('anon'), ('authenticated')) as roles(name)
    cross join (values ('campus_content'), ('favorites'), ('personal_notes')) as tables(name)),
  'triggers', (select jsonb_agg(jsonb_build_object(
    'table', t.tgrelid::regclass::text, 'name', t.tgname,
    'enabled', t.tgenabled, 'definition', pg_get_triggerdef(t.oid)))
    from pg_trigger t where not t.tgisinternal and t.tgrelid in
      ('public.campus_content'::regclass, 'public.favorites'::regclass, 'public.personal_notes'::regclass)),
  'functions', (select jsonb_agg(jsonb_build_object('name', p.proname,
    'security_definer', p.prosecdef, 'configuration', p.proconfig))
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname in ('validate_campus_reference', 'touch_personal_note'))
)) as configuration_report;

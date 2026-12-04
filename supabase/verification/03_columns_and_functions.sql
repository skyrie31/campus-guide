-- READ ONLY: column definitions and trigger-function source omitted by report 02.
-- No user rows, passwords, tokens or environment values are returned.
select jsonb_pretty(jsonb_build_object(
  'postgres_version', current_setting('server_version'),
  'columns', (select jsonb_agg(jsonb_build_object(
    'table', c.relname, 'position', a.attnum, 'name', a.attname,
    'type', format_type(a.atttypid, a.atttypmod), 'not_null', a.attnotnull,
    'default', pg_get_expr(d.adbin, d.adrelid),
    'identity', a.attidentity, 'generated', a.attgenerated
  ) order by c.relname, a.attnum)
    from pg_attribute a join pg_class c on c.oid = a.attrelid
    join pg_namespace n on n.oid = c.relnamespace
    left join pg_attrdef d on d.adrelid = a.attrelid and d.adnum = a.attnum
    where n.nspname = 'public'
      and c.relname in ('campus_content', 'favorites', 'personal_notes')
      and a.attnum > 0 and not a.attisdropped),
  'functions', (select jsonb_agg(jsonb_build_object(
    'name', p.proname, 'arguments', pg_get_function_identity_arguments(p.oid),
    'result', pg_get_function_result(p.oid), 'language', l.lanname,
    'security_definer', p.prosecdef, 'configuration', p.proconfig,
    'definition', pg_get_functiondef(p.oid)
  ) order by p.proname)
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    join pg_language l on l.oid = p.prolang
    where n.nspname = 'public'
      and p.proname in ('validate_campus_reference', 'touch_personal_note')),
  'client_roles', (select jsonb_agg(jsonb_build_object(
    'name', rolname, 'superuser', rolsuper, 'bypass_rls', rolbypassrls
  ) order by rolname) from pg_roles where rolname in ('anon', 'authenticated')),
  'constraint_validation', (select jsonb_agg(jsonb_build_object(
    'table', c.conrelid::regclass::text, 'name', c.conname, 'validated', c.convalidated
  ) order by c.conrelid::regclass::text, c.conname)
    from pg_constraint c where c.conrelid in
      ('public.campus_content'::regclass, 'public.favorites'::regclass, 'public.personal_notes'::regclass)
      and c.contype in ('p', 'f', 'c'))
)) as definition_report;

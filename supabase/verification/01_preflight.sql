-- READ ONLY: run in the selected CampusGuide project's SQL Editor.
-- Expected for a new, unconfigured project: all five rows have present = false.
-- If anything is already present, inspect it before applying the migration.
select 'table' as object_type, name as object_name,
       to_regclass('public.' || name) is not null as present
from (values ('campus_content'), ('favorites'), ('personal_notes')) as tables(name)
union all
select 'function', name,
       to_regprocedure('public.' || name || '()') is not null
from (values ('validate_campus_reference'), ('touch_personal_note')) as functions(name)
order by object_type, object_name;

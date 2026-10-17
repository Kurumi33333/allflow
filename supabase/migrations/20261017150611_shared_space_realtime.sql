-- Enable Supabase Realtime (postgres_changes) for shared-space tables.
-- The client treats events only as a signal to run its normal sync pull.
-- No extra policy is needed: Realtime postgres_changes enforces the existing
-- SELECT RLS policies on each table, so members only receive events for rows
-- they can already read.

do $$
declare
  t text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    create publication supabase_realtime;
  end if;

  foreach t in array array[
    'spaces',
    'space_members',
    'shared_tasks',
    'shared_task_receipts',
    'shared_task_update_events'
  ]
  loop
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end
$$;

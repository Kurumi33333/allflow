-- Trigger: auto-create shared_task_update_events on shared_tasks update
create or replace function public.handle_shared_task_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  changed jsonb := '{}';
  old_val text;
  new_val text;
  field text;
  field_list text[] := array['title','due_at','is_important','note','source_text','source_visible'];
begin
  foreach field in array field_list loop
    execute format('SELECT $1.%I::text, $2.%I::text', field, field)
      into old_val, new_val
      using OLD, NEW;
    if old_val is distinct from new_val then
      changed := changed || jsonb_build_object(field, jsonb_build_object('old', old_val, 'new', new_val));
    end if;
  end loop;

  if changed <> '{}'::jsonb then
    insert into public.shared_task_update_events
      (shared_task_id, updated_by, changed_fields, old_snapshot, new_snapshot)
    values (
      NEW.id,
      auth.uid(),
      changed,
      to_jsonb(OLD),
      to_jsonb(NEW)
    );
    NEW.updated_by := auth.uid();
    NEW.updated_at := now();
  end if;

  return NEW;
end;
$$;

drop trigger if exists on_shared_task_updated on public.shared_tasks;
create trigger on_shared_task_updated
before update on public.shared_tasks
for each row execute function public.handle_shared_task_update();

-- Helper: check if user is space admin
create or replace function public.is_space_admin(p_space_id uuid, p_user_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.space_members
    where space_id = p_space_id
      and user_id = p_user_id
      and role in ('owner', 'admin')
  );
$$;

-- Helper: check if user is shared task creator
create or replace function public.is_shared_task_owner(p_task_id uuid, p_user_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.shared_tasks
    where id = p_task_id
      and created_by = p_user_id
  );
$$;

-- Auto-update updated_at on tasks
create or replace function public.update_updated_at()
returns trigger
language plpgsql
as $$
begin
  NEW.updated_at = now();
  return NEW;
end;
$$;

drop trigger if exists set_updated_at on public.tasks;
create trigger set_updated_at
before update on public.tasks
for each row execute function public.update_updated_at();

drop trigger if exists set_courses_updated_at on public.courses;
create trigger set_courses_updated_at
before update on public.courses
for each row execute function public.update_updated_at();

drop trigger if exists set_spaces_updated_at on public.spaces;
create trigger set_spaces_updated_at
before update on public.spaces
for each row execute function public.update_updated_at();

alter table public.shared_tasks
  add column if not exists assignee_id uuid references auth.users(id) on delete set null,
  add column if not exists status text not null default 'open';

alter table public.shared_tasks
  drop constraint if exists shared_tasks_status_check;

alter table public.shared_tasks
  add constraint shared_tasks_status_check
  check (status in ('open', 'in_progress', 'completed'));

create index if not exists idx_shared_tasks_space_status_due
  on public.shared_tasks(space_id, status, due_at)
  where deleted_at is null;

create or replace function public.validate_shared_task_assignee()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.assignee_id is not null and not exists (
    select 1
    from public.space_members sm
    where sm.space_id = new.space_id
      and sm.user_id = new.assignee_id
      and sm.status = 'active'
  ) then
    raise exception 'Assignee must be an active member of the task space';
  end if;

  return new;
end;
$$;

drop trigger if exists validate_shared_task_assignee
  on public.shared_tasks;
create trigger validate_shared_task_assignee
before insert or update of assignee_id, space_id on public.shared_tasks
for each row execute function public.validate_shared_task_assignee();

create or replace function public.guard_shared_task_self_service_update()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  actor_id uuid := auth.uid();
begin
  if actor_id is null or public.can_manage_shared_task(old.id, actor_id) then
    return new;
  end if;

  if not public.is_active_space_member(old.space_id, actor_id) then
    raise exception 'Only active space members may update assigned tasks';
  end if;

  if old.assignee_id is null and new.assignee_id = actor_id then
    if new.status not in ('in_progress', 'completed') then
      raise exception 'A claimed task must be in progress or completed';
    end if;
  elsif old.assignee_id = actor_id then
    if new.assignee_id is distinct from old.assignee_id
      or new.status not in ('in_progress', 'completed') then
      raise exception 'Assignees may only update their task progress';
    end if;
  else
    raise exception 'Only a space member may claim an unassigned task';
  end if;

  if row(
      new.space_id,
      new.title,
      new.due_at,
      new.is_important,
      new.note,
      new.source_text,
      new.source_visible,
      new.created_by,
      new.created_at,
      new.deleted_at
    ) is distinct from row(
      old.space_id,
      old.title,
      old.due_at,
      old.is_important,
      old.note,
      old.source_text,
      old.source_visible,
      old.created_by,
      old.created_at,
      old.deleted_at
    ) then
    raise exception 'Claiming a task cannot change its content';
  end if;

  return new;
end;
$$;

drop trigger if exists guard_shared_task_self_service_update
  on public.shared_tasks;
create trigger guard_shared_task_self_service_update
before update on public.shared_tasks
for each row execute function public.guard_shared_task_self_service_update();

drop policy if exists "SharedTasks update by creator or admin"
  on public.shared_tasks;
create policy "SharedTasks update by creator or admin"
on public.shared_tasks for update
using (
  public.can_manage_shared_task(id, auth.uid())
  or (
    assignee_id = auth.uid()
    and public.is_active_space_member(space_id, auth.uid())
  )
  or (
    assignee_id is null
    and status = 'open'
    and public.is_active_space_member(space_id, auth.uid())
  )
)
with check (
  public.can_manage_shared_task(id, auth.uid())
  or (
    assignee_id = auth.uid()
    and public.is_active_space_member(space_id, auth.uid())
  )
);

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
  field_list text[] := array[
    'title',
    'due_at',
    'is_important',
    'note',
    'source_text',
    'source_visible',
    'assignee_id',
    'status'
  ];
begin
  foreach field in array field_list loop
    execute format('SELECT $1.%I::text, $2.%I::text', field, field)
      into old_val, new_val
      using OLD, NEW;
    if old_val is distinct from new_val then
      changed := changed || jsonb_build_object(
        field,
        jsonb_build_object('old', old_val, 'new', new_val)
      );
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

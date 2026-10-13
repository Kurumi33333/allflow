create or replace function public.validate_shared_task_assignee()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  should_validate boolean := true;
begin
  if tg_op = 'UPDATE' then
    should_validate :=
      new.assignee_id is distinct from old.assignee_id
      or new.space_id is distinct from old.space_id;
  end if;

  if should_validate and new.assignee_id is not null and not exists (
    select 1
    from public.space_members sm
    where sm.space_id = new.space_id
      and sm.user_id = new.assignee_id
      and sm.status = 'active'
  ) and not exists (
    select 1
    from public.spaces s
    where s.id = new.space_id
      and s.owner_id = new.assignee_id
      and s.deleted_at is null
  ) then
    raise exception 'Assignee must be an active member of the task space';
  end if;

  return new;
end;
$$;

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
      new.id,
      new.space_id,
      new.title,
      new.due_at,
      new.is_important,
      new.note,
      new.source_text,
      new.source_visible,
      new.created_by,
      new.created_by_display_name,
      new.created_at,
      new.deleted_at
    ) is distinct from row(
      old.id,
      old.space_id,
      old.title,
      old.due_at,
      old.is_important,
      old.note,
      old.source_text,
      old.source_visible,
      old.created_by,
      old.created_by_display_name,
      old.created_at,
      old.deleted_at
    ) then
    raise exception 'Claiming a task cannot change its content';
  end if;

  return new;
end;
$$;

drop policy if exists "SharedTasks update by creator or admin"
  on public.shared_tasks;
create policy "SharedTasks update by creator or admin"
on public.shared_tasks for update
using (
  public.can_manage_shared_task(id, (select auth.uid()))
  or (
    assignee_id = (select auth.uid())
    and public.is_active_space_member(space_id, (select auth.uid()))
  )
  or (
    assignee_id is null
    and status = 'open'
    and public.is_active_space_member(space_id, (select auth.uid()))
  )
)
with check (
  public.can_manage_shared_task(id, (select auth.uid()))
  or (
    assignee_id = (select auth.uid())
    and public.is_active_space_member(space_id, (select auth.uid()))
  )
);

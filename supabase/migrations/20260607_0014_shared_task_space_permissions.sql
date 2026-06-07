-- Collaboration task permissions:
-- - class spaces: owner/admin can publish; owner/admin/task creator can manage
-- - group spaces: any member can publish and manage
-- Also replaces recursive space_members policy checks with security definer helpers.

create or replace function public.is_space_member(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and exists (
    select 1
    from public.space_members sm
    where sm.space_id = p_space_id
      and sm.user_id = p_user_id
  );
$$;

create or replace function public.is_space_task_admin(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and exists (
    select 1
    from public.spaces s
    where s.id = p_space_id
      and s.deleted_at is null
      and (
        s.owner_id = p_user_id
        or exists (
          select 1
          from public.space_members sm
          where sm.space_id = p_space_id
            and sm.user_id = p_user_id
            and sm.role in ('owner', 'admin')
        )
      )
  );
$$;

create or replace function public.can_publish_shared_task(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and exists (
    select 1
    from public.spaces s
    where s.id = p_space_id
      and s.deleted_at is null
      and (
        (s.type = 'group' and public.is_space_member(p_space_id, p_user_id))
        or (s.type = 'class' and public.is_space_task_admin(p_space_id, p_user_id))
      )
  );
$$;

create or replace function public.can_manage_shared_task(
  p_shared_task_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and exists (
    select 1
    from public.shared_tasks st
    join public.spaces s on s.id = st.space_id
    where st.id = p_shared_task_id
      and st.deleted_at is null
      and s.deleted_at is null
      and (
        st.created_by = p_user_id
        or (s.type = 'group' and public.is_space_member(st.space_id, p_user_id))
        or (s.type = 'class' and public.is_space_task_admin(st.space_id, p_user_id))
      )
  );
$$;

drop policy if exists "Spaces select by members" on public.spaces;
create policy "Spaces select by members"
on public.spaces for select
using (
  deleted_at is null
  and (
    owner_id = auth.uid()
    or public.is_space_member(id, auth.uid())
  )
);

drop policy if exists "SpaceMembers select by space members" on public.space_members;
create policy "SpaceMembers select by space members"
on public.space_members for select
using (
  public.is_space_member(space_id, auth.uid())
  or exists (
    select 1
    from public.spaces s
    where s.id = space_members.space_id
      and s.owner_id = auth.uid()
  )
);

drop policy if exists "SharedTasks select by space members" on public.shared_tasks;
create policy "SharedTasks select by space members"
on public.shared_tasks for select
using (
  deleted_at is null
  and public.is_space_member(space_id, auth.uid())
);

drop policy if exists "SharedTasks insert by space members" on public.shared_tasks;
create policy "SharedTasks insert by space members"
on public.shared_tasks for insert
with check (
  created_by = auth.uid()
  and public.can_publish_shared_task(space_id, auth.uid())
);

drop policy if exists "SharedTasks update by creator or admin" on public.shared_tasks;
create policy "SharedTasks update by creator or admin"
on public.shared_tasks for update
using (public.can_manage_shared_task(id, auth.uid()))
with check (
  public.can_manage_shared_task(id, auth.uid())
  and (
    created_by = auth.uid()
    or public.can_publish_shared_task(space_id, auth.uid())
  )
);

drop policy if exists "Receipts insert by space members" on public.shared_task_receipts;
create policy "Receipts insert by space members"
on public.shared_task_receipts for insert
with check (
  user_id = auth.uid()
  and exists (
    select 1
    from public.shared_tasks st
    where st.id = shared_task_receipts.shared_task_id
      and public.is_space_member(st.space_id, auth.uid())
  )
);

drop policy if exists "Receipts update by owner" on public.shared_task_receipts;
create policy "Receipts update by owner"
on public.shared_task_receipts for update
using (auth.uid() = user_id)
with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.shared_tasks st
    where st.id = shared_task_receipts.shared_task_id
      and public.is_space_member(st.space_id, auth.uid())
  )
);

drop policy if exists "UpdateEvents select by space members" on public.shared_task_update_events;
create policy "UpdateEvents select by space members"
on public.shared_task_update_events for select
using (
  exists (
    select 1
    from public.shared_tasks st
    where st.id = shared_task_update_events.shared_task_id
      and public.is_space_member(st.space_id, auth.uid())
  )
);

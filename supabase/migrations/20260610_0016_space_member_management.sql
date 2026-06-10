alter table public.space_members
add column if not exists status text not null default 'active'
  check (status in ('pending', 'active', 'removed')),
add column if not exists display_name text,
add column if not exists avatar_url text,
add column if not exists updated_at timestamptz not null default now(),
add column if not exists approved_by uuid references auth.users(id),
add column if not exists approved_at timestamptz,
add column if not exists removed_by uuid references auth.users(id),
add column if not exists removed_at timestamptz;

create index if not exists idx_space_members_space_status
on public.space_members(space_id, status);

create index if not exists idx_space_members_updated_at
on public.space_members(updated_at);

create or replace function public.is_active_space_member(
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
      and sm.status = 'active'
  );
$$;

create or replace function public.is_space_owner(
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
            and sm.role = 'owner'
            and sm.status = 'active'
        )
      )
  );
$$;

create or replace function public.is_space_admin(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.is_space_owner(p_space_id, p_user_id)
    or exists (
      select 1
      from public.space_members sm
      where sm.space_id = p_space_id
        and sm.user_id = p_user_id
        and sm.role = 'admin'
        and sm.status = 'active'
    );
$$;

create or replace function public.can_manage_space_members(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.is_space_admin(p_space_id, p_user_id);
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
        (s.type = 'group' and public.is_active_space_member(p_space_id, p_user_id))
        or (s.type = 'class' and public.is_space_admin(p_space_id, p_user_id))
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
        public.is_space_admin(st.space_id, p_user_id)
        or (
          st.created_by = p_user_id
          and public.is_active_space_member(st.space_id, p_user_id)
        )
      )
  );
$$;

create or replace function public.transfer_space_ownership(
  p_space_id uuid,
  p_new_owner_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor uuid := auth.uid();
begin
  if not public.is_space_owner(p_space_id, v_actor) then
    raise exception 'only owner can transfer ownership';
  end if;

  if not public.is_active_space_member(p_space_id, p_new_owner_user_id) then
    raise exception 'new owner must be an active member';
  end if;

  update public.spaces
  set owner_id = p_new_owner_user_id,
      updated_at = now()
  where id = p_space_id;

  update public.space_members
  set role = 'admin',
      status = 'active',
      updated_at = now()
  where space_id = p_space_id
    and user_id = v_actor;

  update public.space_members
  set role = 'owner',
      status = 'active',
      approved_by = coalesce(approved_by, v_actor),
      approved_at = coalesce(approved_at, now()),
      updated_at = now()
  where space_id = p_space_id
    and user_id = p_new_owner_user_id;
end;
$$;

drop policy if exists "Spaces select by members" on public.spaces;
create policy "Spaces select by members"
on public.spaces for select
using (
  deleted_at is null
  and (
    owner_id = (select auth.uid())
    or public.is_active_space_member(id, (select auth.uid()))
    or exists (
      select 1
      from public.space_members sm
      where sm.space_id = spaces.id
        and sm.user_id = (select auth.uid())
        and sm.status = 'pending'
    )
  )
);

drop policy if exists "SpaceMembers select by space members" on public.space_members;
create policy "SpaceMembers select by space members"
on public.space_members for select
using (
  user_id = (select auth.uid())
  or public.is_active_space_member(space_id, (select auth.uid()))
  or public.is_space_admin(space_id, (select auth.uid()))
);

drop policy if exists "SpaceMembers insert by space owner" on public.space_members;
create policy "SpaceMembers insert pending request by self"
on public.space_members for insert
with check (
  user_id = (select auth.uid())
  and role = 'member'
  and status = 'pending'
);

drop policy if exists "SpaceMembers update by space managers" on public.space_members;
create policy "SpaceMembers update by space managers"
on public.space_members for update
using (public.can_manage_space_members(space_id, (select auth.uid())))
with check (public.can_manage_space_members(space_id, (select auth.uid())));

drop policy if exists "SharedTasks select by space members" on public.shared_tasks;
create policy "SharedTasks select by active space members"
on public.shared_tasks for select
using (
  deleted_at is null
  and public.is_active_space_member(space_id, (select auth.uid()))
);

drop policy if exists "SharedTasks insert by space members" on public.shared_tasks;
create policy "SharedTasks insert by permitted members"
on public.shared_tasks for insert
with check (
  created_by = (select auth.uid())
  and public.can_publish_shared_task(space_id, (select auth.uid()))
);

drop policy if exists "SharedTasks update by creator or admin" on public.shared_tasks;
create policy "SharedTasks update by creator or admin"
on public.shared_tasks for update
using (public.can_manage_shared_task(id, (select auth.uid())))
with check (public.can_manage_shared_task(id, (select auth.uid())));


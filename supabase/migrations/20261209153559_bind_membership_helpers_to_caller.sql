-- Public policy helpers keep their RPC signatures, search paths and existing ACLs.
-- A signed-in app user may only query their own membership; privileged server
-- calls keep their existing behavior. The role GUC reflects PostgreSQL SET ROLE,
-- not an application-supplied user attribute.

create or replace function public.can_manage_shared_task(
  p_shared_task_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and exists (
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
  ))
    else false
  end;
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
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (public.is_space_admin(p_space_id, p_user_id))
    else false
  end;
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
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and exists (
    select 1
    from public.spaces s
    where s.id = p_space_id
      and s.deleted_at is null
      and (
        (s.type = 'group' and public.is_active_space_member(p_space_id, p_user_id))
        or (s.type = 'class' and public.is_space_admin(p_space_id, p_user_id))
      )
  ))
    else false
  end;
$$;

create or replace function public.is_active_space_member(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and (
    exists (
      select 1
      from public.spaces s
      where s.id = p_space_id
        and s.owner_id = p_user_id
        and s.deleted_at is null
    )
    or exists (
      select 1
      from public.space_members sm
      where sm.space_id = p_space_id
        and sm.user_id = p_user_id
        and sm.status = 'active'
    )
  ))
    else false
  end;
$$;

create or replace function public.is_shared_task_owner(p_task_id uuid, p_user_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (exists (
    select 1 from public.shared_tasks
    where id = p_task_id
      and created_by = p_user_id
  ))
    else false
  end;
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
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (public.is_space_owner(p_space_id, p_user_id)
    or exists (
      select 1
      from public.space_members sm
      where sm.space_id = p_space_id
        and sm.user_id = p_user_id
        and sm.role = 'admin'
        and sm.status = 'active'
    ))
    else false
  end;
$$;

create or replace function public.is_space_member(
  p_space_id uuid,
  p_user_id uuid
) returns boolean
language sql
security definer
set search_path = public
as $$
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and exists (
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
        )
      )
  ))
    else false
  end;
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
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and exists (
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
  ))
    else false
  end;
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
  select case
    when p_user_id = (select auth.uid()) or current_setting('role', true) = 'service_role'
    then (p_user_id is not null and exists (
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
  ))
    else false
  end;
$$;

-- Only owners may transfer a space. Validate the chosen successor inside the
-- owner-only RPC; public callers cannot reuse this as a membership lookup.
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

  if not (
    exists (select 1 from public.spaces s where s.id = p_space_id
      and s.owner_id = p_new_owner_user_id and s.deleted_at is null)
    or exists (select 1 from public.space_members sm where sm.space_id = p_space_id
      and sm.user_id = p_new_owner_user_id and sm.status = 'active')
  ) then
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

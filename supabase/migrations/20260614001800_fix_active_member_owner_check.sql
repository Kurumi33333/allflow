-- Fix: is_active_space_member should also return true for spaces.owner_id
-- Without this, space owners without an explicit active member row are denied
-- by RLS policies that depend on this function (shared_tasks INSERT, etc.)

create or replace function public.is_active_space_member(
  p_space_id uuid,
  p_user_id uuid
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and (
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
  );
$$;

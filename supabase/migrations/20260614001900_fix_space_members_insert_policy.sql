-- Fix: space_members INSERT policy was too restrictive.
-- Only allowed role='member', status='pending' (join requests).
-- Space owners couldn't insert their own owner row when creating a space,
-- and admins couldn't add members directly.

drop policy if exists "SpaceMembers insert pending request by self" on public.space_members;
drop policy if exists "SpaceMembers insert by self" on public.space_members;
drop policy if exists "SpaceMembers insert by self or admin" on public.space_members;

create policy "SpaceMembers insert by self or admin"
on public.space_members for insert
with check (
  user_id = (select auth.uid())
  and (
    -- Self join request (pending member)
    (role = 'member' and status = 'pending')
    -- Owner creating their own owner row for a space they own
    or exists (
      select 1
      from public.spaces s
      where s.id = space_members.space_id
        and s.owner_id = (select auth.uid())
        and s.deleted_at is null
    )
  )
  -- Space admin adding any member
  or public.is_space_admin(space_members.space_id, (select auth.uid()))
);

drop policy if exists "SpaceMembers insert by self or admin"
on public.space_members;

-- Use the SECURITY DEFINER permission helper instead of querying spaces here.
-- The spaces SELECT policy checks space_members, so a direct spaces lookup in
-- this policy creates a recursive RLS path back to space_members.
create policy "SpaceMembers insert by self or admin"
on public.space_members for insert
with check (
  (
    user_id = (select auth.uid())
    and role = 'member'
    and status = 'pending'
  )
  or public.is_space_admin(space_id, (select auth.uid()))
);

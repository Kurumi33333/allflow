alter table public.space_members
add column if not exists pinned_at timestamptz;

create index if not exists idx_space_members_user_pinned
on public.space_members(user_id, pinned_at desc)
where pinned_at is not null and status = 'active';

create or replace function public.guard_space_member_self_preference_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor uuid := auth.uid();
begin
  if v_actor is null then
    return new;
  end if;

  if public.can_manage_space_members(old.space_id, v_actor) then
    return new;
  end if;

  if v_actor = old.user_id then
    if new.id is distinct from old.id
      or new.space_id is distinct from old.space_id
      or new.user_id is distinct from old.user_id
      or new.role is distinct from old.role
      or new.status is distinct from old.status
      or new.display_name is distinct from old.display_name
      or new.avatar_url is distinct from old.avatar_url
      or new.joined_at is distinct from old.joined_at
      or new.approved_by is distinct from old.approved_by
      or new.approved_at is distinct from old.approved_at
      or new.removed_by is distinct from old.removed_by
      or new.removed_at is distinct from old.removed_at then
      raise exception 'only pinned_at can be updated by the member';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_guard_space_member_self_preference_update
on public.space_members;
create trigger trg_guard_space_member_self_preference_update
before update on public.space_members
for each row
execute function public.guard_space_member_self_preference_update();

drop policy if exists "SpaceMembers update own preferences" on public.space_members;
create policy "SpaceMembers update own preferences"
on public.space_members for update
using (
  user_id = (select auth.uid())
  and public.is_active_space_member(space_id, (select auth.uid()))
)
with check (
  user_id = (select auth.uid())
  and public.is_active_space_member(space_id, (select auth.uid()))
);

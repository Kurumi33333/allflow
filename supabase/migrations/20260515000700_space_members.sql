create table if not exists public.space_members (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.spaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  joined_at timestamptz not null default now(),
  unique(space_id, user_id)
);

alter table public.space_members enable row level security;

drop policy if exists "SpaceMembers select by space members" on public.space_members;
create policy "SpaceMembers select by space members"
on public.space_members for select
using (
  exists (
    select 1 from public.space_members sm
    where sm.space_id = space_members.space_id
      and sm.user_id = auth.uid()
  )
);

drop policy if exists "SpaceMembers insert by space owner" on public.space_members;
create policy "SpaceMembers insert by space owner"
on public.space_members for insert
with check (
  exists (
    select 1 from public.spaces
    where spaces.id = space_members.space_id
      and spaces.owner_id = auth.uid()
  )
  or auth.uid() = user_id
);

drop policy if exists "SpaceMembers delete by self or owner" on public.space_members;
create policy "SpaceMembers delete by self or owner"
on public.space_members for delete
using (
  auth.uid() = user_id
  or exists (
    select 1 from public.spaces
    where spaces.id = space_members.space_id
      and spaces.owner_id = auth.uid()
  )
);

create index if not exists idx_space_members_space on public.space_members(space_id);
create index if not exists idx_space_members_user on public.space_members(user_id);

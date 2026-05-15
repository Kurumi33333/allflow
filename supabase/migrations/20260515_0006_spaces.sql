create table if not exists public.spaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null check (type in ('class','group')),
  owner_id uuid references auth.users(id) on delete set null,
  invite_code text unique,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.spaces enable row level security;

drop policy if exists "Spaces select by members" on public.spaces;
create policy "Spaces select by members"
on public.spaces for select
using (
  deleted_at is null and (
    owner_id = auth.uid()
    or exists (
      select 1 from public.space_members
      where space_members.space_id = spaces.id
        and space_members.user_id = auth.uid()
    )
  )
);

drop policy if exists "Spaces insert by owner" on public.spaces;
create policy "Spaces insert by owner"
on public.spaces for insert
with check (auth.uid() = owner_id);

drop policy if exists "Spaces update by owner" on public.spaces;
create policy "Spaces update by owner"
on public.spaces for update
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

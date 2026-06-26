create table if not exists public.shared_tasks (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.spaces(id) on delete cascade,
  title text not null,
  due_at timestamptz not null,
  is_important boolean not null default false,
  note text,
  source_text text,
  source_visible boolean not null default true,
  created_by uuid not null references auth.users(id),
  updated_by uuid references auth.users(id),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.shared_tasks enable row level security;

drop policy if exists "SharedTasks select by space members" on public.shared_tasks;
create policy "SharedTasks select by space members"
on public.shared_tasks for select
using (
  deleted_at is null
  and exists (
    select 1 from public.space_members
    where space_members.space_id = shared_tasks.space_id
      and space_members.user_id = auth.uid()
  )
);

drop policy if exists "SharedTasks insert by space members" on public.shared_tasks;
create policy "SharedTasks insert by space members"
on public.shared_tasks for insert
with check (
  exists (
    select 1 from public.space_members
    where space_members.space_id = shared_tasks.space_id
      and space_members.user_id = auth.uid()
  )
);

drop policy if exists "SharedTasks update by creator or admin" on public.shared_tasks;
create policy "SharedTasks update by creator or admin"
on public.shared_tasks for update
using (
  auth.uid() = created_by
  or exists (
    select 1 from public.space_members
    where space_members.space_id = shared_tasks.space_id
      and space_members.user_id = auth.uid()
      and space_members.role in ('owner', 'admin')
  )
)
with check (true);

create index if not exists idx_shared_tasks_space on public.shared_tasks(space_id) where deleted_at is null;

create table if not exists public.shared_task_update_events (
  id uuid primary key default gen_random_uuid(),
  shared_task_id uuid not null references public.shared_tasks(id) on delete cascade,
  updated_by uuid not null references auth.users(id),
  changed_fields jsonb not null default '{}',
  old_snapshot jsonb,
  new_snapshot jsonb,
  created_at timestamptz not null default now()
);

alter table public.shared_task_update_events enable row level security;

drop policy if exists "UpdateEvents select by space members" on public.shared_task_update_events;
create policy "UpdateEvents select by space members"
on public.shared_task_update_events for select
using (
  exists (
    select 1 from public.shared_tasks st
    join public.space_members sm on sm.space_id = st.space_id
    where st.id = shared_task_update_events.shared_task_id
      and sm.user_id = auth.uid()
  )
);

drop policy if exists "UpdateEvents insert by updater" on public.shared_task_update_events;
create policy "UpdateEvents insert by updater"
on public.shared_task_update_events for insert
with check (auth.uid() = updated_by);

create index if not exists idx_update_events_task on public.shared_task_update_events(shared_task_id);

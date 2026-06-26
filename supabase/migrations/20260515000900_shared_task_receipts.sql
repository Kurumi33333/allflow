create table if not exists public.shared_task_receipts (
  id uuid primary key default gen_random_uuid(),
  shared_task_id uuid not null references public.shared_tasks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','pulled','ignored')),
  personal_task_id uuid references public.tasks(id) on delete set null,
  pulled_at timestamptz,
  ignored_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.shared_task_receipts enable row level security;

drop policy if exists "Receipts select by owner" on public.shared_task_receipts;
create policy "Receipts select by owner"
on public.shared_task_receipts for select
using (auth.uid() = user_id);

drop policy if exists "Receipts insert by space members" on public.shared_task_receipts;
create policy "Receipts insert by space members"
on public.shared_task_receipts for insert
with check (
  exists (
    select 1 from public.shared_tasks st
    join public.space_members sm on sm.space_id = st.space_id
    where st.id = shared_task_receipts.shared_task_id
      and sm.user_id = auth.uid()
  )
);

drop policy if exists "Receipts update by owner" on public.shared_task_receipts;
create policy "Receipts update by owner"
on public.shared_task_receipts for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create index if not exists idx_receipts_user on public.shared_task_receipts(user_id);
create index if not exists idx_receipts_task on public.shared_task_receipts(shared_task_id);

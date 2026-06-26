create table if not exists public.task_sources (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_type text not null check (source_type in ('text','image','voice','share','manual')),
  raw_text text,
  source_summary text,
  save_raw_text boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.task_sources enable row level security;

drop policy if exists "Sources select by owner" on public.task_sources;
create policy "Sources select by owner"
on public.task_sources for select
using (auth.uid() = user_id);

drop policy if exists "Sources insert by owner" on public.task_sources;
create policy "Sources insert by owner"
on public.task_sources for insert
with check (auth.uid() = user_id);

create index if not exists idx_task_sources_user on public.task_sources(user_id);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  due_at timestamptz not null,
  course_id uuid references public.courses(id) on delete set null,
  source_id uuid references public.task_sources(id) on delete set null,
  shared_task_id uuid,
  space_id uuid,
  is_important boolean not null default false,
  note text,
  status text not null default 'pending' check (status in ('pending','completed','overdue')),
  completed_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.tasks enable row level security;

drop policy if exists "Tasks select by owner" on public.tasks;
create policy "Tasks select by owner"
on public.tasks for select
using (auth.uid() = user_id and deleted_at is null);

drop policy if exists "Tasks insert by owner" on public.tasks;
create policy "Tasks insert by owner"
on public.tasks for insert
with check (auth.uid() = user_id);

drop policy if exists "Tasks update by owner" on public.tasks;
create policy "Tasks update by owner"
on public.tasks for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create index if not exists idx_tasks_user on public.tasks(user_id) where deleted_at is null;
create index if not exists idx_tasks_due on public.tasks(user_id, due_at) where deleted_at is null;
create index if not exists idx_tasks_course on public.tasks(course_id) where deleted_at is null;

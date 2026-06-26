create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  color text not null default '#5D5FEF',
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.courses enable row level security;

drop policy if exists "Courses select by owner" on public.courses;
create policy "Courses select by owner"
on public.courses for select
using (auth.uid() = user_id and deleted_at is null);

drop policy if exists "Courses insert by owner" on public.courses;
create policy "Courses insert by owner"
on public.courses for insert
with check (auth.uid() = user_id);

drop policy if exists "Courses update by owner" on public.courses;
create policy "Courses update by owner"
on public.courses for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create index if not exists idx_courses_user on public.courses(user_id) where deleted_at is null;

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  remind_at timestamptz not null,
  reminder_type text not null check (reminder_type in ('day_before','two_hours_before','overdue','custom')),
  notification_id integer not null,
  is_scheduled boolean not null default false
);

alter table public.reminders enable row level security;

drop policy if exists "Reminders select by owner" on public.reminders;
create policy "Reminders select by owner"
on public.reminders for select
using (auth.uid() = user_id);

drop policy if exists "Reminders insert by owner" on public.reminders;
create policy "Reminders insert by owner"
on public.reminders for insert
with check (auth.uid() = user_id);

drop policy if exists "Reminders delete by owner" on public.reminders;
create policy "Reminders delete by owner"
on public.reminders for delete
using (auth.uid() = user_id);

create index if not exists idx_reminders_task on public.reminders(task_id);
create index if not exists idx_reminders_user on public.reminders(user_id);

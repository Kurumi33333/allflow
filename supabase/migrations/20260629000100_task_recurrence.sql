alter table public.tasks
add column if not exists recurrence_rule jsonb,
add column if not exists recurrence_source_task_id uuid references public.tasks(id) on delete set null;

create index if not exists idx_tasks_recurrence_source
on public.tasks(recurrence_source_task_id)
where recurrence_source_task_id is not null;

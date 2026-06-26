create index if not exists idx_tasks_updated_at
on public.tasks(updated_at);

create index if not exists idx_shared_tasks_updated_at
on public.shared_tasks(updated_at);

create index if not exists idx_spaces_updated_at
on public.spaces(updated_at);

create index if not exists idx_receipts_user_status_created
on public.shared_task_receipts(user_id, status, created_at desc);

create index if not exists idx_update_events_created_at
on public.shared_task_update_events(created_at);

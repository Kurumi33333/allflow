create index if not exists idx_shared_tasks_assignee_id
  on public.shared_tasks(assignee_id)
  where assignee_id is not null;

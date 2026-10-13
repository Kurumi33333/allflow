create index if not exists space_task_templates_updated_idx
  on public.space_task_templates(updated_at);

create index if not exists space_task_templates_created_by_idx
  on public.space_task_templates(created_by);

with pulled_tasks as (
  select distinct on (tasks.shared_task_id, tasks.user_id)
    tasks.shared_task_id,
    tasks.user_id,
    tasks.id as personal_task_id,
    coalesce(tasks.created_at, tasks.updated_at, now()) as pulled_at
  from public.tasks
  inner join public.shared_tasks
    on shared_tasks.id = tasks.shared_task_id
  where tasks.shared_task_id is not null
    and tasks.deleted_at is null
  order by
    tasks.shared_task_id,
    tasks.user_id,
    coalesce(tasks.created_at, tasks.updated_at, now()) desc,
    tasks.id
)
insert into public.shared_task_receipts (
  id,
  shared_task_id,
  user_id,
  status,
  personal_task_id,
  pulled_at
)
select
  gen_random_uuid(),
  pulled_tasks.shared_task_id,
  pulled_tasks.user_id,
  'pulled',
  pulled_tasks.personal_task_id,
  pulled_tasks.pulled_at
from pulled_tasks
on conflict (shared_task_id, user_id) do nothing;

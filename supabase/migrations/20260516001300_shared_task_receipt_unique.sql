with ranked_receipts as (
  select
    id,
    row_number() over (
      partition by shared_task_id, user_id
      order by
        greatest(
          coalesce(pulled_at, 'epoch'::timestamptz),
          coalesce(ignored_at, 'epoch'::timestamptz)
        ) desc,
        id
    ) as row_number
  from public.shared_task_receipts
)
delete from public.shared_task_receipts receipt
using ranked_receipts ranked
where receipt.id = ranked.id
  and ranked.row_number > 1;

create unique index if not exists idx_receipts_task_user_unique
on public.shared_task_receipts(shared_task_id, user_id);

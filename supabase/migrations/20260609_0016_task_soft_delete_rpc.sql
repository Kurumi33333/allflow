create or replace function public.soft_delete_task(
  p_task_id uuid,
  p_deleted_at timestamptz default now()
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_deleted_at timestamptz := coalesce(p_deleted_at, now());
begin
  update public.tasks
  set
    deleted_at = v_deleted_at,
    updated_at = v_deleted_at
  where id = p_task_id
    and user_id = auth.uid();

  if not found then
    raise exception 'task not found or not owned'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.soft_delete_task(uuid, timestamptz) from public;
grant execute on function public.soft_delete_task(uuid, timestamptz)
  to authenticated;

alter table public.shared_task_receipts
add column if not exists created_at timestamptz not null default now();

create index if not exists idx_receipts_user_status_created
on public.shared_task_receipts(user_id, status, created_at desc);

create or replace function public.is_space_member(
  p_space_id uuid,
  p_user_id uuid
) returns boolean
language sql
security definer
set search_path = public
as $$
  select p_user_id is not null and exists (
    select 1
    from public.spaces s
    where s.id = p_space_id
      and s.deleted_at is null
      and (
        s.owner_id = p_user_id
        or exists (
          select 1
          from public.space_members sm
          where sm.space_id = p_space_id
            and sm.user_id = p_user_id
        )
      )
  );
$$;

drop policy if exists "Receipts insert by space members"
on public.shared_task_receipts;

create policy "Receipts insert by space members"
on public.shared_task_receipts for insert
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.shared_tasks st
    where st.id = shared_task_receipts.shared_task_id
      and public.is_active_space_member(st.space_id, (select auth.uid()))
  )
);

drop policy if exists "Receipts update by owner"
on public.shared_task_receipts;

create policy "Receipts update by owner"
on public.shared_task_receipts for update
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.shared_tasks st
    where st.id = shared_task_receipts.shared_task_id
      and public.is_active_space_member(st.space_id, (select auth.uid()))
  )
);

insert into public.space_members (
  id,
  space_id,
  user_id,
  role,
  status,
  joined_at,
  updated_at
)
select
  gen_random_uuid(),
  spaces.id,
  spaces.owner_id,
  'owner',
  'active',
  coalesce(spaces.created_at, now()),
  coalesce(spaces.updated_at, spaces.created_at, now())
from public.spaces
where spaces.owner_id is not null
  and spaces.deleted_at is null
  and not exists (
    select 1
    from public.space_members member
    where member.space_id = spaces.id
      and member.user_id = spaces.owner_id
  );

update public.tasks
set
  shared_task_id = null,
  updated_at = now()
where shared_task_id is not null
  and not exists (
    select 1
    from public.shared_tasks
    where shared_tasks.id = tasks.shared_task_id
  );

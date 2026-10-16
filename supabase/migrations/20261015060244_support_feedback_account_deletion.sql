create table if not exists public.support_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('bug', 'idea', 'other')),
  message text not null check (char_length(btrim(message)) between 5 and 4000),
  app_version text,
  platform text,
  created_at timestamptz not null default now()
);

alter table public.support_feedback enable row level security;

revoke all on table public.support_feedback from public, anon, authenticated;
grant insert on table public.support_feedback to authenticated;

drop policy if exists "Support feedback submit own" on public.support_feedback;
create policy "Support feedback submit own"
on public.support_feedback for insert
to authenticated
with check (user_id = (select auth.uid()));

create index if not exists support_feedback_created_at_idx
  on public.support_feedback(created_at desc);

create or replace function public.prepare_user_account_deletion()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  owned_space record;
  successor_user_id uuid;
begin
  -- Preserve spaces with active members by transferring ownership first.
  for owned_space in
    select s.id
    from public.spaces s
    where s.owner_id = old.id
    order by s.id
  loop
    select sm.user_id
    into successor_user_id
    from public.space_members sm
    where sm.space_id = owned_space.id
      and sm.user_id <> old.id
      and sm.status = 'active'
    order by
      case sm.role when 'admin' then 0 when 'owner' then 1 else 2 end,
      sm.joined_at,
      sm.id
    limit 1;

    if successor_user_id is null then
      delete from public.spaces where id = owned_space.id;
    else
      update public.spaces
      set owner_id = successor_user_id,
          updated_at = now()
      where id = owned_space.id;

      update public.space_members
      set role = 'admin',
          updated_at = now()
      where space_id = owned_space.id
        and role = 'owner'
        and user_id <> old.id;

      update public.space_members
      set role = 'owner',
          status = 'active',
          approved_by = null,
          approved_at = coalesce(approved_at, now()),
          updated_at = now()
      where space_id = owned_space.id
        and user_id = successor_user_id;
    end if;
  end loop;

  -- Empty or orphaned shared spaces have no remaining account to manage them.
  delete from public.shared_tasks st
  where st.created_by = old.id
    and not exists (
      select 1
      from public.spaces s
      where s.id = st.space_id
        and s.owner_id is not null
        and s.owner_id <> old.id
    )
    and not exists (
      select 1
      from public.space_members sm
      where sm.space_id = st.space_id
        and sm.user_id <> old.id
        and sm.status = 'active'
    );

  -- Keep shared tasks for remaining members, remove the account's identifying
  -- metadata, and transfer edit ownership to the space owner or an active admin.
  update public.shared_tasks st
  set created_by = coalesce(
        (
          select s.owner_id
          from public.spaces s
          where s.id = st.space_id
            and s.owner_id is not null
            and s.owner_id <> old.id
        ),
        (
          select sm.user_id
          from public.space_members sm
          where sm.space_id = st.space_id
            and sm.user_id <> old.id
            and sm.status = 'active'
          order by
            case sm.role when 'admin' then 0 when 'owner' then 1 else 2 end,
            sm.joined_at,
            sm.id
          limit 1
        )
      ),
      created_by_display_name = '已注销用户',
      updated_by = null,
      updated_at = now()
  where st.created_by = old.id;

  -- These attribution fields have NO ACTION foreign keys to auth.users.
  update public.space_members
  set approved_by = null,
      updated_at = now()
  where approved_by = old.id;

  update public.space_members
  set removed_by = null,
      updated_at = now()
  where removed_by = old.id;

  update public.shared_tasks
  set updated_by = null,
      updated_at = now()
  where updated_by = old.id;

  delete from public.shared_task_update_events
  where updated_by = old.id;

  return old;
end;
$$;

revoke all on function public.prepare_user_account_deletion() from public, anon, authenticated;

drop trigger if exists prepare_user_account_deletion on auth.users;
create trigger prepare_user_account_deletion
before delete on auth.users
for each row execute function public.prepare_user_account_deletion();

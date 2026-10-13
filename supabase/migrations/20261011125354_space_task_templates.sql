create table if not exists public.space_task_templates (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.spaces(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(btrim(name)) > 0),
  title text not null check (length(btrim(title)) > 0),
  note text not null default '',
  is_important boolean not null default false,
  days_from_now integer not null default 1 check (days_from_now between 0 and 3650),
  hour smallint not null check (hour between 0 and 23),
  minute smallint not null check (minute between 0 and 59),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists space_task_templates_space_updated_idx
  on public.space_task_templates(space_id, updated_at);

alter table public.space_task_templates enable row level security;

grant select, insert, update on public.space_task_templates to authenticated;

create policy "SpaceTaskTemplates select by active members"
on public.space_task_templates for select
to authenticated
using (public.is_active_space_member(space_id, (select auth.uid())));

create policy "SpaceTaskTemplates insert by active members"
on public.space_task_templates for insert
to authenticated
with check (
  created_by = (select auth.uid())
  and public.is_active_space_member(space_id, (select auth.uid()))
);

create policy "SpaceTaskTemplates update by creator or admin"
on public.space_task_templates for update
to authenticated
using (
  public.is_active_space_member(space_id, (select auth.uid()))
  and (
    created_by = (select auth.uid())
    or public.is_space_admin(space_id, (select auth.uid()))
  )
)
with check (
  public.is_active_space_member(space_id, (select auth.uid()))
  and (
    created_by = (select auth.uid())
    or public.is_space_admin(space_id, (select auth.uid()))
  )
);

create or replace function public.prevent_space_task_template_restore()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if old.deleted_at is not null and new.deleted_at is null then
    raise exception 'Deleted space task templates cannot be restored';
  end if;
  return new;
end;
$$;

create trigger prevent_space_task_template_restore
before update on public.space_task_templates
for each row execute function public.prevent_space_task_template_restore();

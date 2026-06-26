create or replace function public.resolve_space_invite_code(p_invite_code text)
returns table (
  id uuid,
  name text,
  type text,
  owner_id uuid,
  invite_code text,
  member_count bigint
)
language sql
security definer
set search_path = public
as $$
  select
    s.id,
    s.name,
    s.type,
    s.owner_id,
    s.invite_code,
    (
      select count(*)
      from public.space_members sm
      where sm.space_id = s.id
        and sm.status = 'active'
    ) as member_count
  from public.spaces s
  where s.deleted_at is null
    and upper(regexp_replace(coalesce(s.invite_code, ''), '\s+', '', 'g'))
      = upper(regexp_replace(coalesce(p_invite_code, ''), '\s+', '', 'g'))
  limit 1;
$$;

revoke all on function public.resolve_space_invite_code(text) from public;
grant execute on function public.resolve_space_invite_code(text) to authenticated;

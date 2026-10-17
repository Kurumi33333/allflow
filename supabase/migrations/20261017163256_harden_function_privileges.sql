-- Trigger functions are internal: never callable through the API. Trigger
-- firing does not check EXECUTE on the trigger function.
revoke execute on function public.guard_space_member_self_preference_update() from public, anon, authenticated;
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.handle_shared_task_update() from public, anon, authenticated;

-- RPCs and RLS policy helpers: signed-in users only. Policies evaluate these
-- as the calling role, so `authenticated` keeps EXECUTE.
revoke execute on function public.can_manage_shared_task(uuid, uuid) from public, anon;
revoke execute on function public.can_manage_space_members(uuid, uuid) from public, anon;
revoke execute on function public.can_publish_shared_task(uuid, uuid) from public, anon;
revoke execute on function public.is_active_space_member(uuid, uuid) from public, anon;
revoke execute on function public.is_shared_task_owner(uuid, uuid) from public, anon;
revoke execute on function public.is_space_admin(uuid, uuid) from public, anon;
revoke execute on function public.is_space_member(uuid, uuid) from public, anon;
revoke execute on function public.is_space_owner(uuid, uuid) from public, anon;
revoke execute on function public.is_space_task_admin(uuid, uuid) from public, anon;
revoke execute on function public.resolve_space_invite_code(text) from public, anon;
revoke execute on function public.soft_delete_task(uuid, timestamptz) from public, anon;
revoke execute on function public.transfer_space_ownership(uuid, uuid) from public, anon;

grant execute on function public.can_manage_shared_task(uuid, uuid) to authenticated;
grant execute on function public.can_manage_space_members(uuid, uuid) to authenticated;
grant execute on function public.can_publish_shared_task(uuid, uuid) to authenticated;
grant execute on function public.is_active_space_member(uuid, uuid) to authenticated;
grant execute on function public.is_shared_task_owner(uuid, uuid) to authenticated;
grant execute on function public.is_space_admin(uuid, uuid) to authenticated;
grant execute on function public.is_space_member(uuid, uuid) to authenticated;
grant execute on function public.is_space_owner(uuid, uuid) to authenticated;
grant execute on function public.is_space_task_admin(uuid, uuid) to authenticated;
grant execute on function public.resolve_space_invite_code(text) to authenticated;
grant execute on function public.soft_delete_task(uuid, timestamptz) to authenticated;
grant execute on function public.transfer_space_ownership(uuid, uuid) to authenticated;

-- Pin the search path of the two plain trigger functions.
alter function public.update_updated_at() set search_path = public;
alter function public.set_space_invite_code() set search_path = public;

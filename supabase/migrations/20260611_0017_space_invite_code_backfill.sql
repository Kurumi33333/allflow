update public.spaces
set invite_code = upper(substr(replace(id::text, '-', ''), 1, 8))
where invite_code is null or btrim(invite_code) = '';

create or replace function public.set_space_invite_code()
returns trigger
language plpgsql
as $$
begin
  if new.invite_code is null or btrim(new.invite_code) = '' then
    new.invite_code := upper(substr(replace(new.id::text, '-', ''), 1, 8));
  end if;
  return new;
end;
$$;

drop trigger if exists set_space_invite_code_on_insert on public.spaces;
create trigger set_space_invite_code_on_insert
before insert on public.spaces
for each row
execute function public.set_space_invite_code();

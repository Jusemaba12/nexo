-- Cambiar el nombre del hogar. Lo puede hacer cualquier miembro activo y
-- queda en la auditoría con el nombre anterior.

create function public.rename_household(p_name text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid;
  previous text;
  trimmed text := trim(coalesce(p_name, ''));
begin
  if uid is null then
    raise exception 'not_signed_in';
  end if;
  if char_length(trimmed) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  select m.household_id into hid
  from public.household_members m
  where m.user_id = uid and m.status = 'active';
  if hid is null then
    raise exception 'not_a_member';
  end if;

  select h.name into previous from public.households h where h.id = hid;
  update public.households set name = trimmed where id = hid;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (
    hid, uid, 'household_renamed',
    jsonb_build_object('from', previous, 'to', trimmed)
  );
end;
$$;

revoke execute on function public.rename_household(text) from public, anon;
grant execute on function public.rename_household(text) to authenticated;

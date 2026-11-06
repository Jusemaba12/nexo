-- Prueba de aislamiento entre hogares (fase 1, paso 7). Pegar en el SQL
-- Editor de Supabase después de aplicar las migraciones de supabase/migrations.
-- Crea tres usuarios de prueba, juega como cada uno con el rol
-- `authenticated` y lo deshace todo al final (rollback): no deja datos.
-- Si algo falla se detiene con el motivo; si todo va bien devuelve una fila
-- con «RLS de hogares: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-00000000000a', 'a@nexo.test'),
  ('00000000-0000-4000-8000-00000000000b', 'b@nexo.test'),
  ('00000000-0000-4000-8000-00000000000c', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-00000000000a';
  b constant uuid := '00000000-0000-4000-8000-00000000000b';
  c constant uuid := '00000000-0000-4000-8000-00000000000c';
  home_a uuid;
  home_c uuid;
  invitation text;
  n int;
  household jsonb;
begin
  set local role authenticated;

  -- A crea su hogar e invita a B.
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  home_a := public.create_household('Hogar A');
  select i.code into invitation from public.create_household_invitation() i;
  if invitation !~ '^[A-HJ-NP-Z2-9]{8}$' then
    raise exception 'código con formato inesperado: %', invitation;
  end if;
  begin
    perform public.create_household('Otro');
    raise exception 'A pudo crear un segundo hogar';
  exception when others then
    if sqlerrm <> 'already_in_household' then raise; end if;
  end;

  -- B se une con el código escrito en minúsculas y con guion.
  perform set_config('request.jwt.claims',
    json_build_object('sub', b, 'role', 'authenticated')::text, true);
  if public.accept_household_invitation(
    lower(substr(invitation, 1, 4) || '-' || substr(invitation, 5))
  ) <> home_a then
    raise exception 'B no quedó en el hogar de A';
  end if;
  household := public.my_household();
  if jsonb_array_length(household -> 'members') <> 2 then
    raise exception 'B ve % miembros', jsonb_array_length(household -> 'members');
  end if;
  update public.profiles set display_name = 'B' where user_id = b;

  -- C tiene su propio hogar y no ve nada del de A.
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  begin
    perform public.accept_household_invitation(invitation);
    raise exception 'C reutilizó el código de A';
  exception when others then
    if sqlerrm <> 'invalid_invitation' then raise; end if;
  end;
  home_c := public.create_household('Hogar C');
  select count(*) into n from public.households;
  if n <> 1 then raise exception 'C ve % hogares', n; end if;
  select count(*) into n from public.household_members
  where household_id = home_a;
  if n <> 0 then raise exception 'C ve % miembros del hogar A', n; end if;
  select count(*) into n from public.profiles where user_id in (a, b);
  if n <> 0 then raise exception 'C ve % perfiles de otro hogar', n; end if;
  select count(*) into n from public.audit_logs where household_id = home_a;
  if n <> 0 then raise exception 'C ve la auditoría del hogar A'; end if;
  if (public.my_household() ->> 'id')::uuid <> home_c then
    raise exception 'my_household de C no es su hogar';
  end if;
  perform public.rename_household('Hogar de C');
  if (select name from public.households where id = home_c) <> 'Hogar de C' then
    raise exception 'C no pudo renombrar su hogar';
  end if;

  -- C no puede meterse en el hogar A ni tocar sus datos directamente.
  begin
    insert into public.household_members (household_id, user_id, role)
    values (home_a, c, 'member');
    raise exception 'C se insertó como miembro de A';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.households set name = 'X' where id = home_a;
    raise exception 'C pudo cambiar el hogar A';
  exception when insufficient_privilege then null;
  end;
  update public.profiles set display_name = 'X' where user_id in (a, b);
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'C cambió % perfiles ajenos', n; end if;

  -- El hogar de A ya tiene dos miembros: no admite más invitaciones.
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  begin
    perform public.create_household_invitation();
    raise exception 'el hogar lleno aceptó otra invitación';
  exception when others then
    if sqlerrm <> 'household_full' then raise; end if;
  end;
  -- A cambia el nombre del hogar; C no puede tocarlo.
  perform public.rename_household('  Casa A  ');
  if (public.my_household() ->> 'name') <> 'Casa A' then
    raise exception 'rename_household no cambió el nombre';
  end if;
  begin
    perform public.rename_household('');
    raise exception 'aceptó un nombre vacío';
  exception when others then
    if sqlerrm <> 'invalid_name' then raise; end if;
  end;
  -- A sí ve el nombre de B.
  select count(*) into n from public.profiles
  where user_id = b and display_name = 'B';
  if n <> 1 then raise exception 'A no ve el perfil de B'; end if;

  raise notice 'RLS de hogares: todo correcto';
end;
$$;

-- Solo se llega aquí si no falló nada (el SQL Editor no muestra los
-- avisos de raise notice).
select 'RLS de hogares: todo correcto' as resultado;

rollback;

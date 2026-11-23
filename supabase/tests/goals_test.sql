-- Prueba de metas: crear con objetivo y fecha, aportar y retirar, no retirar
-- más de lo ahorrado, el aporte mensual necesario, alcanzar la meta y que
-- otro hogar no la vea. Pegar en el SQL Editor después de aplicar las
-- migraciones; lo deshace todo al final. Si todo va bien devuelve una fila
-- con «Metas: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a6', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c6', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a6';
  today date := public.bogota_today();
  trip uuid;
  fund uuid;
  goals jsonb;
  g jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');

  -- Viaje de $3.000.000 en 6 meses exactos; fondo de emergencias sin fecha.
  trip := public.save_goal(null, 'Viaje', 'travel', 300000000,
    (today + interval '6 months')::date);
  fund := public.save_goal(null, 'Fondo de emergencias', 'emergency', 1200000000, null);
  begin
    perform public.save_goal(null, 'Pasado', 'custom', 100, today);
    raise exception 'aceptó una fecha que no es futura';
  exception when others then
    if sqlerrm <> 'invalid_date' then raise; end if;
  end;

  perform public.add_goal_contribution(trip, 60000000, 'Primer aporte');
  goals := public.household_goals();
  select x into g from jsonb_array_elements(goals) x where x ->> 'id' = trip::text;
  -- Faltan 2.400.000 en 6 meses: 400.000 al mes.
  if (g ->> 'saved_cents')::bigint <> 60000000
    or (g ->> 'months_left')::int <> 6
    or (g ->> 'monthly_needed_cents')::bigint <> 40000000 then
    raise exception 'viaje: %', g;
  end if;
  if jsonb_array_length(g -> 'contributions') <> 1 then
    raise exception 'aportes del viaje: %', g -> 'contributions';
  end if;

  -- Sin fecha no hay aporte mensual.
  select x into g from jsonb_array_elements(goals) x where x ->> 'id' = fund::text;
  if g ->> 'monthly_needed_cents' is not null then
    raise exception 'el fondo sin fecha tiene aporte mensual: %', g;
  end if;

  -- Retirar más de lo ahorrado no se puede; retirar parte sí.
  begin
    perform public.add_goal_contribution(trip, -70000000, '');
    raise exception 'retiró más de lo ahorrado';
  exception when others then
    if sqlerrm <> 'insufficient_goal_balance' then raise; end if;
  end;
  perform public.add_goal_contribution(trip, -10000000, 'Imprevisto');

  -- Llegar al objetivo la marca alcanzada; bajar el objetivo también.
  perform public.add_goal_contribution(trip, 250000000, '');
  select x into g from jsonb_array_elements(public.household_goals()) x
  where x ->> 'id' = trip::text;
  if g ->> 'achieved_at' is null or g ->> 'monthly_needed_cents' is not null then
    raise exception 'meta alcanzada: %', g;
  end if;
  perform public.save_goal(trip, 'Viaje', 'travel', 500000000, null);
  select x into g from jsonb_array_elements(public.household_goals()) x
  where x ->> 'id' = trip::text;
  if g ->> 'achieved_at' is not null then
    raise exception 'subir el objetivo no la dejó pendiente: %', g;
  end if;

  perform public.archive_goal(fund);
  if jsonb_array_length(public.household_goals()) <> 1 then
    raise exception 'archivar no funcionó';
  end if;
end;
$$;

do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c6';
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  if jsonb_array_length(public.household_goals()) <> 0 then
    raise exception 'otro hogar ve metas';
  end if;
  select count(*) into n from public.goal_contributions;
  if n <> 0 then
    raise exception 'otro hogar ve aportes';
  end if;
end;
$$;

select 'Metas: todo correcto' as resultado;

rollback;

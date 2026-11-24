-- Prueba del reparto: la propuesta de un ingreso (pagos fijos, presupuestos,
-- metas, monto libre y resto), una por movimiento; editar y aprobar
-- registra los aportes y reserva los montos libres (baja el disponible);
-- no se aprueba por encima del ingreso ni del disponible; liberar una
-- reserva; confirmar un ingreso esperado la prepara sola; otro hogar no la
-- ve. Pegar en el SQL Editor después de aplicar las migraciones; lo deshace
-- todo al final. Si todo va bien devuelve una fila con «Reparto: todo
-- correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a8', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c8', 'c@nexo.test');

create temporary table dist_test (name text primary key, value text) on commit drop;
grant all on dist_test to authenticated;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a8';
  today date := public.bogota_today();
  account uuid;
  fund uuid;
  tx uuid;
  did uuid;
  again uuid;
  d jsonb;
  line jsonb;
  before_available bigint;
  m jsonb;
  amounts jsonb;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  -- Cuenta exenta del 4x1000 para que las cifras sean redondas.
  account := public.create_account('Ahorros', 'Banco', 'savings', 0);
  perform public.set_account_gmf_exempt(account, true);
  perform public.save_obligation(null, 'Arriendo', 100000000, 'housing',
    'monthly', today + 5, account);
  perform public.set_budget('food', 60000000);
  fund := public.save_goal(null, 'Fondo de emergencias', 'emergency', 1000000000, null);

  -- Entra un sueldo de $4.000.000.
  tx := public.create_manual_transaction(account, 'income', 400000000, today,
    'Nómina', 'salary', '', 'clave-nomina-reparto');
  did := public.prepare_distribution(tx);
  again := public.prepare_distribution(tx);
  if did <> again then
    raise exception 'preparó dos propuestas para el mismo ingreso';
  end if;

  d := public.household_distributions() -> 0;
  -- Pagos fijos 1.000.000; presupuestos 600.000; fondo 10 % = 400.000;
  -- monto libre 5 % = 200.000; flexible 1.800.000.
  if d ->> 'status' <> 'proposed' or jsonb_array_length(d -> 'lines') <> 5 then
    raise exception 'propuesta: %', d;
  end if;
  if (d -> 'lines' -> 0 ->> 'kind') <> 'obligations'
    or (d -> 'lines' -> 0 ->> 'amount_cents')::bigint <> 100000000
    or (d -> 'lines' -> 1 ->> 'amount_cents')::bigint <> 60000000
    or (d -> 'lines' -> 2 ->> 'goal_name') <> 'Fondo de emergencias'
    or (d -> 'lines' -> 2 ->> 'amount_cents')::bigint <> 40000000
    or (d -> 'lines' -> 3 ->> 'kind') <> 'personal'
    or (d -> 'lines' -> 3 ->> 'amount_cents')::bigint <> 20000000
    or (d -> 'lines' -> 4 ->> 'amount_cents')::bigint <> 180000000 then
    raise exception 'partidas: %', d -> 'lines';
  end if;

  -- No se puede aprobar por encima del ingreso.
  begin
    perform public.approve_distribution(did, jsonb_build_array(jsonb_build_object(
      'line_id', d -> 'lines' -> 4 ->> 'id', 'amount_cents', 999999999)));
    raise exception 'aprobó más que el ingreso';
  exception when others then
    if sqlerrm <> 'over_income' then raise; end if;
  end;

  -- Editan: al fondo $500.000 y flexible $1.700.000. Aprueban.
  before_available := (public.available_money() ->> 'available_cents')::bigint;
  amounts := jsonb_build_array(
    jsonb_build_object('line_id', d -> 'lines' -> 2 ->> 'id', 'amount_cents', 50000000),
    jsonb_build_object('line_id', d -> 'lines' -> 4 ->> 'id', 'amount_cents', 170000000));
  perform public.approve_distribution(did, amounts);

  m := public.available_money();
  if (m ->> 'goals_reserved_cents')::bigint <> 50000000
    or (m ->> 'personal_reserved_cents')::bigint <> 20000000
    or (m ->> 'available_cents')::bigint <> before_available - 70000000 then
    raise exception 'disponible tras aprobar: % (antes %)', m, before_available;
  end if;
  d := public.household_distributions() -> 0;
  if d ->> 'status' <> 'approved' or d ->> 'decided_at' is null then
    raise exception 'estado tras aprobar: %', d;
  end if;
  begin
    perform public.approve_distribution(did, '[]'::jsonb);
    raise exception 'aprobó dos veces';
  exception when others then
    if sqlerrm <> 'not_pending' then raise; end if;
  end;

  -- Liberar el monto libre lo devuelve al disponible.
  perform public.release_reservation(
    (public.household_reservations() -> 0 ->> 'id')::uuid);
  if (public.available_money() ->> 'personal_reserved_cents')::bigint <> 0 then
    raise exception 'liberar la reserva no funcionó';
  end if;

  -- Un gasto no se reparte.
  begin
    perform public.prepare_distribution(public.create_manual_transaction(account,
      'expense', 100, today, 'Café', null, '', 'clave-cafe-reparto'));
    raise exception 'preparó un reparto para un gasto';
  exception when others then
    if sqlerrm <> 'not_distributable' then raise; end if;
  end;

  -- Lo que se reserva no puede pasar del disponible: la propuesta trae un
  -- monto libre, pero antes de aprobarla aparece un pago fijo enorme que
  -- deja el disponible en negativo.
  tx := public.create_manual_transaction(account, 'income', 200000000, today,
    'Bono', 'other_income', '', 'clave-bono-reparto');
  did := public.prepare_distribution(tx);
  d := (select x from jsonb_array_elements(public.household_distributions()) x
    where x ->> 'id' = did::text);
  if not exists (select 1 from jsonb_array_elements(d -> 'lines') l
      where l ->> 'kind' = 'personal' and (l ->> 'amount_cents')::bigint > 0) then
    raise exception 'la propuesta del bono no trae monto libre: %', d;
  end if;
  perform public.save_obligation(null, 'Deuda grande', 900000000, 'debt',
    'once', today + 1, account);
  begin
    perform public.approve_distribution(did, '[]'::jsonb);
    raise exception 'reservó más que el disponible';
  exception when others then
    if sqlerrm <> 'over_available' then raise; end if;
  end;
  perform public.reject_distribution(did);

  -- Confirmar un ingreso esperado con su movimiento prepara el reparto.
  perform public.save_expected_income(null, 'Prima', 200000000, 'once', today, account);
  tx := public.create_manual_transaction(account, 'income', 200000000, today,
    'Prima de servicios', 'salary', '', 'clave-prima-reparto');
  perform public.receive_expected_income(
    (public.household_expected_incomes() -> 0 ->> 'id')::uuid, tx);
  select count(*) into n from public.distributions where transaction_id = tx;
  if n <> 1 then
    raise exception 'confirmar el ingreso no preparó el reparto';
  end if;
  insert into dist_test values ('did', did);
end;
$$;

-- Otro hogar no ve ni aprueba.
do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c8';
  did uuid := (select value from dist_test where name = 'did')::uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  if jsonb_array_length(public.household_distributions()) <> 0 then
    raise exception 'otro hogar ve repartos';
  end if;
  begin
    perform public.reject_distribution(did);
    raise exception 'otro hogar rechazó un reparto';
  exception when others then
    if sqlerrm <> 'not_pending' then raise; end if;
  end;
end;
$$;

select 'Reparto: todo correcto' as resultado;

rollback;

-- Prueba del dinero disponible: saldo − pagos fijos hasta el próximo
-- ingreso (con 4x1000 salvo cuentas exentas y tarjetas) − lo reservado en
-- metas; sin ingresos esperados se cuentan 30 días; un pago vencido cuenta;
-- un pago semanal cuenta cada vez que vence; recibir un ingreso pasa al
-- siguiente; otro hogar no ve nada. Pegar en el SQL Editor después de
-- aplicar las migraciones; lo deshace todo al final. Si todo va bien
-- devuelve una fila con «Dinero disponible: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a7', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c7', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a7';
  today date := public.bogota_today();
  savings uuid;
  exempt uuid;
  card uuid;
  salary uuid;
  goal uuid;
  m jsonb;
  incomes jsonb;
  income_tx uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  -- $5.000.000 en ahorros, $1.000.000 en una cuenta exenta y una tarjeta
  -- que debe $300.000 (no se resta aparte).
  savings := public.create_account('Ahorros', 'Banco', 'savings', 500000000);
  exempt := public.create_account('Exenta', 'Banco', 'savings', 100000000);
  card := public.create_account('Tarjeta', 'Banco', 'credit_card', -30000000);
  perform public.set_account_gmf_exempt(exempt, true);

  -- Sin ingresos esperados: 30 días. Arriendo $1.000.000 desde ahorros que
  -- venció hace 3 días (cuenta), internet $100.000 desde la exenta en 10
  -- días, Netflix $40.000 con la tarjeta en 5 días y un mercado semanal de
  -- $200.000 sin cuenta (hoy, +7, +14, +21, +28 → 5 veces).
  perform public.save_obligation(null, 'Arriendo', 100000000, 'housing',
    'monthly', today - 3, savings);
  perform public.save_obligation(null, 'Internet', 10000000, 'utilities',
    'monthly', today + 10, exempt);
  perform public.save_obligation(null, 'Netflix', 4000000, 'subscriptions',
    'monthly', today + 5, card);
  perform public.save_obligation(null, 'Mercado', 20000000, 'food',
    'weekly', today, null);
  perform public.save_obligation(null, 'SOAT', 90000000, 'transport',
    'yearly', today + 60, null);

  goal := public.save_goal(null, 'Viaje', 'travel', 300000000, null);
  perform public.add_goal_contribution(goal, 50000000, '');

  m := public.available_money();
  -- Comprometido: el arriendo vencido y el del mes siguiente, 2 × (1.000.000
  -- + 4.000 de 4x1000) + 100.000 (exenta) + 40.000 (tarjeta) + 5 × (200.000
  -- + 800) = 3.152.000. Reservado 500.000. Saldo 6.000.000. Disponible
  -- 2.348.000.
  if (m ->> 'balance_cents')::bigint <> 600000000
    or (m ->> 'committed_cents')::bigint <> 315200000
    or (m ->> 'reserved_cents')::bigint <> 50000000
    or (m ->> 'available_cents')::bigint <> 234800000
    or (m ->> 'horizon_end')::date <> today + 30
    or m -> 'next_income' <> 'null'::jsonb then
    raise exception 'disponible sin ingresos: %', m;
  end if;
  if jsonb_array_length(m -> 'committed_items') <> 9 then
    raise exception 'pagos contados: %', m -> 'committed_items';
  end if;

  -- Con un sueldo en 8 días, solo cuenta hasta el día anterior: arriendo,
  -- Netflix y el mercado de hoy y de +7 (2 veces).
  salary := public.save_expected_income(null, 'Sueldo', 400000000, 'monthly',
    today + 8, savings);
  m := public.available_money();
  if (m ->> 'horizon_end')::date <> today + 7
    or (m -> 'next_income' ->> 'name') <> 'Sueldo'
    or (m ->> 'committed_cents')::bigint <> 100400000 + 4000000 + 2 * 20080000 then
    raise exception 'disponible hasta el sueldo: %', m;
  end if;

  -- Llega el sueldo: NEXO lo sugiere y, al confirmarlo, pasa al mes siguiente.
  perform public.create_manual_transaction(savings, 'income', 400000000, today,
    'Nómina', 'salary', '', 'clave-nomina-disp');
  incomes := public.household_expected_incomes();
  income_tx := (incomes -> 0 -> 'suggestion' ->> 'transaction_id')::uuid;
  if income_tx is null then
    raise exception 'no sugirió la nómina: %', incomes;
  end if;
  perform public.receive_expected_income(salary, income_tx);
  incomes := public.household_expected_incomes();
  if (incomes -> 0 ->> 'next_date')::date <> public.obligation_due(today + 8, 'monthly', 1) then
    raise exception 'tras recibir el sueldo: %', incomes;
  end if;
  begin
    perform public.receive_expected_income(salary, income_tx);
    raise exception 'el mismo movimiento contó dos veces como ingreso';
  exception when others then
    if sqlerrm <> 'not_receivable' then raise; end if;
  end;
end;
$$;

do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c7';
  m jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  m := public.available_money();
  if (m ->> 'committed_cents')::bigint <> 0 or (m ->> 'reserved_cents')::bigint <> 0
    or jsonb_array_length(public.household_expected_incomes()) <> 0 then
    raise exception 'otro hogar ve datos: %', m;
  end if;
end;
$$;

select 'Dinero disponible: todo correcto' as resultado;

rollback;

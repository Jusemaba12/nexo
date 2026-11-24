-- Prueba de los datos para proyectar: saldo, reservas, pagos fijos con su
-- 4x1000, ingresos esperados, gasto variable de 90 días sin los pagos de
-- obligaciones, presupuestos y gasto reciente por categoría; otro hogar no
-- ve nada. Pegar en el SQL Editor después de aplicar las migraciones; lo
-- deshace todo al final. Si todo va bien devuelve una fila con «Datos para
-- proyectar: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a9', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c9', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a9';
  today date := public.bogota_today();
  account uuid;
  rent uuid;
  rent_tx uuid;
  goal uuid;
  p jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  account := public.create_account('Ahorros', 'Banco', 'savings', 300000000);
  rent := public.save_obligation(null, 'Arriendo', 100000000, 'housing',
    'monthly', today, account);
  perform public.save_expected_income(null, 'Sueldo', 400000000, 'monthly',
    today + 7, account);
  perform public.set_budget('food', 80000000);
  goal := public.save_goal(null, 'Viaje', 'travel', 100000000, null);
  perform public.add_goal_contribution(goal, 20000000, '');

  -- Gastos: mercado 150.000 y restaurante 60.000; el arriendo pagado no
  -- cuenta como gasto variable.
  perform public.create_manual_transaction(account, 'expense', 15000000, today,
    'Mercado', 'food', '', 'clave-mercado-proy');
  perform public.create_manual_transaction(account, 'expense', 6000000, today - 1,
    'Restaurante', 'restaurants', '', 'clave-rest-proy');
  rent_tx := public.create_manual_transaction(account, 'expense', 100000000, today,
    'Pago arriendo', 'housing', '', 'clave-arriendo-proy');
  perform public.pay_obligation(rent, rent_tx);

  p := public.projection_inputs();
  if (p ->> 'today')::date <> today
    or (p ->> 'reserved_cents')::bigint <> 20000000
    or jsonb_array_length(p -> 'obligations') <> 1
    or (p -> 'obligations' -> 0 ->> 'gmf_cents')::bigint <> 400000
    or (p -> 'obligations' -> 0 ->> 'periods_done')::int <> 1
    or jsonb_array_length(p -> 'incomes') <> 1
    or (p -> 'variable' ->> 'spent_cents')::bigint <> 21000000
    or (p -> 'variable' ->> 'days')::int <> 2
    or (p ->> 'budgets_cents')::bigint <> 80000000
    or (p -> 'recent_spend' -> 0 ->> 'category') <> 'housing' then
    raise exception 'datos para proyectar: %', p;
  end if;
end;
$$;

do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c9';
  p jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  p := public.projection_inputs();
  if jsonb_array_length(p -> 'obligations') <> 0
    or (p -> 'variable' ->> 'spent_cents')::bigint <> 0
    or (p -> 'variable' ->> 'days')::int <> 0 then
    raise exception 'otro hogar ve datos: %', p;
  end if;
end;
$$;

select 'Datos para proyectar: todo correcto' as resultado;

rollback;

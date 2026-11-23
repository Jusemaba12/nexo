-- Prueba de presupuestos y obligaciones: el límite vigente y lo gastado por
-- categoría (con la categoría del hogar), cambiar el límite deja historia,
-- los vencimientos mensuales no se corren tras febrero, NEXO sugiere el
-- movimiento que parece el pago, pagar avanza al siguiente vencimiento, un
-- movimiento no paga dos obligaciones y otro hogar no ve nada. Pegar en el
-- SQL Editor después de aplicar las migraciones; lo deshace todo al final.
-- Si todo va bien devuelve una fila con «Presupuestos y obligaciones: todo
-- correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a5', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c5', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a5';
  today date := public.bogota_today();
  account uuid;
  overview jsonb;
  line jsonb;
  rent uuid;
  soat uuid;
  obligations jsonb;
  ob jsonb;
  payment uuid;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  account := public.create_account('Bancolombia', 'Bancolombia', 'savings', 500000000);

  -- Presupuestos: mercado $800.000; restaurantes $300.000 que luego baja a
  -- $200.000 (queda la versión anterior).
  perform public.set_budget('food', 80000000);
  perform public.set_budget('restaurants', 30000000);
  perform public.set_budget('restaurants', 20000000);
  select count(*) into n from public.budget_lines where category = 'restaurants';
  if n <> 2 then
    raise exception 'el cambio de límite no dejó historia: %', n;
  end if;
  begin
    perform public.set_budget('salary', 100);
    raise exception 'aceptó presupuesto para una categoría de ingreso';
  exception when others then
    if sqlerrm <> 'invalid_category' then raise; end if;
  end;

  perform public.create_manual_transaction(account, 'expense', 25000000, today,
    'Mercado del mes', 'food', '', 'clave-mercado-pres');
  perform public.create_manual_transaction(account, 'expense', 5000000, today,
    'Almuerzo', 'restaurants', '', 'clave-almuerzo-pres');
  perform public.create_manual_transaction(account, 'expense', 7000000, today,
    'Cine', 'entertainment', '', 'clave-cine-pres');

  overview := public.budget_overview();
  if jsonb_array_length(overview -> 'lines') <> 2 then
    raise exception 'presupuestos del mes: %', overview;
  end if;
  select l into line from jsonb_array_elements(overview -> 'lines') l
  where l ->> 'category' = 'restaurants';
  if (line ->> 'limit_cents')::bigint <> 20000000
    or (line ->> 'spent_cents')::bigint <> 5000000 then
    raise exception 'restaurantes: %', line;
  end if;
  if (overview ->> 'unbudgeted_spent_cents')::bigint <> 7000000 then
    raise exception 'gasto sin presupuesto: %', overview ->> 'unbudgeted_spent_cents';
  end if;
  -- Quitar un presupuesto (límite cero) lo saca de la lista.
  perform public.set_budget('food', 0);
  if jsonb_array_length(public.budget_overview() -> 'lines') <> 1 then
    raise exception 'quitar el presupuesto no funcionó';
  end if;

  -- Vencimientos mensuales desde un 31: no se corren a 28 tras febrero.
  if public.obligation_due('2026-01-31', 'monthly', 1) <> '2026-02-28'
    or public.obligation_due('2026-01-31', 'monthly', 2) <> '2026-03-31'
    or public.obligation_due('2026-01-31', 'biweekly', 2) <> '2026-02-28'
    or public.obligation_due('2026-03-15', 'yearly', 1) <> '2027-03-15' then
    raise exception 'vencimientos mal calculados';
  end if;

  -- Arriendo de $1.500.000 que vence hoy; se pagó con una transferencia de
  -- $1.500.000 hace 2 días. SOAT anual, única vez de prueba.
  rent := public.save_obligation(null, 'Arriendo', 150000000, 'housing',
    'monthly', today, account);
  soat := public.save_obligation(null, 'SOAT', 90000000, 'transport',
    'once', today + 40, null);
  perform public.create_manual_transaction(account, 'expense', 150000000,
    today - 2, 'Pago arriendo', null, '', 'clave-arriendo');
  begin
    perform public.save_obligation(null, '', 100, 'housing', 'monthly', today, null);
    raise exception 'aceptó una obligación sin nombre';
  exception when others then
    if sqlerrm <> 'invalid_name' then raise; end if;
  end;

  obligations := public.household_obligations();
  select o into ob from jsonb_array_elements(obligations) o where o ->> 'id' = rent::text;
  if (ob ->> 'next_due')::date <> today or ob -> 'suggestion' is null
    or (ob -> 'suggestion' ->> 'amount_cents')::bigint <> 150000000 then
    raise exception 'sugerencia del arriendo: %', ob;
  end if;
  payment := (ob -> 'suggestion' ->> 'transaction_id')::uuid;

  perform public.pay_obligation(rent, payment);
  select o into ob from jsonb_array_elements(public.household_obligations()) o
  where o ->> 'id' = rent::text;
  if (ob ->> 'next_due')::date <> public.obligation_due(today, 'monthly', 1)
    or (ob ->> 'last_paid_on')::date <> today then
    raise exception 'tras pagar el arriendo: %', ob;
  end if;
  if ob -> 'suggestion' is not null and (ob -> 'suggestion' ->> 'transaction_id')::uuid = payment then
    raise exception 'sugirió otra vez el movimiento ya usado';
  end if;

  -- El mismo movimiento no paga otra obligación.
  begin
    perform public.pay_obligation(soat, payment);
    raise exception 'un movimiento pagó dos obligaciones';
  exception when others then
    if sqlerrm <> 'not_payable' then raise; end if;
  end;

  -- Confirmar sin movimiento: la obligación única se archiva.
  perform public.pay_obligation(soat);
  select count(*) into n from jsonb_array_elements(public.household_obligations()) o
  where o ->> 'id' = soat::text;
  if n <> 0 then
    raise exception 'la obligación única sigue activa';
  end if;

  -- Editar la fecha vuelve a contar desde la nueva.
  perform public.save_obligation(rent, 'Arriendo', 160000000, 'housing',
    'monthly', today + 5, account);
  select o into ob from jsonb_array_elements(public.household_obligations()) o
  where o ->> 'id' = rent::text;
  if (ob ->> 'next_due')::date <> today + 5 or (ob ->> 'amount_cents')::bigint <> 160000000 then
    raise exception 'tras editar: %', ob;
  end if;

  perform public.archive_obligation(rent);
  if jsonb_array_length(public.household_obligations()) <> 0 then
    raise exception 'archivar no funcionó';
  end if;
end;
$$;

-- Otro hogar no ve presupuestos ni obligaciones.
do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c5';
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  if jsonb_array_length(public.budget_overview() -> 'lines') <> 0 then
    raise exception 'otro hogar ve presupuestos';
  end if;
  select count(*) into n from public.obligations;
  if n <> 0 then
    raise exception 'otro hogar ve % obligaciones', n;
  end if;
  begin
    perform public.category_spend(gen_random_uuid(), '2026-01-01', '2026-02-01');
    raise exception 'la app pudo llamar a category_spend';
  exception when insufficient_privilege then null;
  end;
end;
$$;

select 'Presupuestos y obligaciones: todo correcto' as resultado;

rollback;

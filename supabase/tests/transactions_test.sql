-- Prueba del núcleo financiero de la fase 2: saldo conciliado, resumen del
-- mes, idempotencia, devoluciones, anulaciones, clasificación automática,
-- aprendizaje por comercio y aislamiento entre hogares. Pegar en el SQL
-- Editor de Supabase después de aplicar las migraciones; lo deshace todo al
-- final (rollback). Si todo va bien devuelve una fila con
-- «Núcleo financiero: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a1', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c1', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a1';
  c constant uuid := '00000000-0000-4000-8000-0000000000c1';
  account uuid;
  other_account uuid;
  rent uuid;
  groceries uuid;
  again uuid;
  snap jsonb;
  today date := public.bogota_today();
  n int;
  cat text;
  how text;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');

  -- Cuenta con saldo inicial de $1.000.000.
  account := public.create_account('Ahorros', 'Banco', 'savings', 100000000);
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 100000000 then
    raise exception 'saldo inicial: %', snap ->> 'total_cents';
  end if;

  -- Gasto de $150.000: el saldo baja y el gasto del mes sube.
  groceries := public.create_manual_transaction(
    account, 'expense', 15000000, today, 'Compra ÉXITO Calle 80 #12', null,
    'mercado de la semana', 'clave-mercado-1');
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 85000000 then
    raise exception 'saldo tras gasto: %', snap ->> 'total_cents';
  end if;
  if (snap ->> 'expense_cents')::bigint <> 15000000 then
    raise exception 'gasto del mes: %', snap ->> 'expense_cents';
  end if;

  -- La misma clave no duplica.
  again := public.create_manual_transaction(
    account, 'expense', 15000000, today, 'Compra ÉXITO Calle 80 #12', null,
    '', 'clave-mercado-1');
  if again <> groceries then raise exception 'la clave duplicó el gasto'; end if;
  select count(*) into n from public.transactions;
  if n <> 1 then raise exception 'hay % movimientos, se esperaba 1', n; end if;

  -- Clasificación automática por palabra conocida.
  select t.category, t.classification::text into cat, how
  from public.household_transactions() t where t.id = groceries;
  if cat <> 'food' or how <> 'rule' then
    raise exception 'clasificación del Éxito: % (%)', cat, how;
  end if;

  -- Ingreso de $2.000.000 y devolución de $50.000.
  perform public.create_manual_transaction(
    account, 'income', 200000000, today, 'Pago de nómina', null, '',
    'clave-nomina-1');
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 285000000 then
    raise exception 'saldo tras ingreso: %', snap ->> 'total_cents';
  end if;
  if (snap ->> 'income_cents')::bigint <> 200000000 then
    raise exception 'ingreso del mes: %', snap ->> 'income_cents';
  end if;
  select t.category into cat from public.household_transactions() t
  where t.description = 'Pago de nómina';
  if cat <> 'salary' then raise exception 'nómina clasificada como %', cat; end if;

  -- Un gasto con categoría elegida por el hogar.
  rent := public.create_manual_transaction(
    account, 'expense', 120000000, today, 'Arriendo noviembre', 'housing', '',
    'clave-arriendo-1');
  begin
    perform public.create_manual_transaction(
      account, 'expense', 100, today, 'x', 'salary', '', 'clave-mala-1');
    raise exception 'aceptó una categoría de ingreso en un gasto';
  exception when others then
    if sqlerrm <> 'invalid_category' then raise; end if;
  end;
  begin
    perform public.create_manual_transaction(
      account, 'expense', 0, today, 'x', null, '', 'clave-mala-2');
    raise exception 'aceptó un importe cero';
  exception when others then
    if sqlerrm <> 'invalid_amount' then raise; end if;
  end;
  begin
    perform public.create_manual_transaction(
      account, 'expense', 100, today + 1, 'x', null, '', 'clave-mala-3');
    raise exception 'aceptó una fecha futura';
  exception when others then
    if sqlerrm <> 'invalid_date' then raise; end if;
  end;

  -- Anular el arriendo devuelve el saldo y no se puede anular dos veces.
  perform public.reverse_transaction(rent);
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 285000000 then
    raise exception 'saldo tras anular: %', snap ->> 'total_cents';
  end if;
  begin
    perform public.reverse_transaction(rent);
    raise exception 'anuló dos veces';
  exception when others then
    if sqlerrm <> 'not_reversible' then raise; end if;
  end;

  -- El hogar corrige la categoría del Éxito: aprende el comercio.
  perform public.annotate_transaction(groceries, 'restaurants', 'era almuerzo');
  perform public.create_manual_transaction(
    account, 'expense', 3000000, today, 'compra exito calle 80', null, '',
    'clave-mercado-2');
  select t.category, t.classification::text into cat, how
  from public.household_transactions() t
  where t.description = 'compra exito calle 80';
  if cat <> 'restaurants' or how <> 'history' then
    raise exception 'no aprendió el comercio: % (%)', cat, how;
  end if;
  select (e ->> 'cents')::bigint into n
  from jsonb_array_elements(public.financial_snapshot() -> 'expense_by_category') e
  where e ->> 'category' = 'restaurants';
  if n <> 18000000 then raise exception 'gasto en restaurantes: %', n; end if;

  -- Un saldo confirmado nuevo: lo registrado antes ya está incluido y solo
  -- se suma lo de después.
  perform public.record_balance(account, 500000000);
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 500000000 then
    raise exception 'saldo confirmado: %', snap ->> 'total_cents';
  end if;
  -- Pausa corta: algunos entornos de prueba tienen un reloj de poca
  -- resolución y el taxi quedaría con la misma hora que el saldo.
  perform pg_sleep(0.02);
  perform public.create_manual_transaction(
    account, 'expense', 1000000, today, 'Taxi', null, '', 'clave-taxi-1');
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 499000000 then
    raise exception 'saldo tras el confirmado: %', snap ->> 'total_cents';
  end if;

  -- C no ve ni toca nada del hogar A.
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  begin
    perform public.financial_snapshot();
    raise exception 'C sin hogar vio un resumen';
  exception when others then
    if sqlerrm <> 'not_a_member' then raise; end if;
  end;
  perform public.create_household('Hogar C');
  other_account := public.create_account('Efectivo', '', 'cash', 0);
  if (public.financial_snapshot() ->> 'total_cents')::bigint <> 0 then
    raise exception 'C ve el saldo de A';
  end if;
  select count(*) into n from public.transactions;
  if n <> 0 then raise exception 'C ve % movimientos de A', n; end if;
  select count(*) into n from public.household_transactions();
  if n <> 0 then raise exception 'C lista movimientos de A'; end if;
  select count(*) into n from public.classification_rules;
  if n <> 0 then raise exception 'C ve las reglas de A'; end if;
  begin
    perform public.create_manual_transaction(
      account, 'expense', 100, today, 'x', null, '', 'clave-intrusa-1');
    raise exception 'C registró en la cuenta de A';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
  begin
    perform public.annotate_transaction(groceries, 'food', '');
    raise exception 'C anotó un movimiento de A';
  exception when others then
    if sqlerrm <> 'transaction_not_found' then raise; end if;
  end;
  begin
    perform public.reverse_transaction(groceries);
    raise exception 'C anuló un movimiento de A';
  exception when others then
    if sqlerrm <> 'transaction_not_found' then raise; end if;
  end;
  begin
    insert into public.transactions (
      household_id, account_id, source, idempotency_key, amount_cents, type,
      direction, occurred_on
    ) values (
      (select household_id from public.household_members where user_id = c),
      other_account, 'manual', 'directo', 100, 'expense', 'out', today
    );
    raise exception 'C insertó un movimiento sin las funciones';
  exception when insufficient_privilege then null;
  end;
end;
$$;

-- Solo se llega aquí si no falló nada.
select 'Núcleo financiero: todo correcto' as resultado;

rollback;

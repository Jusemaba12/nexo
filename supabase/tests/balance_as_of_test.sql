-- Prueba del saldo confirmado con fecha (ADR-023): un saldo inicial
-- escrito hoy deja fuera los movimientos anteriores; al fecharlo, los
-- movimientos desde esa fecha descuentan de su cuenta (gastos), suman
-- (ingresos), siguen al cambiar de cuenta y vuelven al anularse; los saldos
-- posteriores quedan reemplazados sin borrarse; transferencias y préstamos
-- no cambian. Pegar en el SQL Editor después de aplicar las migraciones; lo
-- deshace todo al final. Si todo va bien devuelve una fila con «Saldo con
-- fecha: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000ad', 'a@nexo.test');

create temporary table asof_test (name text primary key, value text) on commit drop;
grant all on asof_test to authenticated;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ad';
  today date := public.bogota_today();
  budget uuid;
  savings uuid;
  other uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  budget := public.create_account('Presupuesto', 'Banco', 'savings', 200000000,
    null, 'monthly_budget');
  savings := public.create_account('Ahorros', 'Banco', 'savings', 500000000,
    null, 'savings');
  other := public.create_account('Efectivo', '', 'cash', 30000000, null, 'other');
  perform pg_sleep(0.02);

  -- Gastos e ingresos de días anteriores, registrados después del saldo.
  perform public.create_manual_transaction(budget, 'expense', 20000000,
    today - 10, 'Mercado', 'food', '', 'asof-mercado-1');
  perform public.create_manual_transaction(savings, 'expense', 30000000,
    today - 8, 'Compra', 'shopping', '', 'asof-compra-01');
  perform public.create_manual_transaction(budget, 'expense', 10000000,
    today - 5, 'Transporte', 'transport', '', 'asof-transp-01');
  perform public.create_manual_transaction(other, 'expense', 5000000,
    today - 3, 'Almuerzo', 'restaurants', '', 'asof-almuerzo');
  perform public.create_manual_transaction(savings, 'income', 10000000,
    today - 2, 'Intereses', 'other_income', '', 'asof-interes-1');
  insert into asof_test values ('budget', budget), ('savings', savings),
    ('other', other);
end;
$$;

-- Con el saldo de hoy, todo eso se da por incluido (el error que se veía).
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ad';
  snap jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  snap := public.financial_snapshot();
  if (snap ->> 'total_cents')::bigint <> 730000000 then
    raise exception 'antes de fechar, los saldos no cambian: %', snap ->> 'total_cents';
  end if;
end;
$$;

-- Fechar el saldo inicial: ahora sí descuentan y suman.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ad';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from asof_test where name = 'budget');
  savings uuid := (select value::uuid from asof_test where name = 'savings');
  other uuid := (select value::uuid from asof_test where name = 'other');
  snap jsonb;
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.record_balance(budget, 200000000, today - 30);
  perform public.record_balance(savings, 500000000, today - 30);
  -- El día del saldo cuenta: el almuerzo de hace 3 días entra.
  perform public.record_balance(other, 30000000, today - 3);
  snap := public.financial_snapshot();
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint) into bal
  from jsonb_array_elements(snap -> 'accounts') x;
  if (bal ->> 'Presupuesto')::bigint <> 170000000
      or (bal ->> 'Ahorros')::bigint <> 480000000
      or (bal ->> 'Efectivo')::bigint <> 25000000 then
    raise exception 'saldos fechados: %', bal;
  end if;
  -- El presupuesto ve sus 300.000 y el disponible parte de 1.700.000.
  if (public.available_money() ->> 'balance_cents')::bigint <> 170000000 then
    raise exception 'disponible: %', public.available_money();
  end if;

  -- Fecha futura no.
  begin
    perform public.record_balance(budget, 1, today + 1);
    raise exception 'aceptó una fecha futura';
  exception when others then
    if sqlerrm <> 'invalid_date' then raise; end if;
  end;
end;
$$;

-- Los saldos de hoy quedaron reemplazados, no borrados.
do $$
declare
  budget uuid := (select value::uuid from asof_test where name = 'budget');
  n int;
begin
  select count(*) into n from public.balance_snapshots s
  where s.account_id = budget and s.superseded_at is not null;
  if n <> 1 then
    raise exception 'el saldo de hoy debe quedar reemplazado: %', n;
  end if;
  select count(*) into n from public.balance_snapshots s where s.account_id = budget;
  if n <> 2 then
    raise exception 'no se debe borrar ningún saldo: %', n;
  end if;
  select count(*) into n from public.audit_logs l
  where l.action = 'balance_recorded' and (l.details ->> 'replaced')::int = 1;
  if n <> 3 then
    raise exception 'auditoría de reemplazos: %', n;
  end if;
end;
$$;

-- Cambiar de cuenta, anular, transferir y prestar.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ad';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from asof_test where name = 'budget');
  savings uuid := (select value::uuid from asof_test where name = 'savings');
  compra uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:asof-compra-01');
  mercado uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:asof-mercado-1');
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  -- La compra pasa de Ahorros al presupuesto.
  perform public.edit_transaction(compra, budget, 30000000, today - 8, 'Compra');
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint) into bal
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
  if (bal ->> 'Presupuesto')::bigint <> 140000000
      or (bal ->> 'Ahorros')::bigint <> 510000000 then
    raise exception 'cambiar de cuenta: %', bal;
  end if;
  -- Anular el mercado lo devuelve.
  perform public.reverse_transaction(mercado);
  -- Transferencia y préstamo como siempre.
  perform public.create_transfer(savings, budget, 10000000, today, 'Paso', '',
    'asof-transf-01');
  perform public.create_loan('Pedro', 5000000, budget, today, null, 'Préstamo',
    '', 'asof-loan-001');
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint) into bal
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
  if (bal ->> 'Presupuesto')::bigint <> 165000000
      or (bal ->> 'Ahorros')::bigint <> 500000000 then
    raise exception 'anular, transferir y prestar: %', bal;
  end if;
  if (public.financial_snapshot() ->> 'income_cents')::bigint
      <> (case when date_trunc('month', today - 2) = date_trunc('month', today)
          then 10000000 else 0 end) then
    raise exception 'transferencia o préstamo contó como ingreso';
  end if;

  -- Un saldo de hoy vuelve a mandar desde ahora, sin reemplazar nada.
  perform public.record_balance(budget, 100000000);
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint) into bal
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
  if (bal ->> 'Presupuesto')::bigint <> 100000000 then
    raise exception 'saldo de hoy: %', bal;
  end if;
end;
$$;

select 'Saldo con fecha: todo correcto' as resultado;

rollback;

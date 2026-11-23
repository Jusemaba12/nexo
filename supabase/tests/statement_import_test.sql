-- Prueba de importar extractos: crea los movimientos del mes anterior,
-- importarlo otra vez no duplica, lo que ya estaba registrado se concilia,
-- el saldo de cierre solo manda si es el más reciente (sin contar dos veces
-- el 4x1000 del último día) y no se puede importar en una cuenta de otro
-- hogar. Pegar en el SQL Editor después de aplicar las migraciones; lo
-- deshace todo al final. Si todo va bien devuelve una fila con «Extractos:
-- todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a4', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c4', 'c@nexo.test');

create temporary table stmt_test (name text primary key, value text)
  on commit drop;
grant all on stmt_test to authenticated;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a4';
  nu uuid;
  nequi uuid;
  first_day date := (date_trunc('month', public.bogota_today()) - interval '1 month')::date;
  last_day date := (date_trunc('month', public.bogota_today()) - interval '1 day')::date;
  movements jsonb;
  r jsonb;
  snap jsonb;
  balance bigint;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  nu := public.create_account('Nu', 'Nu', 'savings', 100000000);
  nequi := public.create_account('Nequi', 'Nequi', 'savings', 0);
  insert into stmt_test values ('nu', nu);

  -- Un gasto registrado a mano que también sale en el extracto.
  perform public.create_manual_transaction(
    nu, 'expense', 2000000, first_day + 9, 'Mercado', null, '', 'clave-mercado-ext');

  movements := jsonb_build_array(
    jsonb_build_object('key', 'k1', 'date', first_day + 4, 'description',
      'Recibiste de Persona Uno', 'amount_cents', 25000000, 'direction', 'in'),
    jsonb_build_object('key', 'k2', 'date', first_day + 9, 'description',
      'Enviaste a Tienda', 'amount_cents', 2000000, 'direction', 'out'),
    jsonb_build_object('key', 'k3', 'date', first_day + 9, 'description',
      'Enviaste a Persona Dos', 'amount_cents', 3000000, 'direction', 'out'),
    jsonb_build_object('key', 'tax', 'date', last_day, 'description',
      'Impuesto del 4x1000', 'amount_cents', 20000, 'direction', 'out'),
    jsonb_build_object('key', 'yield', 'date', last_day, 'description',
      'Rendimientos', 'amount_cents', 620, 'direction', 'in'));

  r := public.import_statement(nu, 'nu', first_day, last_day, 50000000, movements);
  if (r ->> 'created')::int <> 4 or (r ->> 'matched')::int <> 1 then
    raise exception 'primera importación: %', r;
  end if;
  select count(*) into n from public.transactions t
  where t.account_id = nu and t.source = 'statement_import' and t.occurred_at is not null;
  if n <> 4 then
    raise exception 'movimientos del extracto: %', n;
  end if;

  r := public.import_statement(nu, 'nu', first_day, last_day, 50000000, movements);
  if (r ->> 'created')::int <> 0 or (r ->> 'repeated')::int <> 4 then
    raise exception 'el mismo extracto se importó dos veces: %', r;
  end if;

  -- El saldo de hoy (al crear la cuenta) es más reciente que el cierre del
  -- extracto: sigue mandando y lo del mes pasado no lo cambia.
  snap := public.financial_snapshot();
  select (e ->> 'balance_cents')::bigint into balance
  from jsonb_array_elements(snap -> 'accounts') e where e ->> 'id' = nu::text;
  if balance <> 100000000 then
    raise exception 'el extracto viejo cambió el saldo de hoy: %', balance;
  end if;
  -- Pero sí cuenta en el mes pasado: 250.000 + 6,20 de ingresos y
  -- 20.000 + 30.000 + 200 de gastos.
  if (snap ->> 'previous_income_cents')::bigint <> 25000620
    or (snap ->> 'previous_expense_cents')::bigint <> 5020000 then
    raise exception 'mes pasado: % / %', snap ->> 'previous_income_cents',
      snap ->> 'previous_expense_cents';
  end if;

  -- Validaciones.
  begin
    perform public.import_statement(nu, 'nu', first_day, last_day, 0,
      jsonb_build_array(jsonb_build_object('key', 'x', 'date', last_day + 40,
        'description', 'Fuera del período', 'amount_cents', 100, 'direction', 'in')));
    raise exception 'aceptó un movimiento fuera del período';
  exception when others then
    if sqlerrm <> 'invalid_statement' then raise; end if;
  end;
  begin
    perform public.import_statement(nu, 'nu', first_day, last_day, 0,
      jsonb_build_array(jsonb_build_object('key', 'x', 'date', first_day,
        'description', 'Negativo', 'amount_cents', -5, 'direction', 'in')));
    raise exception 'aceptó un valor negativo';
  exception when others then
    if sqlerrm <> 'invalid_statement' then raise; end if;
  end;
  begin
    perform public.import_statement(nu, 'nu', public.bogota_today(),
      public.bogota_today() + 1, 0, '[]'::jsonb);
    raise exception 'aceptó un período futuro';
  exception when others then
    if sqlerrm <> 'invalid_date' then raise; end if;
  end;

  -- Con un saldo confirmado anterior al extracto, el cierre del extracto
  -- pasa a mandar: el 4x1000 y los rendimientos del último día ya están en
  -- él y no se suman otra vez.
  reset role;
  update public.balance_snapshots set recorded_at = first_day - 10
  where account_id = nequi;
  set local role authenticated;
  r := public.import_statement(nequi, 'nu', first_day, last_day, 7000000,
    jsonb_build_array(
      jsonb_build_object('key', 'k1', 'date', first_day + 2, 'description',
        'Recibiste de Persona Uno', 'amount_cents', 7020000, 'direction', 'in'),
      jsonb_build_object('key', 'tax', 'date', last_day, 'description',
        'Impuesto del 4x1000', 'amount_cents', 20000, 'direction', 'out')));
  snap := public.financial_snapshot();
  select (e ->> 'balance_cents')::bigint into balance
  from jsonb_array_elements(snap -> 'accounts') e where e ->> 'id' = nequi::text;
  if balance <> 7000000 then
    raise exception 'saldo tras un extracto más reciente: %', balance;
  end if;
end;
$$;

-- Otro hogar no puede importar en esa cuenta.
do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000c4';
  nu uuid := (select value from stmt_test where name = 'nu')::uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  begin
    perform public.import_statement(nu, 'nu', '2026-01-01', '2026-01-31', 0, '[]'::jsonb);
    raise exception 'importó en una cuenta de otro hogar';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
end;
$$;

select 'Extractos: todo correcto' as resultado;

rollback;

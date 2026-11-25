-- Prueba de la categoría de las cuentas: crear con categoría, editar
-- nombre, banco y categoría sin tocar saldo ni movimientos, el nombre
-- propio solo vale en «otra», las categorías desconocidas se rechazan y
-- otro hogar no puede editar. Pegar en el SQL Editor después de aplicar las
-- migraciones; lo deshace todo al final. Si todo va bien devuelve una fila
-- con «Categorías de cuentas: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000aa', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000ca', 'c@nexo.test');

create temporary table cat_test (name text primary key, value text) on commit drop;
grant all on cat_test to authenticated;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000aa';
  today date := public.bogota_today();
  budget uuid;
  other uuid;
  legacy uuid;
  acc jsonb;
  before_balance bigint;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');

  budget := public.create_account('Gastos', 'Banco', 'savings', 100000000,
    null, 'monthly_budget', 'no aplica');
  other := public.create_account('Viajes', 'Banco', 'savings', 5000000,
    null, 'other', '  Viajes  ');
  -- Una llamada de antes (sin categoría) sigue funcionando.
  legacy := public.create_account('Efectivo', '', 'cash', 0);
  perform public.create_manual_transaction(budget, 'expense', 2000000, today,
    'Mercado', 'food', '', 'clave-mercado-cat');

  acc := (select x from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
    where x ->> 'id' = budget::text);
  if acc ->> 'category' <> 'monthly_budget' or acc ->> 'category_label' <> '' then
    raise exception 'categoría al crear: %', acc;
  end if;
  acc := (select x from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
    where x ->> 'id' = other::text);
  if acc ->> 'category' <> 'other' or acc ->> 'category_label' <> 'Viajes' then
    raise exception 'nombre propio: %', acc;
  end if;
  acc := (select x from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
    where x ->> 'id' = legacy::text);
  if acc ->> 'category' <> 'other' then
    raise exception 'cuenta sin categoría: %', acc;
  end if;

  -- Editar no cambia el saldo ni los movimientos.
  before_balance := (select (x ->> 'balance_cents')::bigint
    from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
    where x ->> 'id' = budget::text);
  perform public.update_account(budget, 'Ahorro casa', 'Nu', 'savings', '');
  acc := (select x from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
    where x ->> 'id' = budget::text);
  select count(*) into n from public.transactions where account_id = budget;
  if acc ->> 'name' <> 'Ahorro casa' or acc ->> 'institution' <> 'Nu'
    or acc ->> 'category' <> 'savings'
    or (acc ->> 'balance_cents')::bigint <> before_balance
    or n <> 1
    or jsonb_array_length(public.financial_snapshot() -> 'accounts') <> 3 then
    raise exception 'editar la cuenta: % (saldo antes %, movimientos %)',
      acc, before_balance, n;
  end if;
  if not exists (select 1 from public.audit_logs
      where action = 'account_updated'
        and details -> 'before' ->> 'category' = 'monthly_budget') then
    raise exception 'editar no quedó en el registro';
  end if;

  begin
    perform public.update_account(budget, 'Ahorro casa', 'Nu', 'loans', '');
    raise exception 'aceptó una categoría desconocida';
  exception when others then
    if sqlerrm <> 'invalid_account_category' then raise; end if;
  end;
  begin
    perform public.update_account(budget, '   ', 'Nu', 'savings', '');
    raise exception 'aceptó un nombre vacío';
  exception when others then
    if sqlerrm <> 'invalid_name' then raise; end if;
  end;
  begin
    perform public.create_account('X', '', 'savings', 0, null, 'other',
      repeat('a', 31));
    raise exception 'aceptó un nombre de categoría largo';
  exception when others then
    if sqlerrm <> 'invalid_account_category' then raise; end if;
  end;
  insert into cat_test values ('account', budget);
end;
$$;

do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000ca';
  account uuid := (select value from cat_test where name = 'account')::uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  begin
    perform public.update_account(account, 'Mía', '', 'other', '');
    raise exception 'otro hogar editó una cuenta';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
end;
$$;

select 'Categorías de cuentas: todo correcto' as resultado;

rollback;

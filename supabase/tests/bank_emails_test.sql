-- Prueba de los correos del banco: una alerta con la clave correcta crea un
-- movimiento en la cuenta de esos dígitos, repetirla no duplica, lo que no
-- se lee o no tiene cuenta va a revisión, asignar la cuenta aprende los
-- dígitos, una clave revocada o de otro hogar no sirve, el saldo usa la hora
-- exacta y «fue entre nuestras cuentas» deja una transferencia. Pegar en el
-- SQL Editor después de aplicar las migraciones; lo deshace todo al final.
-- Si todo va bien devuelve una fila con «Correos del banco: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a3', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c3', 'c@nexo.test');

create temporary table bank_test (name text primary key, value text)
  on commit drop;
grant all on bank_test to authenticated, service_role;

-- Persona A: hogar, cuentas y clave del script.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a3';
  ahorros uuid;
  nu uuid;
  plain text;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  ahorros := public.create_account('Bancolombia', 'Bancolombia', 'savings', 100000000);
  nu := public.create_account('Nu', 'Nu', 'savings', 50000000);
  perform public.set_account_digits(ahorros, array['1234', '5678', '1234']);
  begin
    perform public.set_account_digits(nu, array['5678']);
    raise exception 'aceptó dígitos de otra cuenta';
  exception when others then
    if sqlerrm <> 'digits_in_use' then raise; end if;
  end;
  begin
    perform public.set_account_digits(nu, array['12a4']);
    raise exception 'aceptó dígitos inválidos';
  exception when others then
    if sqlerrm <> 'invalid_digits' then raise; end if;
  end;
  plain := public.create_email_sync_key();
  if plain !~ '^nexo_[0-9a-f]{48}$' then
    raise exception 'clave con otro formato: %', plain;
  end if;
  if not (public.email_sync_status() ->> 'has_key')::boolean then
    raise exception 'el estado no ve la clave';
  end if;
  insert into bank_test values ('ahorros', ahorros), ('nu', nu),
    ('hash', encode(extensions.digest(plain, 'sha256'), 'hex'));
  perform pg_sleep(0.02);
end;
$$;

-- La app no puede llamar a ingest_bank_email ni leer las claves.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a3';
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  begin
    perform public.ingest_bank_email('x', 'm', 's', now(), '', null);
    raise exception 'la app pudo llamar a ingest_bank_email';
  exception when insufficient_privilege then null;
  end;
  begin
    select count(*) into n from public.email_sync_keys;
    raise exception 'la app pudo leer las claves';
  exception when insufficient_privilege then null;
  end;
end;
$$;

-- bank-ingest con la clave: compra con débito, repetida, sin leer, sin
-- cuenta y pago de nómina (solo dice «AHORROS»).
do $$
declare
  hash text := (select value from bank_test where name = 'hash');
  ahorros uuid := (select value from bank_test where name = 'ahorros')::uuid;
  r jsonb;
  purchase jsonb := jsonb_build_object(
    'bank', 'bancolombia', 'kind', 'purchase', 'direction', 'out',
    'amount_cents', 4590000,
    'occurred_at', to_char(clock_timestamp() at time zone 'America/Bogota',
      'YYYY-MM-DD"T"HH24:MI:SS.US') || '-05:00',
    'account_digits', null, 'card_digits', '5678', 'account_type', null,
    'counterparty', 'TIENDAS ARA', 'description', 'TIENDAS ARA');
begin
  -- Pausas cortas: la prueba compara horas exactas y el reloj de algunos
  -- entornos de prueba tiene poca resolución.
  perform pg_sleep(0.02);
  set local role service_role;
  begin
    perform public.ingest_bank_email(repeat('0', 64), 'm0', 's', now(), '', purchase);
    raise exception 'aceptó una clave que no existe';
  exception when others then
    if sqlerrm <> 'invalid_key' then raise; end if;
  end;

  r := public.ingest_bank_email(hash, 'msg-1', 'alertas@banco', now(),
    'Compraste $45.900,00 en TIENDAS ARA', purchase);
  if r ->> 'status' <> 'posted' or r ->> 'transaction_id' is null then
    raise exception 'la compra no se registró: %', r;
  end if;
  insert into bank_test values ('purchase', r ->> 'transaction_id');

  r := public.ingest_bank_email(hash, 'msg-1', 'alertas@banco', now(), '', purchase);
  if not (r ->> 'duplicate')::boolean then
    raise exception 'el mismo correo entró dos veces: %', r;
  end if;

  r := public.ingest_bank_email(hash, 'msg-2', 'alertas@banco', now(),
    'Tu clave dinámica es 000000', null);
  if r ->> 'status' <> 'unparsed' then
    raise exception 'un correo sin leer no fue a revisión: %', r;
  end if;

  r := public.ingest_bank_email(hash, 'msg-3', 'alertas@banco', now(), 'Transferiste',
    purchase || jsonb_build_object('card_digits', null, 'account_digits', '9999',
      'kind', 'transfer_out', 'counterparty', '*3001234567',
      'description', 'Transferencia a *3001234567', 'amount_cents', 2500000));
  if r ->> 'status' <> 'no_account' then
    raise exception 'dígitos desconocidos no fueron a revisión: %', r;
  end if;

  -- Un importe que no es un entero positivo no se acepta como leído.
  r := public.ingest_bank_email(hash, 'msg-4', 'alertas@banco', now(), '',
    purchase || '{"amount_cents": -5}'::jsonb);
  if r ->> 'status' <> 'unparsed' then
    raise exception 'aceptó un importe negativo: %', r;
  end if;

  r := public.ingest_bank_email(hash, 'msg-5', 'alertas@banco', now(), 'Recibiste un pago',
    purchase || jsonb_build_object('card_digits', null, 'account_type', 'savings',
      'kind', 'payment_in', 'direction', 'in', 'amount_cents', 350000000,
      'counterparty', 'EMPRESA EJEMPLO', 'description', 'Pago de EMPRESA EJEMPLO'));
  -- Nu no tiene dígitos: la única cuenta de ahorros con dígitos es Bancolombia.
  if r ->> 'status' <> 'posted' then
    raise exception 'el pago de nómina no encontró la cuenta: %', r;
  end if;
  if (select t.account_id from public.transactions t
      where t.id = (r ->> 'transaction_id')::uuid) <> ahorros then
    raise exception 'el pago fue a otra cuenta';
  end if;
end;
$$;

-- La app: movimientos, saldo con la hora exacta, bandeja y aprender dígitos.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a3';
  ahorros uuid := (select value from bank_test where name = 'ahorros')::uuid;
  nu uuid := (select value from bank_test where name = 'nu')::uuid;
  purchase uuid := (select value from bank_test where name = 'purchase')::uuid;
  snap jsonb;
  status jsonb;
  pending_id uuid;
  tx public.transactions;
  balance bigint;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);

  select * into tx from public.transactions t where t.id = purchase;
  if tx.source <> 'email_alert' or tx.type <> 'expense' or tx.amount_cents <> 4590000
    or tx.occurred_at is null or tx.merchant_normalized <> 'tiendas ara' then
    raise exception 'movimiento del correo mal guardado: %', row_to_json(tx);
  end if;

  -- 1.000.000 − 45.900 + 3.500.000 = 4.454.100.
  snap := public.financial_snapshot();
  select (e ->> 'balance_cents')::bigint into balance
  from jsonb_array_elements(snap -> 'accounts') e where e ->> 'id' = ahorros::text;
  if balance <> 445410000 then
    raise exception 'saldo con correos: %', balance;
  end if;
  if not exists (
    select 1 from jsonb_array_elements(snap -> 'accounts') e
    where e ->> 'id' = ahorros::text and e -> 'match_digits' = '["1234", "5678"]'::jsonb
  ) then
    raise exception 'el resumen no trae los dígitos';
  end if;

  -- Confirmar el saldo y luego recibir una alerta atrasada de un movimiento
  -- anterior: ese saldo ya la incluía y no se suma. Una alerta posterior sí.
  perform pg_sleep(0.02);
  perform public.record_balance(ahorros, 445410000);
  perform pg_sleep(0.02);
  reset role;
  set local role service_role;
  perform public.ingest_bank_email(
    (select value from bank_test where name = 'hash'), 'msg-6', 'alertas@banco',
    now(), 'Compraste', jsonb_build_object(
      'kind', 'purchase', 'direction', 'out', 'amount_cents', 1000000,
      'occurred_at', to_char((now() - interval '1 hour') at time zone 'America/Bogota',
        'YYYY-MM-DD"T"HH24:MI:SS') || '-05:00',
      'card_digits', '5678', 'counterparty', 'ANTES', 'description', 'ANTES'));
  perform public.ingest_bank_email(
    (select value from bank_test where name = 'hash'), 'msg-7', 'alertas@banco',
    now(), 'Compraste', jsonb_build_object(
      'kind', 'purchase', 'direction', 'out', 'amount_cents', 2000000,
      'occurred_at', to_char(clock_timestamp() at time zone 'America/Bogota',
        'YYYY-MM-DD"T"HH24:MI:SS.US') || '-05:00',
      'card_digits', '5678', 'counterparty', 'DESPUES', 'description', 'DESPUES'));
  reset role;
  set local role authenticated;
  snap := public.financial_snapshot();
  select (e ->> 'balance_cents')::bigint into balance
  from jsonb_array_elements(snap -> 'accounts') e where e ->> 'id' = ahorros::text;
  if balance <> 443410000 then
    raise exception 'saldo tras alertas antes y después del confirmado: %', balance;
  end if;

  status := public.email_sync_status();
  if (status ->> 'pending')::int <> 3 or status ->> 'last_email_at' is null then
    raise exception 'estado: %', status;
  end if;

  select e.id into pending_id from public.pending_bank_emails() e
  where e.status = 'no_account';
  perform public.resolve_bank_email(pending_id, nu);
  if not exists (
    select 1 from public.financial_accounts f
    where f.id = nu and '9999' = any(f.match_digits)
  ) then
    raise exception 'no aprendió los dígitos del correo';
  end if;
  begin
    perform public.resolve_bank_email(pending_id, nu);
    raise exception 'resolvió dos veces el mismo correo';
  exception when others then
    if sqlerrm <> 'not_pending' then raise; end if;
  end;

  select e.id into pending_id from public.pending_bank_emails() e
  where e.status = 'unparsed' limit 1;
  perform public.ignore_bank_email(pending_id);
  select count(*) into n from public.pending_bank_emails();
  if n <> 1 then
    raise exception 'quedan % por revisar', n;
  end if;
end;
$$;

-- «Fue entre nuestras cuentas»: el pago de nómina era plata de Nu.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a3';
  ahorros uuid := (select value from bank_test where name = 'ahorros')::uuid;
  nu uuid := (select value from bank_test where name = 'nu')::uuid;
  income uuid;
  transfer uuid;
  snap jsonb;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  select t.id into income from public.transactions t
  where t.type = 'income' and t.status = 'posted';

  begin
    perform public.convert_to_transfer(income, ahorros);
    raise exception 'convirtió hacia la misma cuenta';
  exception when others then
    if sqlerrm <> 'same_account' then raise; end if;
  end;

  transfer := public.convert_to_transfer(income, nu);
  select count(*) into n from public.transactions t
  where t.transfer_id = transfer and t.status = 'posted';
  if n <> 2 then
    raise exception 'la transferencia tiene % partes', n;
  end if;
  if (select status from public.transactions where id = income) <> 'reversed' then
    raise exception 'el ingreso original sigue contando';
  end if;
  snap := public.financial_snapshot();
  if (snap ->> 'income_cents')::bigint <> 0 then
    raise exception 'la transferencia cuenta como ingreso: %', snap ->> 'income_cents';
  end if;
  begin
    perform public.convert_to_transfer(income, nu);
    raise exception 'convirtió dos veces';
  exception when others then
    if sqlerrm <> 'not_convertible' then raise; end if;
  end;
end;
$$;

-- Otro hogar no ve los correos; una clave revocada deja de servir.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a3';
  c constant uuid := '00000000-0000-4000-8000-0000000000c3';
  hash text := (select value from bank_test where name = 'hash');
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  select count(*) into n from public.bank_emails;
  if n <> 0 then
    raise exception 'otro hogar ve % correos', n;
  end if;
  select count(*) into n from public.pending_bank_emails();
  if n <> 0 then
    raise exception 'otro hogar ve la bandeja';
  end if;

  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.revoke_email_sync_key();

  set local role service_role;
  begin
    perform public.ingest_bank_email(hash, 'msg-9', 's', now(), '', null);
    raise exception 'una clave revocada sirvió';
  exception when others then
    if sqlerrm <> 'invalid_key' then raise; end if;
  end;
end;
$$;

select 'Correos del banco: todo correcto' as resultado;

rollback;

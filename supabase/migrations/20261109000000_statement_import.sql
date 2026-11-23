-- NEXO: importar extractos (especificación §12.2, ADR-002 fuente 2).
--
-- La función `statement-import` lee el PDF y devuelve una vista previa; si el
-- hogar la confirma, la app llama a import_statement con los movimientos.
-- Cada movimiento lleva una clave estable dentro del extracto, así que
-- importar el mismo extracto dos veces no duplica nada. Un movimiento que ya
-- estaba registrado (a mano o por correo) el mismo día, por el mismo valor y
-- en el mismo sentido se concilia en vez de sumarse.

-- Errores nuevos: invalid_statement.
create function public.import_statement(
  p_account_id uuid,
  p_bank text,
  p_period_start date,
  p_period_end date,
  p_closing_cents bigint,
  p_movements jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
  m jsonb;
  v_key text;
  v_day date;
  v_amount bigint;
  v_direction public.transaction_direction;
  v_description text;
  v_merchant text;
  auto_category text;
  auto_how public.classification_status;
  matched_ids uuid[] := '{}';
  existing uuid;
  created int := 0;
  matched int := 0;
  repeated int := 0;
  period_close timestamptz;
begin
  if p_bank is distinct from 'nu' or p_period_start is null or p_period_end is null
    or p_period_start > p_period_end or p_period_end - p_period_start > 31
    or jsonb_typeof(p_movements) is distinct from 'array'
    or jsonb_array_length(p_movements) > 500 or p_closing_cents is null then
    raise exception 'invalid_statement';
  end if;
  if p_period_end > public.bogota_today() then
    raise exception 'invalid_date';
  end if;

  -- Validar todo antes de escribir nada.
  for m in select * from jsonb_array_elements(p_movements) loop
    if jsonb_typeof(m -> 'amount_cents') is distinct from 'number'
      or (m ->> 'amount_cents') !~ '^[1-9][0-9]{0,15}$'
      or m ->> 'direction' not in ('in', 'out')
      or char_length(coalesce(m ->> 'key', '')) not between 1 and 300
      or char_length(coalesce(m ->> 'description', '')) > 200
      or (m ->> 'date') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
      or (m ->> 'date')::date not between p_period_start and p_period_end then
      raise exception 'invalid_statement';
    end if;
  end loop;

  for m in select * from jsonb_array_elements(p_movements) loop
    v_key := 'stmt:' || account.id || ':' || (m ->> 'key');
    v_day := (m ->> 'date')::date;
    v_amount := (m ->> 'amount_cents')::bigint;
    v_direction := (m ->> 'direction')::public.transaction_direction;
    v_description := trim(m ->> 'description');

    if exists (
      select 1 from public.transactions t
      where t.household_id = account.household_id and t.idempotency_key = v_key
    ) then
      repeated := repeated + 1;
      continue;
    end if;

    -- Conciliar con lo que ya estaba (a mano o por correo).
    select t.id into existing from public.transactions t
    where t.account_id = account.id and t.status = 'posted'
      and t.source <> 'statement_import' and t.occurred_on = v_day
      and t.amount_cents = v_amount and t.direction = v_direction
      and t.type in ('income', 'expense', 'transfer')
      and not (t.id = any(matched_ids))
    order by t.created_at
    limit 1;
    if existing is not null then
      matched_ids := matched_ids || existing;
      matched := matched + 1;
      continue;
    end if;

    v_merchant := public.normalize_merchant(
      regexp_replace(v_description, '^(Recibiste de|Enviaste a) ', '', 'i'));
    select c.category, c.classification into auto_category, auto_how
    from public.classify_merchant(account.household_id, v_merchant, v_direction) c;

    -- Mediodía del día del movimiento: va antes del saldo de cierre del
    -- extracto (fin del último día), que ya lo incluye.
    insert into public.transactions (
      household_id, account_id, source, idempotency_key, description_original,
      merchant_normalized, amount_cents, type, direction, occurred_on,
      occurred_at, category, classification, created_by
    ) values (
      account.household_id, account.id, 'statement_import', v_key, v_description,
      v_merchant, v_amount,
      case v_direction when 'in' then 'income' else 'expense' end::public.transaction_type,
      v_direction, v_day, (v_day + time '12:00') at time zone 'America/Bogota',
      auto_category, coalesce(auto_how, 'unclassified'), uid
    );
    created := created + 1;
  end loop;

  -- Saldo confirmado al cierre del período. Si ya hay uno más reciente (lo
  -- confirmó el hogar después), ese sigue mandando.
  period_close := ((p_period_end + 1)::timestamp at time zone 'America/Bogota')
    - interval '1 millisecond';
  if not exists (
    select 1 from public.balance_snapshots s
    where s.account_id = account.id and s.recorded_at = period_close
  ) then
    insert into public.balance_snapshots
      (household_id, account_id, balance_cents, recorded_at, source, created_by)
    values (account.household_id, account.id, p_closing_cents, period_close,
      'statement', uid);
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'statement_imported', jsonb_build_object(
    'account_id', account.id, 'bank', p_bank, 'period_end', p_period_end,
    'created', created, 'matched', matched, 'repeated', repeated
  ));
  return jsonb_build_object('created', created, 'matched', matched,
    'repeated', repeated);
end;
$$;

revoke execute on function public.import_statement(uuid, text, date, date, bigint, jsonb)
  from public, anon;
grant execute on function public.import_statement(uuid, text, date, date, bigint, jsonb)
  to authenticated;

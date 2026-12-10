-- NEXO, gestión de movimientos (ADR-026): hora, eliminar y dividir.
--
-- Aplicar después de 20261209000000_loan_repayment_origin.sql.
--
-- 1. Hora: la lista trae occurred_at (la hora real que da el banco) y se
--    ordena por día y hora; sin hora, por la hora de registro. La app solo
--    muestra una hora si es del mismo día del movimiento: no se inventa.
-- 2. Eliminar (delete_transaction): el movimiento deja de contar (anulado)
--    y sale del historial (deleted_at), pero no se borra: queda auditado y
--    lo del banco no vuelve a entrar al sincronizar. Elimina el grupo entero
--    (las dos puntas de una transferencia, todas las partes de un movimiento
--    dividido). Los de un préstamo se corrigen desde el préstamo. Si pagó un
--    pago fijo, el pago vuelve a pendiente (si fue el último); si es un
--    ingreso con reparto propuesto, el reparto se descarta; con reparto
--    aprobado no se elimina.
-- 3. Dividir (split_transaction): un ingreso o gasto se reparte entre
--    varias cuentas. Cada parte es un movimiento de su cuenta con el mismo
--    split_id, así saldos, presupuesto mensual (solo las partes de sus
--    cuentas), categorías y estadísticas suman cada parte una sola vez. El
--    original queda anulado con ese split_id (no se borra); dividir otra
--    vez reemplaza las partes. Las partes no cambian de valor ni de fecha
--    sueltas.
-- 4. Transferencia con varios orígenes (create_transfer_multi): varias
--    salidas y una entrada con el mismo transfer_id; la entrada es la suma.

alter table public.transactions
  add column split_id uuid,
  add column deleted_at timestamptz,
  add column deleted_by uuid references auth.users on delete set null;

create index transactions_split on public.transactions (split_id)
  where split_id is not null;

-- Las partes de un movimiento dividido no cambian de valor ni de fecha
-- sueltas: se vuelve a dividir.
create function public.guard_split_parts()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if old.split_id is not null and (
    new.amount_cents is distinct from old.amount_cents
    or new.occurred_on is distinct from old.occurred_on
  ) then
    raise exception 'split_locked';
  end if;
  return new;
end;
$$;

create trigger transactions_split_guard
  before update on public.transactions
  for each row execute function public.guard_split_parts();

-- La lista: con la hora y el grupo; sin lo eliminado ni lo reemplazado al
-- dividir.
drop function public.household_transactions(int);

create function public.household_transactions(p_limit int default 500)
returns table (
  id uuid,
  account_id uuid,
  source public.transaction_source,
  description text,
  merchant text,
  amount_cents bigint,
  currency text,
  type public.transaction_type,
  direction public.transaction_direction,
  occurred_on date,
  status public.transaction_status,
  category text,
  category_by_user boolean,
  classification public.classification_status,
  note text,
  created_at timestamptz,
  created_by uuid,
  transfer_id uuid,
  occurred_at timestamptz,
  split_id uuid
)
language sql
stable
security definer
set search_path = ''
as $$
  select t.id, t.account_id, t.source, t.description_original,
    t.merchant_normalized, t.amount_cents, t.currency, t.type, t.direction,
    t.occurred_on, t.status, coalesce(a.category, t.category),
    a.category is not null,
    case when a.category is not null then 'user'::public.classification_status
      else t.classification end,
    coalesce(a.note, ''), t.created_at, t.created_by, t.transfer_id,
    t.occurred_at, t.split_id
  from public.transactions t
  left join public.transaction_annotations a on a.transaction_id = t.id
  where t.household_id = public.current_household_id()
    and t.deleted_at is null
    and not (t.split_id is not null and t.status = 'reversed')
  order by t.occurred_on desc, coalesce(t.occurred_at, t.created_at) desc,
    t.id desc
  limit least(greatest(coalesce(p_limit, 500), 1), 2000);
$$;

-- Eliminar un movimiento (y su grupo).
create function public.delete_transaction(p_transaction_id uuid)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
  ids uuid[];
  pay public.obligation_payments;
  dist public.distributions;
  n int;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.deleted_at is not null then
    return 0;
  end if;
  if tx.type in ('loan_disbursement', 'loan_repayment') then
    raise exception 'loan_movement';
  end if;

  select array_agg(t.id) into ids from public.transactions t
  where t.household_id = hid and t.deleted_at is null
    and (t.id = tx.id
      or (tx.transfer_id is not null and t.transfer_id = tx.transfer_id)
      or (tx.split_id is not null and t.split_id = tx.split_id));

  -- Un ingreso con reparto aprobado no se elimina; uno propuesto se descarta.
  select * into dist from public.distributions d
  where d.transaction_id = any(ids) and d.status = 'approved' limit 1;
  if dist.id is not null then
    raise exception 'has_distribution';
  end if;
  update public.distributions d set status = 'rejected', decided_by = uid,
    decided_at = clock_timestamp()
  where d.transaction_id = any(ids) and d.status = 'proposed';

  -- Si pagó un pago fijo, el pago vuelve a pendiente (solo el último).
  for pay in select * from public.obligation_payments p
      where p.transaction_id = any(ids) loop
    if exists (select 1 from public.obligation_payments p2
        where p2.obligation_id = pay.obligation_id and p2.due_date > pay.due_date) then
      raise exception 'has_later_payment';
    end if;
    delete from public.obligation_payments p where p.id = pay.id;
    update public.obligations o set periods_done = greatest(o.periods_done - 1, 0)
    where o.id = pay.obligation_id;
  end loop;

  update public.transactions t set
    status = case when t.status = 'posted' then 'reversed' else t.status end,
    reversed_at = case when t.status = 'posted' then clock_timestamp()
      else t.reversed_at end,
    reversed_by = case when t.status = 'posted' then uid else t.reversed_by end,
    deleted_at = clock_timestamp(),
    deleted_by = uid
  where t.id = any(ids);
  get diagnostics n = row_count;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_deleted', jsonb_build_object(
    'transaction_id', tx.id, 'ids', to_jsonb(ids),
    'transfer_id', tx.transfer_id, 'split_id', tx.split_id,
    'amount_cents', tx.amount_cents, 'source', tx.source));
  return n;
end;
$$;

-- Dividir un ingreso o gasto entre cuentas. p_parts:
-- [{"account_id": "…", "amount_cents": 100000}, …]. Devuelve el split_id.
create function public.split_transaction(
  p_transaction_id uuid,
  p_parts jsonb,
  p_idempotency_key text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
  original public.transactions;
  annotation public.transaction_annotations;
  part jsonb;
  account public.financial_accounts;
  sid uuid;
  total bigint := 0;
  amount bigint;
  n int := 0;
  pid uuid;
begin
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 90 then
    raise exception 'invalid_idempotency_key';
  end if;
  select t.split_id into sid from public.transactions t
  where t.household_id = hid
    and t.idempotency_key like 'split:' || p_idempotency_key || ':%'
  limit 1;
  if sid is not null then
    return sid;
  end if;

  if jsonb_typeof(p_parts) is distinct from 'array'
      or jsonb_array_length(p_parts) not between 2 and 10
      or (select count(distinct x ->> 'account_id')
        from jsonb_array_elements(p_parts) x) <> jsonb_array_length(p_parts) then
    raise exception 'invalid_parts';
  end if;
  for part in select * from jsonb_array_elements(p_parts) loop
    amount := (part ->> 'amount_cents')::bigint;
    if amount is null or amount <= 0 then
      raise exception 'invalid_amount';
    end if;
    total := total + amount;
    perform public.household_account((part ->> 'account_id')::uuid);
  end loop;

  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.deleted_at is not null
      or tx.type not in ('income', 'expense') then
    raise exception 'not_splittable';
  end if;

  if tx.split_id is not null then
    -- Ya está dividido: el original da el valor y los datos; las partes de
    -- ahora se reemplazan.
    sid := tx.split_id;
    select * into original from public.transactions t
    where t.split_id = sid and t.household_id = hid
      and t.idempotency_key not like 'split:%'
    for update;
    update public.transactions t
    set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
    where t.split_id = sid and t.status = 'posted';
  else
    if exists (select 1 from public.obligation_payments p where p.transaction_id = tx.id)
        or exists (select 1 from public.distributions d where d.transaction_id = tx.id
          and d.status <> 'rejected') then
      raise exception 'not_splittable';
    end if;
    original := tx;
    sid := gen_random_uuid();
    update public.transactions t
    set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid,
      split_id = sid
    where t.id = tx.id;
  end if;
  if total <> original.amount_cents then
    raise exception 'amount_mismatch';
  end if;
  select * into annotation from public.transaction_annotations a
  where a.transaction_id = original.id;

  for part in select * from jsonb_array_elements(p_parts) loop
    n := n + 1;
    account := public.household_account((part ->> 'account_id')::uuid);
    insert into public.transactions (
      household_id, account_id, source, idempotency_key, description_original,
      merchant_normalized, amount_cents, type, direction, occurred_on,
      occurred_at, created_at, category, classification, created_by, split_id
    ) values (
      hid, account.id, 'manual', 'split:' || p_idempotency_key || ':' || n,
      original.description_original, original.merchant_normalized,
      (part ->> 'amount_cents')::bigint, original.type, original.direction,
      -- Misma fecha, hora y hora de registro que el original: para el saldo
      -- conciliado (ADR-023) y el orden cuenta igual.
      original.occurred_on, original.occurred_at, original.created_at,
      original.category, original.classification, uid, sid
    )
    returning id into pid;
    if annotation.transaction_id is not null then
      insert into public.transaction_annotations
        (transaction_id, household_id, category, note, updated_by)
      values (pid, hid, annotation.category, annotation.note, uid);
    end if;
  end loop;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_split', jsonb_build_object(
    'transaction_id', original.id, 'split_id', sid,
    'amount_cents', original.amount_cents, 'parts', p_parts));
  return sid;
end;
$$;

-- Transferencia desde varias cuentas a una. p_sources:
-- [{"account_id": "…", "amount_cents": 100000}, …]. Devuelve el transfer_id.
create function public.create_transfer_multi(
  p_sources jsonb,
  p_to_account_id uuid,
  p_occurred_on date,
  p_description text,
  p_note text,
  p_idempotency_key text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  target public.financial_accounts := public.household_account(p_to_account_id);
  account public.financial_accounts;
  description text := left(trim(coalesce(p_description, '')), 500);
  src jsonb;
  existing uuid;
  tid uuid := gen_random_uuid();
  amount bigint;
  total bigint := 0;
  n int := 0;
begin
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 90 then
    raise exception 'invalid_idempotency_key';
  end if;
  select t.transfer_id into existing from public.transactions t
  where t.household_id = hid
    and t.idempotency_key = 'transfer:' || p_idempotency_key || ':in';
  if existing is not null then
    return existing;
  end if;
  if p_occurred_on is null or p_occurred_on > public.bogota_today() then
    raise exception 'invalid_date';
  end if;
  if jsonb_typeof(p_sources) is distinct from 'array'
      or jsonb_array_length(p_sources) not between 1 and 10
      or (select count(distinct x ->> 'account_id')
        from jsonb_array_elements(p_sources) x) <> jsonb_array_length(p_sources) then
    raise exception 'invalid_parts';
  end if;

  for src in select * from jsonb_array_elements(p_sources) loop
    n := n + 1;
    account := public.household_account((src ->> 'account_id')::uuid);
    if account.id = target.id then
      raise exception 'same_account';
    end if;
    amount := (src ->> 'amount_cents')::bigint;
    if amount is null or amount <= 0 then
      raise exception 'invalid_amount';
    end if;
    total := total + amount;
    insert into public.transactions (
      household_id, account_id, source, idempotency_key, description_original,
      merchant_normalized, amount_cents, type, direction, occurred_on,
      classification, created_by, transfer_id
    ) values (
      hid, account.id, 'manual',
      'transfer:' || p_idempotency_key || ':out:' || n, description,
      public.normalize_merchant(description), amount, 'transfer', 'out',
      p_occurred_on, 'user', uid, tid
    );
  end loop;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    classification, created_by, transfer_id
  ) values (
    hid, target.id, 'manual', 'transfer:' || p_idempotency_key || ':in',
    description, public.normalize_merchant(description), total, 'transfer',
    'in', p_occurred_on, 'user', uid, tid
  );

  if char_length(trim(coalesce(p_note, ''))) > 0 then
    insert into public.transaction_annotations
      (transaction_id, household_id, note, updated_by)
    select t.id, hid, left(trim(p_note), 500), uid
    from public.transactions t where t.transfer_id = tid;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transfer_created', jsonb_build_object(
    'transfer_id', tid, 'sources', p_sources, 'to', target.id,
    'amount_cents', total));
  return tid;
end;
$$;

revoke execute on function public.guard_split_parts() from public, anon, authenticated;
revoke execute on function public.household_transactions(int) from public, anon;
revoke execute on function public.delete_transaction(uuid) from public, anon;
revoke execute on function public.split_transaction(uuid, jsonb, text) from public, anon;
revoke execute on function public.create_transfer_multi(jsonb, uuid, date, text, text, text)
  from public, anon;
grant execute on function public.household_transactions(int) to authenticated;
grant execute on function public.delete_transaction(uuid) to authenticated;
grant execute on function public.split_transaction(uuid, jsonb, text) to authenticated;
grant execute on function public.create_transfer_multi(jsonb, uuid, date, text, text, text)
  to authenticated;
